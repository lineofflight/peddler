//! Native document handles: owned streams, shared runtime and bounded uploads.
use super::{
    Completed, Engine, ForkOwned, Responder, Response, ResponseParts, Shared, argument_error, fork,
    gvl, hook, native_error,
};
use bytes::Bytes;
use futures_util::{FutureExt, StreamExt};
use magnus::{Error, IntoValue, RClass, RModule, RString, Ruby, method, prelude::*};
use peddler::documents::{
    Compression, DocumentStream, Download, Error as DocumentError, TransferOptions, UploadOptions,
    UploadResponse,
};
use std::{
    future::Future,
    panic::AssertUnwindSafe,
    sync::{Arc, Mutex},
};
use tokio::{
    sync::{Notify, mpsc},
    task::AbortHandle,
};

pub(super) fn error(ruby: &Ruby, error: DocumentError) -> Error {
    let message = error.to_string();
    match error {
        DocumentError::InvalidConfig | DocumentError::InvalidUrl | DocumentError::InvalidHeader => {
            Error::new(ruby.exception_arg_error(), message)
        }
        DocumentError::Timeout => native_error(ruby, "DocumentTimeoutError", &message),
        // A rejected transfer raises as any failed API response does.
        DocumentError::Rejected(rejection) => {
            let response = Response {
                status: rejection.status,
                headers: headers(&rejection.headers),
                body: rejection.body,
            };
            super::api_error(ruby, response)
                .unwrap_or_else(|| native_error(ruby, "DocumentError", &message))
        }
        _ => native_error(ruby, "DocumentError", &message),
    }
}
fn misuse(ruby: &Ruby) -> Error {
    native_error(
        ruby,
        "DocumentError",
        "document is closed, busy or already consumed in another mode",
    )
}
fn headers(values: &http::HeaderMap) -> Vec<(String, String)> {
    values
        .iter()
        .map(|(key, value)| {
            (
                key.as_str().to_owned(),
                String::from_utf8_lossy(value.as_bytes()).into_owned(),
            )
        })
        .collect()
}

#[derive(serde::Deserialize, Default)]
#[serde(deny_unknown_fields)]
pub(super) struct Config {
    timeout: Option<f64>,
    compression: Option<String>,
    max_bytes: Option<u64>,
    max_record_bytes: Option<usize>,
}
impl Config {
    pub(super) fn parse(ruby: &Ruby, json: &str) -> Result<TransferOptions, Error> {
        let value: Self =
            serde_json::from_str(json).map_err(|_| error(ruby, DocumentError::InvalidConfig))?;
        let timeout = value.timeout.map(super::timeout).transpose();
        let mut options = TransferOptions {
            timeout: timeout.map_err(|message| argument_error(ruby, message))?,
            ..TransferOptions::default()
        };
        if let Some(compression) = value.compression {
            options.compression = match compression.as_str() {
                "auto" => Compression::Auto,
                "gzip" => Compression::Gzip,
                _ => return Err(error(ruby, DocumentError::InvalidConfig)),
            };
        }
        if let Some(value) = value.max_bytes {
            options.max_bytes = value;
        }
        if let Some(value) = value.max_record_bytes {
            options.max_record_bytes = value;
        }
        Ok(options)
    }
}

