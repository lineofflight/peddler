# frozen_string_literal: true

module Peddler
  # The errors of the native layer. They load before the extension, which only looks them up. Peddler::Error, for
  # HTTP error responses, lives in peddler/error.rb.

  # A request that got no response: it couldn't be sent, or the response couldn't be read
  #
  # The message never holds a URL, a token or an argument.
  class TransportError < StandardError; end

  # A request that took longer than the `timeout:` of the client, or of Peddler::LWA, or whose connection died
  # without a word
  #
  # The request that looks a document up by its ID, or creates a feed document, raises this too.
  class TimeoutError < TransportError; end

  # A response with a body larger than the `max_response_bytes:` of the client
  #
  # The rest of the body was not read and the connection is closed. The client doesn't retry the call, whatever its
  # `retries:`. Amazon may have processed the request.
  class ResponseTooLargeError < TransportError; end

  # A client, a Peddler::LWA or a token source that was created before the process forked and is used in the
  # child
  #
  # Create them again in the child. The message names which.
  class ForkError < StandardError; end

  # A token that Login with Amazon didn't grant, or a token source that failed
  #
  # Example:
  #
  #     begin
  #       lwa.refresh(refresh_token: seller.refresh_token)
  #     rescue Peddler::AuthenticationError => error
  #       seller.disconnect! if error.code == "invalid_grant"
  #     end
  class AuthenticationError < StandardError
    # @rbs @status: Integer?
    # @rbs @code: String?
    # @rbs @retry_after: Integer?

    # The HTTP status when Login with Amazon rejected the request
    attr_reader :status #: Integer?

    # What Login with Amazon names as the problem, such as "invalid_client" or "invalid_grant"
    attr_reader :code #: String?

    # The seconds to wait before another request, when Login with Amazon sent a `Retry-After` header, as it may with a
    # 429. A date in the header counts as the seconds that were left until it.
    attr_reader :retry_after #: Integer?

    #: (String message, ?Integer? status, ?code: String?, ?retry_after: Integer?) -> void
    def initialize(message, status = nil, code: nil, retry_after: nil)
      @status = status
      @code = code
      @retry_after = retry_after
      super(message)
    end

    # Supports pattern matching on status and code
    #
    # Example:
    #
    #     case error
    #     in code: "invalid_grant" then reauthorize
    #     in status: 500.. then retry_later
    #     end
    #: (Array[Symbol]? keys) -> Hash[Symbol, untyped]
    def deconstruct_keys(keys)
      hash = { status: status, code: code }
      keys ? hash.slice(*keys) : hash
    end
  end

  # A document that couldn't be transferred or read: a broken transfer, invalid compression or content, a limit
  # the document is larger than, or a Peddler::Document that is closed or already read
  #
  # A signed URL that answers outside 2xx raises Peddler::Error, not this.
  class DocumentError < StandardError; end

  # A download or an upload that ran past its `timeout:`, or whose connection died without a word
  class DocumentTimeoutError < DocumentError; end

  # A wait or a document helper that got an answer it can't use: a processing status Peddler doesn't know, or
  # the metadata of a document without a usable URL
  class WorkflowError < StandardError; end

  # A `wait_for_report`, `wait_for_feed` or `wait_for_query` that ran past its own `timeout:`
  #
  # Nothing else raises it. A poll that takes longer than the client's `timeout:`, if it has one, raises
  # Peddler::TimeoutError.
  class WorkflowTimeoutError < WorkflowError; end

  # Raised after the last good page when a following page can't be requested.
  # Messages never include tokens, bodies or arguments.
  class PaginationError < StandardError
    # @rbs @reason: Symbol

    # What was wrong with the token of the page
    attr_reader :reason #: Symbol

    #: (Symbol reason) -> void
    def initialize(reason)
      @reason = reason
      super("#{reason.to_s.tr("_", " ")} in pagination response")
    end
  end
end
