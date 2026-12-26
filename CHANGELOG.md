# Changelog

All notable changes to this project will be documented in this file. This project adheres to [Semantic Versioning](http://semver.org/). Changes to Amazon's SP-API models are not considered breaking and do not trigger a major version bump.

## [Unreleased]

## [6.0.0.pre.2] - 2026-12-26

### Added

- Add a `max_response_bytes:` option to the client: the most bytes the body of a response may have, with no limit by default. A larger one is cut off as it arrives and raises `Peddler::ResponseTooLargeError`, a `Peddler::TransportError`, without a retry. It takes the place of a cap set through 5.x's `http:`
- Add `retry_after` to `Peddler::AuthenticationError`: the seconds that a `Retry-After` header of Login with Amazon asks to wait, or `nil`

### Models

- **Added**: Finances 2024-06-19: `payments` and `promotions` fields on `Context`, `adjustment_id`, `claim_id`, `reason_code`, `reason_description`, `provider_id`, `seller_order_id`, and `seller_store_name` fields on `Context`/related contexts, backed by new `AdjustmentContext`, `OrderContext`, `Payment`, `Promotion`, `PromotionContext`, and `PromotionDetails` types
- **Changed**: Finances 2024-06-19: `Context` and `PaymentsContext` fields for order type, payment date, method, reference, and type, plus `store_name`, are now documented as deprecated and no longer returned

## [6.0.0.pre.1] - 2026-12-22

Peddler 6 sends its requests through a Rust core that ships with the gem as a native extension. See [UPGRADING.md](UPGRADING.md#from-v5x-to-v60) for what to change in an application.

### Added

- Add `Peddler::Client`, a single client for every API: `Peddler::Client.new(region: "eu-west-1", access_token: token)`, then `client.orders_v0.get_orders(...)`, or `client.orders` for the latest version
- Add `Peddler.new`, short for `Peddler::Client.new`, which takes the same arguments
- Accept a callable as `access_token:`, such as a lambda around your cache. The client calls it before every attempt of a call, a retry and each page of a `*_pages` enumerator included, and keeps nothing it returns. The time it takes counts against `timeout:`
- Add `Client#with_access_token`, a view of a client that sends another token over the same connections, for another seller or a restricted data token
- Add `Peddler::LWA#refresh`, `#client_credentials` and `#exchange_authorization_code`, which return `Peddler::LWA::Tokens`. Tokens with the same values are equal, as they were as `LWAToken`
- Add `timeout:` and `lwa_endpoint:` to `Peddler::LWA.new`: the seconds each of its requests may take, with no limit by default, and the token endpoint, for a proxy or a test
- Add `Peddler::LWA#token_source`, an optional token source for one process: it keeps one access token, requests the next one 60 seconds before the old one expires and makes one request at a time, however many threads ask
- Add a `*_pages` method next to each of 82 paginated operations. It takes the operation's arguments and returns a lazy `Enumerator` of responses that requests a page only when asked
- Add `wait_for_report`, `wait_for_feed` and `wait_for_query`, which poll until a job is `DONE`, `CANCELLED` or `FATAL`. They are on `client.reports`, `client.feeds` and `client.data_kiosk`, beside 5.x's document helpers
- Add streaming downloads: `open_report_document`, `open_feed_document` and `open_query_document` on the same three APIs, and `Client#download_document` for a signed URL, yield a `Peddler::Document`, read with `each_tsv`, `each_jsonl`, `each_chunk` or `json(max_bytes:)`. `each_tsv` decodes the charset of the `Content-Type` (such as Cp1252 or Shift_JIS) to UTF-8 and takes a `charset:` override
- Add `create_and_upload_feed_document` on `client.feeds`, and `Client#upload_document` for a signed URL, which upload a String or an IO. A String, and a source that answers `size`, such as a File or a StringIO, are sent with `Content-Length`, as `upload_feed_document` sends them, and `content_length:` declares the length of another source
- Add `status`, `code` and `request_id` to `Peddler::Error`, and pattern matching on `status` and `code`, e.g. `case error in {status: 500..599}`. A `Peddler::AuthenticationError` matches in the same way
- Add `Client#request`, the call for an endpoint Peddler has no method for yet: `client.request("GET", "/orders/v0/orders", params: { MarketplaceIds: ids })`. A parameter value takes what an operation's argument takes, a `Peddler::Marketplace` and an Array among them
- Add a `timeout:` option to the client: the seconds each attempt of a call may take, with no limit by default, as in 5.x. The waits between retries are not counted
- Add a `base_url:` option to point a client at a custom backend (local sandbox, mock, or proxy) instead of Amazon's endpoints
- Add `Peddler::TransportError` and `Peddler::TimeoutError` for requests that get no response, `Peddler::AuthenticationError` (with `status` and `code`) for rejected token requests, and `Peddler::PaginationError`, `Peddler::DocumentError`, `Peddler::DocumentTimeoutError`, `Peddler::WorkflowError`, `Peddler::WorkflowTimeoutError` and `Peddler::ForkError`
- Name what ran out of time in the class of a timeout: `Peddler::TimeoutError` for a request, the lookup of a document by its ID included, `Peddler::DocumentTimeoutError` for a transfer, and `Peddler::WorkflowTimeoutError` only for a `wait_for_*` past its own `timeout:`
- Cancel a call and close its connection, or end its wait before a retry, when Ruby raises in its thread: `Timeout.timeout`, `Thread#raise`, `Thread#kill` or an interrupt. A signal the program traps and `Thread#wakeup` leave the call running and a wait no shorter
- Ship precompiled gems for `arm64-darwin`, `x86_64-darwin`, `aarch64-linux-gnu`, `x86_64-linux-gnu`, `arm-linux-gnu`, `aarch64-linux-musl`, `x86_64-linux-musl`, `arm-linux-musl` and `x64-mingw-ucrt`, each with builds for Ruby 3.3, 3.4 and 4.0. Other platforms compile the extension during installation and need Rust 1.88 or later; see [native extension](RUBY.md#native-extension)
- Ship `THIRD_PARTY_LICENSES.html` in each precompiled gem: every Rust crate linked into its extension, with its version, its license and the license's text, and the notices of the Rust standard library, and in the Windows gem those of the MinGW-w64 runtime and winpthreads
- Run in Ractors other than the main one ([#279](https://github.com/lineofflight/peddler/issues/279)): build the client in the Ractor that uses it. A response crosses to another Ractor as a copy or made shareable, and a frozen one still parses its body; see [Ractors](RUBY.md#ractors)
- Add `Peddler.eager_load!`, which loads every typed model at once. Ruby 3.3 needs it in the main Ractor before another Ractor uses one
- Add Amazon's description of each parameter to the shipped signatures of the operations, so an editor that reads RBS shows it on hover
- Ship `sig/manifest.yaml`, which names the libraries the signatures need. `rbs collection` then loads `date` and `delegate`, and an application's type checker reads `response.status`, which it took for untyped
- Add the core as a Rust crate, [`peddler`](crates/peddler/README.md). It goes to crates.io with 6.0.0

### Changed

- Send requests through the native extension in place of the `http` gem. All clients in a process share one connection pool. After `fork`, create clients and a `Peddler::LWA` in the child: one created before the fork raises `Peddler::ForkError` there
- Load the client, responses, errors, `Peddler::LWA`, marketplaces and `Peddler::Money` with `require "peddler"`. 5.x loaded them on first use, as the typed models still are
- Reach WebMock and VCR through an adapter that Peddler loads by itself. Requests no longer pass Ruby's HTTP libraries, and both see them all the same; see [tests](UPGRADING.md#6-tests)
- Send requests through the proxy that `HTTPS_PROXY` or `ALL_PROXY` names in the environment, unless `NO_PROXY` lists the host. 5.x ignored them
- Raise the same `Peddler::Error` for every HTTP error. Tell errors apart by `code`, which replaces the class per Amazon error code. A body without a message gives `request failed with status 500`, with its status
- Raise `Peddler::Error` for any status outside 2xx. 5.x raised from 400 up and returned a 3xx as a response
- Return a new client from `sandbox` and leave the one it is called on in production
- Request tokens through an instance of `Peddler::LWA`: `Peddler::LWA.new.refresh(refresh_token:)`. A rejected token request raises `Peddler::AuthenticationError`, which is not a `Peddler::Error`
- Retry only a GET after a 500, 502, 503 or 504, a failed connection or a timeout. 5.x sent a request that changes data again after these, which could submit a feed or an order twice. A 429 is still retried whatever the method, and the waits before a retry are those of 5.x. `retries:` takes 0 to 10
- Take `rate_limit:` on every operation method, also one Amazon documents no rate for, where its default is `nil`. A value that is not a positive number raises `ArgumentError` before anything is sent
- Ignore a `Retry-After` header that is neither a number of seconds nor a date. 5.x retried at once
- Raise `Peddler::Error` when retries are exhausted on an error status, instead of leaking `HTTP::OutOfRetriesError`
- Raise `ArgumentError` that names the argument when a required argument is `nil` or an argument has the wrong type, before anything is sent, such as `order_id is required`. An object whose `to_s` is an inspect form, such as `#<Object>`, counts as the wrong type. See the [argument forms](UPGRADING.md#argument-forms) that are still sent as 5.x sent them
- Send a `Peddler::Marketplace` as its ID where 5.x sent its inspect text: alone where a list of IDs goes, and anywhere inside a request body, from an operation and from `Client#request`
- Refuse `.` and `..` for an argument anywhere in a path, and an empty String for one that ends a path, with an `ArgumentError` that names the argument. The same goes for the ID a document helper takes
- Refuse a String that is not valid UTF-8 with an `ArgumentError` that names the argument, such as `order_id must be valid UTF-8`. 5.x sent its bytes
- Raise `ArgumentError` that names the option or argument and its rule when `Peddler::Client.new`, `Peddler::LWA.new`, a grant, a document transfer or a wait gets a bad one, such as `retries must be an Integer between 0 and 10`. An unknown option of a transfer raises one that lists the options
- Return decompressed content from `download_report_document` for GZIP reports, given a document ID. If you were wrapping the result in `Zlib::GzipReader`, remove it
- Make `Peddler::Response` a class of its own. `status` (with `informational?`, `success?`, `redirect?`, `client_error?` and `server_error?`), `code`, `headers[]`, `headers.include?`, `charset`, `to_s`, `to_str`, `parse`, `to_h` and `dig` read as before. The other readers of the `http` gem's response are gone. `Response.new` takes a status, the headers as pairs and a body
- Show the class and the status when a response is inspected, `#<Peddler::Response 200>`, and nothing of its headers or body
- Return the body of a response as a String
- Give header names in lowercase from `headers.to_h` and `headers.each`. `headers[]` still finds a name in any case
- Wrap the status of a response in a class of Peddler's own. It compares and calculates as the Integer it holds and is not one, as before; `code` is
- Turn `Peddler::APIs::<Api>` into a module that holds the API's typed models
- Ship the signatures of the client, the operations and the hand-written classes in `sig/inline`, exported from inline RBS in the Ruby files. Those of the typed models stay in `sig/peddler`, and `sig/peddler.rbs` is gone. An application's type checker finds both under `sig/`, as before
- Send `mskus` as a repeated parameter in Fulfillment Inbound 2024-03-20 `list_prep_details` and `list_item_compliance_details`, as Amazon specifies. 5.x joined the values with commas
- Make `MARKETPLACE_IDS` and `Endpoint::REGIONS` Ractor-shareable by freezing them deeply ([#279](https://github.com/lineofflight/peddler/issues/279)). `Endpoint::REGIONS` was `Peddler::REGIONS`
- Add a runtime dependency on `bigdecimal`, and on `rb_sys` for the source gem
- Require `zeitwerk` 2.7 or later. On Ruby 3.3 and 3.4, 2.6 loses the typed models of a namespace that the main Ractor first uses after another Ractor ran
- Require `structure` 4.5 or later, which defines the typed models for every Ractor
- Build the documentation site with RDoc in place of YARD. Each method shows its RBS signature, and each typed model has a page of its attributes and their types. The anchors of the pages changed: `#request-instance_method` is now `#method-i-request`
- Link the gem's page on RubyGems to the [documentation site](https://lineofflight.dev/peddler/) in place of rubydoc.info
- List the known values of enum fields and parameters in the docs and the signatures. The types stay `String`: Amazon changes these lists without a version bump and the API can return values the spec does not list
- Parse a notification's metadata into its model instead of a String in nine notifications, such as `DetailPageTrafficEvent`

### Removed

- Remove the API classes and their accessors: `Peddler.orders_v0.new(aws_region, access_token)`, `Peddler::APIs::OrdersV0.new` and `Peddler::API`, with its `http:` option and its `access_token`, `retries`, `endpoint` and `endpoint_uri` readers. Use `Peddler::Client`
- Remove `Peddler::LWA.request` and `Peddler::LWAToken`
- Remove the readers `client_id`, `client_secret`, `options` and `grant_type` of a `Peddler::LWA`, and `Peddler::LWA::URL`
- Remove `status.to_sym` and the predicates the `http` gem named after each status, such as `status.ok?` and `status.not_found?`
- Remove `headers.get` and `headers.keys` from the headers of a response
- Remove `Peddler::Errors` and the error classes named after Amazon's codes; rescue `Peddler::Error` and match on `code`
- Remove the sandbox guards (`Peddler::API::CannotSandbox` and `Peddler::API::MustSandbox`); Amazon rejects those calls itself
- Remove `Response#parsable?`; `parse` returns the Hash when the operation has no typed model. Remove `Response.wrap` and `Response#parser` too
- Remove the `Peddler::Helpers` modules. Their methods are on the API views, where they were called
- Remove the instance methods of `Peddler::Acronyms`: call `Peddler::Acronyms.apply` and `Peddler::Acronyms.values`
- Remove `Marketplace#to_s` from the signatures. The class never defined it
- Remove the `http` and `nokogiri` dependencies

### Models

- **Added**: Finances Invoices 2026-06-25: new API for retrieving invoice headers and invoice details (`get_invoice_headers`, `get_invoice`)
- **Added**: Fulfillment Outbound 2026-07-04: new API for creating and managing fulfillment orders (`get_order_preview`, `get_offers`, `create_order`, `get_order`, `update_order`, `cancel_order`, `update_order_status`, `update_package`, `list_orders`)
- **Changed**: The default `fulfillment_outbound` alias now points to Fulfillment Outbound 2026-07-04 instead of 2020-07-01; the previous version remains available as `fulfillment_outbound_2020_07_01`
- **Added**: Finances 2024-06-19: `list_balances` and `list_summary` operations for retrieving account balances and financial summaries
- **Added**: Transfers 2024-06-01: `list_payouts` and `list_expected_payouts` operations, with new `Payout`, `ExpectedPayout`, `Period`, `PartnerMetadata`, and `RelatedIdentifier` types
- **Added**: Listings Items 2021-08-01: `marketplace_ids` field on `Issue`
- **Added**: Orders 2026-01-01: `cancellation_execution` field (new `ItemCancellationExecution` type) on `ItemCancellation`; `label_printing_window` field on `OrderFulfillment`
- **Added**: Fulfillment Inbound 2024-03-20: `discounts` field on `DeliveryWindowOption`
- **Added**: Product Pricing 2022-05-01: `promotions` field on `Offer` and `SegmentedFeaturedOffer`, backed by new `Promotion`, `PromotionDiscount`, `PromotionSavings`, `PurchaseCondition`, `PurchaseRequirements`, and threshold types
- **Removed**: Data Kiosk: removed the Sales and Traffic 2023-11-15 schema (`sales_and_traffic20231115`) and its generated types, deprecated by Amazon in favor of the 2024-04-24 version
- **Added**: Tracking 2026-01-30: new API for tracking shipments to and from Amazon-owned warehouses, fulfillment centers, and external warehouses (`get_shipment_tracking`)
- **Added**: Notifications v1: `get_subscriptions` operation to list all subscriptions for a notification type; `tracking_identifier` field (new `TrackingFilter`/`TrackingIdentifier` types) on `EventFilter` for filtering shipment tracking milestone notifications; new `SHIPMENT_TRACKING_MILESTONE_CHANGED` notification type
- **Added**: External Fulfillment Location 2026-07-30: new sandbox-only API for creating test locations and merchants (`create_sandbox_location`)
- **Added**: External Fulfillment Shipments 2024-09-11: sandbox-only `create_sandbox_shipment` and `update_sandbox_shipment` operations for simulating order creation and shipment status, invoice, and transport capacity changes
- **Added**: Notifications: new `LISTINGS_ITEM_SUBMISSION_STATUS_CHANGED` notification (`Notifications::ListingsItemSubmissionStatusChanged`), delivered when a listings item submission completes or fails
- **Changed**: External Fulfillment Shipments 2024-09-11: `status` parameter on `update_package_status` is now scoped to the Seller Flex program instead of being deprecated
- **Added**: Promotions 2025-12-01: new API for searching and managing promotions (`search_promotions`, `get_promotion`, `get_selection`)
- **Added**: Support 2025-02-01: new API for support cases (`list_cases`, `get_case`, `list_contacts`)
- **Added**: Finance Remittance 2026-03-17: new API for remittances (`get_remittance_headers`, `get_remittance`)
- **Added**: Data Kiosk: Seller Analytics 2025-03-31 schema (`seller_analytics20250331`) with generated types
- **Added**: Notifications: `TaxInvoiceExportStatusChange`, `TaxInvoiceIssuanceEligibilityStatusChange`, and `TaxInvoiceIssuanceStatus` notification types
- **Changed**: Notifications: reworked the Fulfillment Order Status payload and notification types
- **Removed**: Notifications: `FulfillmentOrderStatusNotification`, `FulfillmentShipment`, `FulfillmentShipmentPackage`, and `FulfillmentReturnItem` types from Fulfillment Order Status
- **Added**: A+ Content 2020-11-01: `create_media`, `get_media`, and `update_media` operations; Premium and Brand Story modules on `ContentModule`
- **Added**: Invoices 2024-06-19: `warehouse_code` parameter on invoice operations
- **Removed**: Invoices 2024-06-19: the usage plans of its 10 operations, so their `rate_limit:` defaults to `nil` and the retry of a 429 waits up to 1 second, then 1 to 2, then 3 to 4, and no longer by a rate
- **Added**: Fulfillment Inbound 2024-03-20: a usage plan of 2 requests a second for 40 operations that had none, so their `rate_limit:` defaults to 2.0 and the retry of a 429 waits 0.5 seconds, then 1, then 2
- **Added**: Support 2025-02-01: a usage plan of 0.1 requests a second for its three operations, which had none, so their `rate_limit:` defaults to 0.1 and the retry of a 429 waits 10 seconds, then 20, then 40
- **Added**: Vendor Invoices v1 and Vendor Direct Fulfillment Payments v1: additional party identifications, allowance details, and new party, tax, and date fields on invoices
- **Added**: Orders 2026-01-01: `promise_calculation_inputs` field on `FulfillmentOrder`; `asin` and `purchase_price` on `AssociatedOrderItem`
- **Added**: Delivery by Amazon 2022-07-01: `invoices` and `order_invoicing_status` fields on `GetInvoiceStatusResponse`; `invoice_id` parameter on `get_invoice_status`
- **Added**: Shipping v2: `link_carrier_account_put` operation, the PUT twin of `link_carrier_account`
- **Added**: Orders 2026-01-01: `cancel_order` operation; Amazon Autos fields `pre_fulfillment` on `Order`, `payment_application` and `trade_ins` on `OrderItem`, with new `OrderPreFulfillment`, `PaymentApplication`, `PaymentPreferences`, `Applicant`, `TradeIn`, and related types; `AMAZON_GLOBAL_STORE` program value
- **Changed**: Fulfillment Outbound 2020-07-01: `seller_return_reason_code` on `ReturnItem` is now optional
- **Added**: Finances 2024-06-19: new known values for related identifier names (`ADJUSTMENT_EVENT_ID`, `SELLER_REMOVAL_ORDER_ID`, `INVOICE_ID`)
- **Removed**: Transfers 2024-06-01: `PaymentMethodTypeList` type
- **Added**: Notifications: `included_issue_count`, `issues`, `issues_coverage`, `locale`, and `total_issue_count` on the Listings Item Issues Change payload
- **Added**: Action Items 2026-06-01: new API for discovering and dismissing action items surfaced by Amazon (`list_action_items`, `get_action_item`, `dismiss_action_item`)
- **Added**: Action Plans 2026-06-01: new API for creating and tracking action plans from pre-defined templates (`create_action_plan`, `get_action_plan`, `list_action_plans`)
- **Added**: Messaging 2026-04-20: new API for managing automated buyer-seller message configurations (`create_automation_configuration`, `list_automation_configurations`, `get_automation_configuration`, `update_automation_configuration`)
- **Changed**: The default `messaging` alias now points to Messaging 2026-04-20 instead of v1; the previous version remains available as `messaging_v1`
- **Added**: Listings Items 2021-08-01: `quantity_discount_plan` and `replenishment_discount` fields on `ItemOfferByMarketplace`
- **Added**: Services v1: `provider_service_job_reference_ids` parameter on `get_service_jobs`; `provider_service_job_reference_id` field on `ServiceJobProvider`
- **Added**: External Fulfillment Shipments 2024-09-11: `tracking_details` field (new `TrackingDetails` type) on `Package`
- **Added**: Notifications v1: `pro_number` field on `TrackingIdentifier`
- **Added**: Notifications: `pre_fulfillment_status` field on the Order Change `Summary`
- **Removed**: Support 2025-02-01: `case_filters`, `marketplace_id`, and `sort_field` fields on `ListCasesRequest` and `last_outbound_date` on `Case`, along with the `CaseFilters` and `DateFilter` types
- **Added**: Reports: `promotions_api_mapping_id` field on `DetailsByPromotion` (Promotion report), and on `CouponDetails` for both the Seller Coupon and Vendor Coupon reports, cross-referencing promotions with the new Promotions API
- **Added**: Data Kiosk Economics 2024-03-15: new fee types (coupon, deal, FBA disposal, FBA removal, fuel and logistics surcharge) and the `supportsDynamicSandbox` directive
- **Added**: Notifications: `ShipmentTrackingMilestoneChanged` now has a full envelope (`event_time`, `notification_metadata`, `notification_type`, `notification_version`, `payload_version`) and a payload carrying `shipment_tracking_milestone_changed_notification`, with new tracking types (`TrackingDetail`, `TrackingMilestone`, `TrackingEstimate`, `TrackingIdentifier`, `CarrierTracking`, and others)

## [5.5.0] - 2026-06-10

### Changed

- Configure client retries (`retries` option) to use rate-limit-aware exponential backoff with randomized jitter on HTTP 429 (throttling) responses, and fallback standard exponential backoff for other transient (5xx and network) errors

### Models

- **Added**: Amazon Warehousing and Distribution 2024-05-09: outbound order management (`list_outbounds`, `create_outbound`, `get_outbound`, `update_outbound`, `confirm_outbound`) and `get_label_page_types` for available label page types
- **Added**: Notifications v1: `send_test_notification` sandbox method; `filter_expression` field on `ProcessingDirective` for CEL-based payload filtering as an alternative to `event_filter`
- **Added**: Orders 2026-01-01: `fulfillment_orders` field on `Order` (EasyShip only); `breakdowns` field and new `OrderProceedsBreakdown` type on `OrderProceeds`
- **Added**: Orders v0: `approved_alternative_details` and `interim_status_detail` on `VerificationDetails`; `valid_interim_status_codes` on `RegulatedOrderVerificationStatus`
- **Added**: Services v1: `product_order_ids` and `tracking_ids` filter parameters on `get_service_jobs`; `linked_assets` field on `AssociatedItem` with new `LinkedAsset` type
- **Added**: Listings Restrictions 2021-08-01: optional `product_type` parameter on `get_listings_restrictions` for GTIN exemption evaluation
- **Added**: Product Type Definitions 2020-09-01: optional `parentage_level` parameter on `get_definitions_product_type`
- **Added**: Replenishment 2022-11-07: `filters` on `GetSellingPartnerMetrics` request; `brand_names`, `product_groups`, `skus`, and `fulfillment_channel_types` filters on `ListOfferMetrics` and `ListOffers`; `brand_name` and `product_group` fields on offer metrics response
- **Changed**: Orders 2026-01-01: `ItemProceedsBreakdown` fields `subtotal` and `type` are now required

## [5.4.0] - 2026-05-18

### Added

- `InternalFailure` error class
- Optional `enableContentEncodingUrlHeader` parameter on Feeds and Reports document endpoints

### Changed

- Drop support for Ruby 3.2

### Models

- **Added**: New offer fields, filter, and metric in Replenishment 2022-11-07
- **Added**: `similar_items` field in Product Pricing 2022-05-01 competitive summary

## [5.3.1] - 2026-02-28

### Fixed

- Enforce non-null on required type attributes in generated code and RBS signatures

## [5.3.0] - 2026-02-26

### Models

- **Added**: Data Kiosk Sales and Traffic 2024-04-24 query
- **Removed**: Fulfillment plan endpoints from Orders v0
- **Removed**: Shipment confirmation endpoints from Vendor Shipments v1
- **Removed**: Amazon Motors endpoints from Messaging v1

## [5.2.0] - 2026-01-29

### Models

- **Added**: Orders API 2026-01-01

## [5.1.0] - 2026-01-26

### Changed

- Accept pre-configured HTTP client in `API#initialize`

### Removed

- Remove `API#use`, `API#via`, and `API#retriable` methods

## [5.0.0] - 2025-11-30

### Added

- Type-safe parsing for Data Kiosk GraphQL responses
- Parse SP-API notifications with type-safe data structures
- Parse SP-API feed schemas with type-safe data structures
- Parse SP-API report schemas with type-safe data structures
- Add notification parse tests with fixtures from Amazon docs
- Add typed response for `Peddler::LWA.request`
- Integrate Zeitwerk for autoloading (improves startup time)

### Changed

- All HTTP errors (4xx and 5xx) now raise `Peddler::Error` exceptions
- Simplify typed response handling - `parse` always returns typed responses, use `to_h` for raw Hash
- Make Nokogiri a required dependency for S3 error parsing
- Rename `Peddler::Token` to `Peddler::LWA` for clarity and consistency
- Move API typed parsers from `Peddler::Types::*` to `Peddler::APIs::*` namespace

### Fixed

- Fix Zeitwerk inflection for plural acronyms (URLs, APIs)

### Removed

- Remove deprecated `Response.decorate` method (use `Response.new` instead)
- Remove obsolete `raise_on_server_errors` configuration option
- Remove `API#through` alias (use `API#via` instead)
- Remove deprecated `Token::Error` class
- Remove `typed` helpers (use `parse` directly)

### Models

- **Added**: Data Kiosk API support with four schema versions
- **Fixed**: Notification schemas marking optional fields as required
- **Fixed**: Incorrect type generation for B2B notification objects
- **Fixed**: Patch missing and incorrect data in notification schemas from Amazon's OpenAPI models
- **Fixed**: Separate colliding APIs in external-fulfillment and finances directories

## [4.9.0] - 2025-10-01

### Changed

- Upgrade structure gem to 4.0 for improved optional attribute handling
- Regenerate all type classes with attribute? for optional fields
- Treat OpenAPI types with additionalProperties as Hash instead of generating empty Structure classes

### Fixed

- Fix missing sandbox rules in some API methods
- Generate X-Amz-Date header per request instead of memoizing stale timestamps

## [4.8.0] - 2025-09-22

### Changed

- Replace Money gem with lightweight Data class for money types
- Simplify RBS setup with local signatures instead of external collections

### Fixed

- Fix NoMethodError when requiring individual API files without main peddler.rb

### Removed

- Remove Money gem dependency

## [4.7.0] - 2025-09-21

### Added

- Add RBS type signatures for all API classes and types
- Add auto-generation of RBS signatures from OpenAPI specifications
- Add Steep type checking support with `bundle exec steep check`

### Fixed

- Fix all type checking issues across the codebase

### Changed

- Refactor code generator and templates for cleaner output

## [4.6.1] - 2025-09-15

### Fixed

- Strip `is_` prefix from boolean attributes

## [4.6.0] - 2025-09-15

### Added

- Add typed responses with `typed` method for type-safe API responses using Structure gem

## [4.5.0] - 2025-06-26

### Added

- Add `download_report_document` helper method to Reports API (2021-06-30)
- Handle Amazon S3 errors
- Add configuration option `raise_on_server_errors` to opt into v5.0 error handling behavior

### Changed

- Update Amazon API models with new Customer Feedback API (2024-06-01) and updates to Finances (2024-06-19), Orders (v0), and Vendor Shipments (v1) APIs

### Deprecated

- **Server errors (5xx) returning response objects** - This behavior is deprecated. In v5.0, all HTTP errors (4xx and 5xx) will raise `Peddler::Error` exceptions. Set `Peddler.raise_on_server_errors = true` to adopt the new behavior now.

### Fixed

- Handle transient token errors

## [4.4.0] - 2025-05-30

### Added

- Handle array parameters
- Add shortcuts for the latest api version

### Changed

- Handle token errors in Peddler::Error

### Fixed

- URL-encode path parameters in generated API

## [4.3.1] - 2025-05-04

### Fixed

- Use response instead of cause in Token::Error for semantic correctness

## [4.3.0] - 2025-05-02

### Added

- New Seller Wallet API

## [4.2.0] - 2025-03-18

### Added

- New Finances version
- New Vehicles API
- Changes to various APIs

### Fixed

- Fix duplicate method definition in ShippingV2 API

### [4.1.1] - 2024-12-17

### Added

- Make retries configurable

### Fixed

- Meter requests only if a rate limit is given

## [4.0.1] - 2024-12-13

### Fixed

- Add kwargs to define_method to fix argument error when calling HTTP methods
- Normalize error class names from screaming snake case

## [4.0.0] - 2024-12-13

### Changed

- Pluralize the namespaces `APIs` and `Errors` for consistency. Direct references will need to be updated

### Added

- Allow custom parser
- Marketplace.id and Marketplace.ids shorthands
- Add new operations to Fulfillment Inbound v2024-03-20
- Add upload_feed_document method to Feeds API
- Add Ireland marketplace

### Fixed

- Set failed http response in a custom attribute instead of cause

## [3.0.0] - 2024-10-04

### Added

- Add new APIS (Application Integrations 2024-04-01, Finances 2024-06-19, Invoices 2024-06-19)
- Implement sandbox mode
- Add convenience methods for the APIs at the top level
- Add marketplace model

### Changed

- Complete rewrite—now wraps the Selling Partner API (SP-API)

### Fixed

- Refactor token to handle authorization workflows

## [2.4.5] - 2021-04-23

### Added

- Add Poland endpoint

## [2.4.4] - 2020-10-30

### Added

- Add Sweden endpoint

## [2.4.3] - 2020-08-07

### Fixed

- Fix file permission issue in published gem

## [2.4.2] - 2020-08-03 [YANKED]

### Fixed

- Work around another bad charset name?
- Parse XML browse tree data reports

### Removed

- Do not support Ruby 2.4

## [2.4.1] - 2020-05-05

### Added

- Support for binary files in the Feeds API

## [2.4.0] - 2020-04-13

### Added

- Add Netherlands endpoint

### Fixed

- Work around bad charset name

## 2.3.0 - 2020-01-27

### Added

- Add Egypt, Saudi Arabia, and Singapore endpoints
- Add Easy Ship API
- Add Shipment Invoicing API
- Support Ruby 2.7

### Removed

- Remove China. It is no longer supported starting 1st October 2019.
- Remove Off-Amazon Payments. This is no longer under the MWS umbrella and has its own official Ruby client.

## 2.2.0 - 2019-09-04

### Added

- Add Amazon United Arab Emirates to marketplaces.

### Fixed

- Fix query format in FulfillmentOutboundShipment#GetFulfillmentPreview.
- Handle missing error response in HTTP status error

## [2.1.1] - 2019-04-05

### Fixed

- Parse flat files correctly if charset passed in response header.

### Removed

- Do not support Ruby 2.3.

## [2.1.0] - 2019-02-15

### Added

- Add Amazon Turkey to marketplaces.

### Fixed

- Work around upstream bug in FulfillmentInboundShipment#get_prep_instructions_for_asin.

## [2.0.4] - 2018-07-02

### Fixed

- Properly massage inbound shipment items in FulfillmentInboundShipment#create_inbound_shipment and FulfillmentInboundShipment#update_inbound_shipment_plan.
- Require inbound shipment items argument.

## 2.0.3 - 2018-06-29

### Fixed

- Structure nested structured lists.

## 2.0.2 - 2018-06-22

### Fixed

- Parse flat files with blank rows.

## 2.0.1 - 2018-06-01

### Fixed

- Fix FulfillmentInboundShipment#create_inbound_shipment_plan.

## [2.0.0] - 2018-03-02

### Added

- Allow using country code instead of ID when setting marketplace in a client.

### Changed

- Do not default to primary marketplace in any operation.
- Shorten #primary_marketplace_id to #marketplace in client.
- Use custom errors for MWS specific errors.
- Update list of error codes created up front.
- Add mws prefix to MWS header accessors.
- Fix parameters of FulfillmentOutboundShipment#list_all_fulfillment_orders.

### Removed

- Remove custom error callbacks.
- Remove deprecated methods in Client.
- Remove ENV var for Client#primary_marketplace_id.
- Remove ENV var for Client#merchant_id.
- Do not support Ruby 2.2.

## [1.6.7] - 2018-03-02

### Added

- Improve enabling new error handler.

### Changed

- Do not support Ruby 2.1.

## [1.6.6] - 2018-02-22

### Changed

- Bump mininum version of Jeff dependency because Amazon no longer supports the
  deprecated Content-MD5 header.
- Leave it up to user to use Hash#dig polyfill.
- Remove errors there's no value in creating up front.

## [1.6.5] - 2017-12-08

### Changed

- Optional arguments when instantiating errors for more legible tests.

## [1.6.4] - 2017-12-08

### Added

- Add InternalError and InvalidAccessKeyId error codes.

## [1.6.3] - 2017-09-25

### Added

- Add Amazon Brazil marketplace.

### Changed

- Updated hostnames for MWS endpoints.

## [1.6.2] - 2017-09-13

### Added

- Add Amazon Australia marketplace.
- Add ListReturnReasonCodes and CreateFulfillmentReturn operations to the
  FulfillmentOutboundShipment client.

### Fixed

- Parse UTF8-encoded flat files correctly.

## [1.6.1] - 2017-05-24

### Changed

- Scrub body of flat file response.
- Encode flat file request bodies.
- Clear request body after posting successfully.

### Fixed

- Handle when headers have no quota metadata.

## [1.6.0] - 2017-02-15

### Added

- Parse MWS headers.
- Delegate to Hash#dig in Peddler::XMLParser.
- Add InvalidRequest and MalformedInput to known error codes.

### Changed

- Use ContentMD5Value parameter instead of Content-MD5 header. To retain old
  behaviour, peg version of the Jeff gem to ~> 1.5.

### Fixed

- Post multibyte characters correctly.
- Fix parsing XML with 'Message'.

## [1.5.0] - 2017-01-13

### Added

- Add GetInboundGuidanceForSKU, GetInboundGuidanceForASIN, GetPreorderInfo,
  ConfirmPreorder, GetPrepInstructionsForSKU, GetPrepInstructionsForASIN,
  GetUniquePackageLabels, and GetPalletLabels operations to the
  FullfillmentInboundShipment client.
- Add known error types to Peddler::Errors.

### Fixed

- Don't camelise symbol keys with capital letters.
- Parse XML reports.

## [1.4.1] - 2016-09-03

### Changed

- Make Errors::Builder thread-safe.

### Fixed

- Support pallet lists in the FullfillmentInboundShipment/PutTransportContent
  operation.

## [1.4.0] - 2016-08-15

### Added

- Add GetPackageTrackingDetails operation to the FulfillmentOutboundShipment
  client.
- Add GetMyFeesEstimate operation to the Products client.

### Changed

- Raise error if one of two required keywords is not specified when listing
  orders.
- Add optional handler that makes API errors more expressive. This will become
  default next major version bump.

### Removed

- Remove obsolete Webstore API, Cart Information, and Customer Information
  APIs.

### Fixed

- Parse summaries of non-English flat files.
- Fix Excon error handling after breaking changes in its 0.50.0 release.

## [1.3.0] - 2016-01-21

### Added

- Add Merchant Fulfillment API.

## [1.2.0] - 2016-01-06

### Added

- Rewrite VCR Matcher.

## [1.1.1] - 2015-12-27

### Changed

- Encode with CP-1252 in place of ISO-8859-1.
- Encode with Windows-31J in place of Shift_JIS.

### Fixed

- Fix CancelFeedSubmissions operation in the Feeds client.

## [1.1.0] - 2015-10-28

### Added

- Add GetLowestPricedOffersForSKU and GetLowestPricedOffersForASIN operations
  to the Products client.

## [1.0.2] - 2015-10-25

### Fixed

- Improve XML parser: not all top nodes end with "Result"

## [1.0.1] - 2015-09-25

### Added

- Extract VCR matcher to a reusable file

### Fixed

- Improve XML parser: handle responses with no Content-Type header

## 1.0.0 - 2015-08-25

[Unreleased]: https://github.com/hakanensari/peddler/compare/v5.5.0...HEAD
[5.5.0]: https://github.com/hakanensari/peddler/compare/v5.4.0...v5.5.0
[5.4.0]: https://github.com/hakanensari/peddler/compare/v5.3.1...v5.4.0
[5.3.1]: https://github.com/hakanensari/peddler/compare/v5.3.0...v5.3.1
[5.3.0]: https://github.com/hakanensari/peddler/compare/v5.2.0...v5.3.0
[5.2.0]: https://github.com/hakanensari/peddler/compare/v5.1.0...v5.2.0
[5.1.0]: https://github.com/hakanensari/peddler/compare/v5.0.0...v5.1.0
[5.0.0]: https://github.com/hakanensari/peddler/compare/v4.9.0...v5.0.0
[4.9.0]: https://github.com/hakanensari/peddler/compare/v4.8.0...v4.9.0
[4.8.0]: https://github.com/hakanensari/peddler/compare/v4.7.0...v4.8.0
[4.7.0]: https://github.com/hakanensari/peddler/compare/v4.6.1...v4.7.0
[4.6.1]: https://github.com/hakanensari/peddler/compare/v4.6.0...v4.6.1
[4.6.0]: https://github.com/hakanensari/peddler/compare/v4.5.0...v4.6.0
[4.5.0]: https://github.com/hakanensari/peddler/compare/v4.4.0...v4.5.0
[4.4.0]: https://github.com/hakanensari/peddler/compare/v4.3.1...v4.4.0
[4.3.1]: https://github.com/hakanensari/peddler/compare/v4.3.0...v4.3.1
[4.3.0]: https://github.com/hakanensari/peddler/compare/v4.2.0...v4.3.0
[4.2.0]: https://github.com/hakanensari/peddler/compare/v4.1.1...v4.2.0
[4.1.1]: https://github.com/hakanensari/peddler/compare/v4.0.1...v4.1.1
[4.0.1]: https://github.com/hakanensari/peddler/compare/v4.0.0...v4.0.1
[4.0.0]: https://github.com/hakanensari/peddler/compare/v3.0.0...v4.0.0
[3.0.0]: https://github.com/hakanensari/peddler/compare/v2.4.5...v3.0.0
[2.4.5]: https://github.com/hakanensari/peddler/compare/v2.4.4...v2.4.5
[2.4.4]: https://github.com/hakanensari/peddler/compare/v2.4.3...v2.4.4
[2.4.3]: https://github.com/hakanensari/peddler/compare/v2.4.2...v2.4.3
[2.4.2]: https://github.com/hakanensari/peddler/compare/v2.4.1...v2.4.2
[2.4.1]: https://github.com/hakanensari/peddler/compare/v2.4.0...v2.4.1
[2.4.0]: https://github.com/hakanensari/peddler/compare/v2.3.0...v2.4.0
[2.1.1]: https://github.com/hakanensari/peddler/compare/v2.1.0...v2.1.1
[2.1.0]: https://github.com/hakanensari/peddler/compare/v2.0.4...v2.1.0
[2.0.4]: https://github.com/hakanensari/peddler/compare/v2.0.3...v2.0.4
[2.0.0]: https://github.com/hakanensari/peddler/compare/v1.6.7...v2.0.0
[1.6.7]: https://github.com/hakanensari/peddler/compare/v1.6.6...v1.6.7
[1.6.6]: https://github.com/hakanensari/peddler/compare/v1.6.5...v1.6.6
[1.6.5]: https://github.com/hakanensari/peddler/compare/v1.6.4...v1.6.5
[1.6.4]: https://github.com/hakanensari/peddler/compare/v1.6.3...v1.6.4
[1.6.3]: https://github.com/hakanensari/peddler/compare/v1.6.2...v1.6.3
[1.6.2]: https://github.com/hakanensari/peddler/compare/v1.6.1...v1.6.2
[1.6.1]: https://github.com/hakanensari/peddler/compare/v1.6.0...v1.6.1
[1.6.0]: https://github.com/hakanensari/peddler/compare/v1.5.0...v1.6.0
[1.5.0]: https://github.com/hakanensari/peddler/compare/v1.4.1...v1.5.0
[1.4.1]: https://github.com/hakanensari/peddler/compare/v1.4.0...v1.4.1
[1.4.0]: https://github.com/hakanensari/peddler/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/hakanensari/peddler/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/hakanensari/peddler/compare/v1.1.1...v1.2.0
[1.1.1]: https://github.com/hakanensari/peddler/compare/v1.1.0...v1.1.1
[1.1.0]: https://github.com/hakanensari/peddler/compare/v1.0.2...v1.1.0
[1.0.2]: https://github.com/hakanensari/peddler/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/hakanensari/peddler/compare/v1.0.0...v1.0.1