enum StreamState {
    Fresh(Box<Download>),
    Chunks(DocumentStream<Bytes>),
    Jsonl(DocumentStream<String>),
    Tsv(DocumentStream<Vec<String>>),
    Busy,
    Closed,
}
struct DocumentOwner {
    shared: &'static Shared,
    stream: Arc<Mutex<StreamState>>,
    close_signal: Arc<Notify>,
    status: u16,
    headers: Vec<(String, String)>,
    charset: Option<String>,
}
#[magnus::wrap(class = "Peddler::Native::DocumentHandle", free_immediately)]
pub(super) struct Document(ForkOwned<DocumentOwner>);
// Lives outside protect: interrupted reads close the handle as well as the owned
// active future. Mutexes never cover await, stream Drop or Ruby calls.
struct ReadLease {
    state: Arc<Mutex<StreamState>>,
    restored: bool,
}
impl ReadLease {
    fn restore(&mut self, value: StreamState) {
        let old = {
            let mut state = self.state.lock().unwrap();
            if matches!(*state, StreamState::Busy) {
                Some(std::mem::replace(&mut *state, value))
            } else {
                None
            }
        };
        drop(old);
        self.restored = true;
    }
}
impl Drop for ReadLease {
    fn drop(&mut self) {
        if !self.restored {
            let old = std::mem::replace(&mut *self.state.lock().unwrap(), StreamState::Closed);
            drop(old);
        }
    }
}
enum Row {
    Chunk(Bytes),
    Json(String),
    Tsv(Vec<String>),
}
impl Document {
    fn download(ruby: &Ruby, engine: &Engine, url: String, json: String) -> Result<Self, Error> {
        let state = engine.0.get(ruby)?;
        let options = Config::parse(ruby, &json)?;
        let client = state.client.documents();
        let shared = state.shared;
        // A signed URL gets no token. The download asks Ruby only while an exchange hook
        // is set.
        let mut responder = Responder::new(ruby, None)?;
        let download = gvl::asking(
            ruby,
            "DocumentError",
            fork::CLIENT,
            shared,
            &mut responder,
            async move { client.download(&url, options).await },
        )?
        .map_err(|e| error(ruby, e))?;
        Ok(Self::from_download(shared, download))
    }
    /// Shared by raw URL downloads and the ID-based workflow downloads.
    pub(super) fn from_download(shared: &'static Shared, download: Download) -> Self {
        Self(ForkOwned::new(
            fork::CLIENT,
            DocumentOwner {
                status: download.status(),
                headers: headers(download.headers()),
                charset: download.charset(),
                shared,
                stream: Arc::new(Mutex::new(StreamState::Fresh(Box::new(download)))),
                close_signal: Arc::new(Notify::new()),
            },
        ))
    }
    fn close(ruby: &Ruby, document: &Self) -> Result<(), Error> {
        let owner = document.0.get(ruby)?;
        let old = std::mem::replace(&mut *owner.stream.lock().unwrap(), StreamState::Closed);
        drop(old);
        owner.close_signal.notify_waiters();
        Ok(())
    }
    fn closed(ruby: &Ruby, document: &Self) -> Result<bool, Error> {
        let owner = document.0.get(ruby)?;
        Ok(matches!(*owner.stream.lock().unwrap(), StreamState::Closed))
    }
    fn status(ruby: &Ruby, document: &Self) -> Result<u16, Error> {
        Ok(document.0.get(ruby)?.status)
    }
    fn headers(ruby: &Ruby, document: &Self) -> Result<Vec<(String, String)>, Error> {
        Ok(document.0.get(ruby)?.headers.clone())
    }
    fn charset(ruby: &Ruby, document: &Self) -> Result<Option<String>, Error> {
        Ok(document.0.get(ruby)?.charset.clone())
    }
    fn take(ruby: &Ruby, owner: &DocumentOwner) -> Result<(ReadLease, StreamState), Error> {
        let mut state = owner.stream.lock().unwrap();
        if matches!(*state, StreamState::Closed | StreamState::Busy) {
            drop(state);
            return Err(misuse(ruby));
        }
        let owned = std::mem::replace(&mut *state, StreamState::Busy);
        Ok((
            ReadLease {
                state: Arc::clone(&owner.stream),
                restored: false,
            },
            owned,
        ))
    }
    fn next(
        ruby: &Ruby,
        document: &Self,
        mode: String,
        charset: Option<String>,
    ) -> Result<Option<magnus::Value>, Error> {
        let owner = document.0.get(ruby)?;
        let (mut lease, state) = Self::take(ruby, owner)?;
        let mut state = match (mode.as_str(), state) {
            ("chunks", StreamState::Fresh(value)) => StreamState::Chunks((*value).into_chunks()),
            ("jsonl", StreamState::Fresh(value)) => {
                StreamState::Jsonl((*value).into_jsonl_records())
            }
            ("tsv", StreamState::Fresh(value)) => StreamState::Tsv(match charset {
                Some(label) => (*value).into_tsv_with_charset(&label),
                None => (*value).into_tsv(),
            }),
            ("chunks", state @ StreamState::Chunks(_))
            | ("jsonl", state @ StreamState::Jsonl(_))
            | ("tsv", state @ StreamState::Tsv(_)) => state,
            _ => return Err(misuse(ruby)),
        };
        let buffered = gvl::now(ruby, "DocumentError", owner.shared, read_row(&mut state))?;
        let (state, row) = match buffered {
            Some(row) => (state, row),
            None => {
                let closed = Arc::clone(&owner.stream);
                let signal = Arc::clone(&owner.close_signal);
                gvl::wait(
                    ruby,
                    "DocumentError",
                    fork::CLIENT,
                    owner.shared,
                    async move {
                        let row = tokio::select! {
                            row = read_row(&mut state) => row,
                            () = wait_closed(closed, signal) => Err(DocumentError::Transport),
                        };
                        (state, row)
                    },
                )?
            }
        };
        let row = row.map_err(|e| error(ruby, e))?;
        if row.is_some() {
            lease.restore(state);
        }
        Ok(row.map(|row| match row {
            Row::Chunk(bytes) => ruby.str_from_slice(&bytes).as_value(),
            Row::Json(json) => ruby.str_new(&json).as_value(),
            Row::Tsv(fields) => fields.into_value_with(ruby),
        }))
    }
    fn json(ruby: &Ruby, document: &Self, limit: usize) -> Result<String, Error> {
        let owner = document.0.get(ruby)?;
        let (_lease, state) = Self::take(ruby, owner)?;
        let StreamState::Fresh(value) = state else {
            return Err(misuse(ruby));
        };
        let closed = Arc::clone(&owner.stream);
        let signal = Arc::clone(&owner.close_signal);
        let result = gvl::wait(
            ruby,
            "DocumentError",
            fork::CLIENT,
            owner.shared,
            async move {
                tokio::select! {
                    result = (*value).json_text(limit) => result,
                    () = wait_closed(closed, signal) => Err(DocumentError::Transport),
                }
            },
        )?;
        result.map_err(|e| error(ruby, e))
    }
}

/// The next row of a stream that has started. Dropping it before it is ready loses
/// nothing: the stream keeps its place.
async fn read_row(state: &mut StreamState) -> Result<Option<Row>, DocumentError> {
    match state {
        StreamState::Chunks(stream) => stream
            .next()
            .await
            .transpose()
            .map(|row| row.map(Row::Chunk)),
        StreamState::Jsonl(stream) => stream
            .next()
            .await
            .transpose()
            .map(|row| row.map(Row::Json)),
        StreamState::Tsv(stream) => stream.next().await.transpose().map(|row| row.map(Row::Tsv)),
        _ => unreachable!(),
    }
}
/// Returns once `done` holds. It registers before checking, so a `notify_waiters`
/// between the check and the wait is not missed.
async fn until(notify: &Notify, done: impl Fn() -> bool) {
    loop {
        let notified = notify.notified();
        tokio::pin!(notified);
        notified.as_mut().enable();
        if done() {
            return;
        }
        notified.await;
    }
}
async fn wait_closed(state: Arc<Mutex<StreamState>>, signal: Arc<Notify>) {
    until(&signal, || {
        matches!(*state.lock().unwrap(), StreamState::Closed)
    })
    .await;
}
enum UploadState {
    Pending,
    Ready(Result<UploadResponse, DocumentError>),
    Taken,
}
struct Completion {
    result: Mutex<UploadState>,
    notify: Notify,
}
impl Completion {
    async fn ready(&self) {
        until(&self.notify, || {
            !matches!(*self.result.lock().unwrap(), UploadState::Pending)
        })
        .await;
    }
    /// Keeps the first result and wakes every waiter.
    fn settle(&self, result: Result<UploadResponse, DocumentError>) {
        let mut state = self.result.lock().unwrap();
        if matches!(*state, UploadState::Pending) {
            *state = UploadState::Ready(result);
        }
        drop(state);
        self.notify.notify_waiters();
    }
}
pub(super) type UploadSource =
    std::pin::Pin<Box<dyn futures_util::Stream<Item = Result<Bytes, ()>> + Send + 'static>>;
type Transfer =
    std::pin::Pin<Box<dyn Future<Output = Result<UploadResponse, DocumentError>> + Send>>;
/// Where `push` puts a chunk.
#[derive(Clone)]
enum Feed {
    /// To the transfer, which runs on the runtime and takes a chunk at a time.
    Running(mpsc::Sender<Bytes>),
    /// Aside, for a transfer that starts in `finish`.
    Held(mpsc::UnboundedSender<Bytes>),
}
struct UploadOwner {
    shared: &'static Shared,
    document_id: Option<String>,
    sender: Mutex<Option<Feed>>,
    completion: Arc<Completion>,
    abort: Option<AbortHandle>,
    // The transfer of an upload that began while an exchange hook was set. A runtime
    // thread can't ask Ruby, so `finish` runs it, on the thread that can.
    held: Mutex<Option<Transfer>>,
}
impl Drop for UploadOwner {
    fn drop(&mut self) {
        if let Some(abort) = &self.abort {
            abort.abort();
        }
    }
}
#[magnus::wrap(class = "Peddler::Native::UploadHandle", free_immediately)]
pub(super) struct Upload(ForkOwned<UploadOwner>);
impl Upload {
    fn start(
        ruby: &Ruby,
        engine: &Engine,
        url: String,
        config: String,
        content_type: String,
        headers: Vec<(String, String)>,
        content_length: Option<u64>,
    ) -> Result<Self, Error> {
        let state = engine.0.get(ruby)?;
        // An upload first asks Ruby in `finish`. A Ractor the hook refuses is told here,
        // before its source is read.
        hook::guard(ruby)?;
        let options = UploadOptions {
            transfer: Config::parse(ruby, &config)?,
            content_type,
            headers,
            content_length,
        };
        let client = state.client.documents();
        Self::spawn(state.shared, None, move |source| async move {
            client.upload(&url, source, options).await
        })
    }
    /// Start a bounded upload task whose body is fed through a capacity-1 channel.
    /// `make` builds the transfer future from the owned source stream.
    ///
    /// While an exchange hook is set there is no task: the chunks are kept and the
    /// transfer runs in `finish`, which can ask Ruby.
    pub(super) fn spawn<F, Fut>(
        shared: &'static Shared,
        document_id: Option<String>,
        make: F,
    ) -> Result<Self, Error>
    where
        F: FnOnce(UploadSource) -> Fut,
        Fut: Future<Output = Result<UploadResponse, DocumentError>> + Send + 'static,
    {
        let completion = Arc::new(Completion {
            result: Mutex::new(UploadState::Pending),
            notify: Notify::new(),
        });
        let (sender, abort, held) = if hook::hooked() {
            let (sender, receiver) = mpsc::unbounded_channel::<Bytes>();
            let source = futures_util::stream::unfold(receiver, |mut receiver| async move {
                receiver
                    .recv()
                    .await
                    .map(|value| (Ok::<_, ()>(value), receiver))
            });
            let work: Transfer = Box::pin(make(Box::pin(source)));
            (Feed::Held(sender), None, Some(work))
        } else {
            let (sender, receiver) = mpsc::channel::<Bytes>(1);
            let source = futures_util::stream::unfold(receiver, |mut receiver| async move {
                receiver
                    .recv()
                    .await
                    .map(|value| (Ok::<_, ()>(value), receiver))
            });
            let work = make(Box::pin(source));
            let target = Arc::clone(&completion);
            let worker = shared.runtime.spawn(async move {
                let result = match AssertUnwindSafe(work).catch_unwind().await {
                    Ok(result) => result,
                    Err(payload) => {
                        std::mem::forget(payload);
                        Err(DocumentError::Transport)
                    }
                };
                target.settle(result);
            });
            (Feed::Running(sender), Some(worker.abort_handle()), None)
        };
        Ok(Self(ForkOwned::new(
            fork::CLIENT,
            UploadOwner {
                shared,
                document_id,
                sender: Mutex::new(Some(sender)),
                completion,
                abort,
                held: Mutex::new(held),
            },
        )))
    }
    fn document_id(ruby: &Ruby, upload: &Self) -> Result<Option<String>, Error> {
        Ok(upload.0.get(ruby)?.document_id.clone())
    }
    fn completed(ruby: &Ruby, upload: &Self) -> Result<bool, Error> {
        let owner = upload.0.get(ruby)?;
        Ok(!matches!(
            *owner.completion.result.lock().unwrap(),
            UploadState::Pending
        ))
    }
    fn push(ruby: &Ruby, upload: &Self, bytes: RString) -> Result<bool, Error> {
        let owner = upload.0.get(ruby)?;
        // SAFETY: bounded Ruby bytes copied under GVL; none escape into Tokio.
        let data = unsafe { bytes.as_slice() };
        if data.len() > 64 << 10 {
            return Err(error(ruby, DocumentError::InvalidConfig));
        }
        let data = Bytes::copy_from_slice(data);
        let sender = owner.sender.lock().unwrap().as_ref().cloned();
        let sender = sender.ok_or_else(|| misuse(ruby))?;
        let completion = Arc::clone(&owner.completion);
        // Without waiting for the GVL again when the transfer has room or has finished.
        if !matches!(*completion.result.lock().unwrap(), UploadState::Pending) {
            return Ok(false);
        }
        let sender = match sender {
            Feed::Running(sender) => sender,
            Feed::Held(sender) => return Ok(sender.send(data).is_ok()),
        };
        let data = match sender.try_reserve() {
            Ok(permit) => {
                permit.send(data);
                return Ok(true);
            }
            Err(mpsc::error::TrySendError::Closed(())) => return Ok(false),
            Err(mpsc::error::TrySendError::Full(())) => data,
        };
        gvl::wait(
            ruby,
            "DocumentError",
            fork::CLIENT,
            owner.shared,
            async move {
                tokio::select! { biased;
                    () = completion.ready() => false,
                    permit = sender.reserve() => match permit { Ok(permit) => { permit.send(data); true }, Err(_) => false },
                }
            },
        )
    }
    fn finish(ruby: &Ruby, upload: &Self) -> Result<ResponseParts, Error> {
        let owner = upload.0.get(ruby)?;
        let sender = owner.sender.lock().unwrap().take();
        drop(sender);
        let held = owner.held.lock().unwrap().take();
        if let Some(work) = held {
            let mut responder = Responder::new(ruby, None)?;
            let completion = Arc::clone(&owner.completion);
            gvl::asking(
                ruby,
                "DocumentError",
                fork::CLIENT,
                owner.shared,
                &mut responder,
                async move { completion.settle(work.await) },
            )?;
        }
        let completion = Arc::clone(&owner.completion);
        let response = gvl::wait(
            ruby,
            "DocumentError",
            fork::CLIENT,
            owner.shared,
            async move {
                completion.ready().await;
                match std::mem::replace(&mut *completion.result.lock().unwrap(), UploadState::Taken)
                {
                    UploadState::Ready(result) => result,
                    _ => Err(DocumentError::UploadSource),
                }
            },
        )?
        .map_err(|e| error(ruby, e))?;
        let completed = Completed::new(Response {
            status: response.status,
            headers: headers(&response.headers),
            body: response.body,
        });
        Ok(completed.into_parts(ruby))
    }
    fn close(ruby: &Ruby, upload: &Self) -> Result<(), Error> {
        let owner = upload.0.get(ruby)?;
        if let Some(abort) = &owner.abort {
            abort.abort();
        }
        let held = owner.held.lock().unwrap().take();
        drop(held);
        owner.completion.settle(Err(DocumentError::UploadSource));
        let sender = owner.sender.lock().unwrap().take();
        drop(sender);
        Ok(())
    }
}
pub(super) fn init(ruby: &Ruby, native: RModule, engine: RClass) -> Result<(), Error> {
    engine.define_method("download_document", method!(Document::download, 2))?;
    engine.define_method("start_document_upload", method!(Upload::start, 5))?;
    let document = native.define_class("DocumentHandle", ruby.class_object())?;
    document.define_method("close", method!(Document::close, 0))?;
    document.define_method("closed?", method!(Document::closed, 0))?;
    document.define_method("status", method!(Document::status, 0))?;
    document.define_method("headers", method!(Document::headers, 0))?;
    document.define_method("charset", method!(Document::charset, 0))?;
    document.define_method("next_row", method!(Document::next, 2))?;
    document.define_method("json", method!(Document::json, 1))?;
    let upload = native.define_class("UploadHandle", ruby.class_object())?;
    upload.define_method("completed?", method!(Upload::completed, 0))?;
    upload.define_method("push", method!(Upload::push, 1))?;
    upload.define_method("finish", method!(Upload::finish, 0))?;
    upload.define_method("close", method!(Upload::close, 0))?;
    upload.define_method("document_id", method!(Upload::document_id, 0))?;
    // No public constructors: handles originate from an Engine.
    Ok(())
}
