=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class ReviewsApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Get review
    # Returns one review (the bare `Review` object — NOT wrapped in `{ data: ... }`). Scoped to the authenticated workspace via the listings join — reviews that don't belong to the workspace return 404 (we don't differentiate to avoid leaking other customers' ids).  A review of an inactive listing returns `403 listing_inactive`. Inactive listings keep syncing; activate the listing to use it here.
    # @param id [Integer] Internal Repull review id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @return [GetReview200Response]
    def get_review(id, opts = {})
      data, _status_code, _headers = get_review_with_http_info(id, opts)
      data
    end

    # Get review
    # Returns one review (the bare &#x60;Review&#x60; object — NOT wrapped in &#x60;{ data: ... }&#x60;). Scoped to the authenticated workspace via the listings join — reviews that don&#39;t belong to the workspace return 404 (we don&#39;t differentiate to avoid leaking other customers&#39; ids).  A review of an inactive listing returns &#x60;403 listing_inactive&#x60;. Inactive listings keep syncing; activate the listing to use it here.
    # @param id [Integer] Internal Repull review id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @return [Array<(GetReview200Response, Integer, Hash)>] GetReview200Response data, response status code and response headers
    def get_review_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReviewsApi.get_review ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReviewsApi.get_review"
      end
      # resource path
      local_var_path = '/v1/reviews/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      header_params[:'X-Schema'] = opts[:'x_schema'] if !opts[:'x_schema'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetReview200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReviewsApi.get_review",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReviewsApi#get_review\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List reviews
    # Cursor-paginated guest + host review stream for the workspace. This surface returns the complete cross-channel history — separate from `/v1/channels/airbnb/reviews` which hits Airbnb live.  `?offset=` is also accepted as a first-class alias for shallow paging (0..10000) — see the `offset` parameter below. Mutually exclusive with `cursor`.  **Reviews from a connected PMS** (Guesty, Hostaway, Hospitable) are in the same stream, with `pms` naming the PMS and `platform` the channel the guest wrote on (so `platform=airbnb` includes Airbnb reviews relayed by a PMS). They arrive with the PMS's first import and then within 30 minutes of the PMS receiving them. When the same stay's review comes both from a channel you connected directly and from a PMS, it is returned once: the channel's copy wins.  Filters: `platform` (`airbnb`|`booking`|`vrbo`|`expedia`), `listing_id` (internal Repull listing id), `rating_min` / `rating_max` (inclusive bounds, 0..5), `status` (`responded`|`unanswered`|`all`), `reviewer_role` (`guest` (default) | `host` | `all`).  **Inactive listings:** reviews of inactive listings are left out of the page and of `pagination.total`. Filtering by an inactive `listing_id` returns `403 listing_inactive`. Inactive listings keep syncing; activate the listing to use it here.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account Only the records of one connected account, as &#x60;provider:externalAccountId&#x60; — the pair from a webhook &#x60;account&#x60; block, &#x60;connect.session.completed&#x60;, or &#x60;GET /v1/connect/{provider}&#x60; → &#x60;accounts&#x60;. &#x60;externalAccountId&#x60; is the platform&#39;s own id (e.g. &#x60;airbnb:79730216&#x60;, &#x60;booking:17627428&#x60;, &#x60;booking_extranet:20123456&#x60;). The old Extranet / Vrbo login ids (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still work until 2027-02-12. A record belongs to an account when it is on that account&#39;s listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page.
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :cursor Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Integer] :limit  (default to 20)
    # @option opts [String] :platform 
    # @option opts [Integer] :listing_id Restrict to one internal Repull listing.
    # @option opts [Float] :rating_min 
    # @option opts [Float] :rating_max 
    # @option opts [String] :status &#x60;responded&#x60; — host has replied. &#x60;unanswered&#x60; — host has not replied. &#x60;all&#x60; — no filter.
    # @option opts [String] :reviewer_role &#x60;guest&#x60; (default) — reviews written by guests about the host/property. &#x60;host&#x60; — reviews written by the host about guests. &#x60;all&#x60; — both. (default to 'guest')
    # @return [ReviewListResponse]
    def list_reviews(opts = {})
      data, _status_code, _headers = list_reviews_with_http_info(opts)
      data
    end

    # List reviews
    # Cursor-paginated guest + host review stream for the workspace. This surface returns the complete cross-channel history — separate from &#x60;/v1/channels/airbnb/reviews&#x60; which hits Airbnb live.  &#x60;?offset&#x3D;&#x60; is also accepted as a first-class alias for shallow paging (0..10000) — see the &#x60;offset&#x60; parameter below. Mutually exclusive with &#x60;cursor&#x60;.  **Reviews from a connected PMS** (Guesty, Hostaway, Hospitable) are in the same stream, with &#x60;pms&#x60; naming the PMS and &#x60;platform&#x60; the channel the guest wrote on (so &#x60;platform&#x3D;airbnb&#x60; includes Airbnb reviews relayed by a PMS). They arrive with the PMS&#39;s first import and then within 30 minutes of the PMS receiving them. When the same stay&#39;s review comes both from a channel you connected directly and from a PMS, it is returned once: the channel&#39;s copy wins.  Filters: &#x60;platform&#x60; (&#x60;airbnb&#x60;|&#x60;booking&#x60;|&#x60;vrbo&#x60;|&#x60;expedia&#x60;), &#x60;listing_id&#x60; (internal Repull listing id), &#x60;rating_min&#x60; / &#x60;rating_max&#x60; (inclusive bounds, 0..5), &#x60;status&#x60; (&#x60;responded&#x60;|&#x60;unanswered&#x60;|&#x60;all&#x60;), &#x60;reviewer_role&#x60; (&#x60;guest&#x60; (default) | &#x60;host&#x60; | &#x60;all&#x60;).  **Inactive listings:** reviews of inactive listings are left out of the page and of &#x60;pagination.total&#x60;. Filtering by an inactive &#x60;listing_id&#x60; returns &#x60;403 listing_inactive&#x60;. Inactive listings keep syncing; activate the listing to use it here.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account Only the records of one connected account, as &#x60;provider:externalAccountId&#x60; — the pair from a webhook &#x60;account&#x60; block, &#x60;connect.session.completed&#x60;, or &#x60;GET /v1/connect/{provider}&#x60; → &#x60;accounts&#x60;. &#x60;externalAccountId&#x60; is the platform&#39;s own id (e.g. &#x60;airbnb:79730216&#x60;, &#x60;booking:17627428&#x60;, &#x60;booking_extranet:20123456&#x60;). The old Extranet / Vrbo login ids (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still work until 2027-02-12. A record belongs to an account when it is on that account&#39;s listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page.
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :cursor Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Integer] :limit  (default to 20)
    # @option opts [String] :platform 
    # @option opts [Integer] :listing_id Restrict to one internal Repull listing.
    # @option opts [Float] :rating_min 
    # @option opts [Float] :rating_max 
    # @option opts [String] :status &#x60;responded&#x60; — host has replied. &#x60;unanswered&#x60; — host has not replied. &#x60;all&#x60; — no filter.
    # @option opts [String] :reviewer_role &#x60;guest&#x60; (default) — reviews written by guests about the host/property. &#x60;host&#x60; — reviews written by the host about guests. &#x60;all&#x60; — both. (default to 'guest')
    # @return [Array<(ReviewListResponse, Integer, Hash)>] ReviewListResponse data, response status code and response headers
    def list_reviews_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReviewsApi.list_reviews ...'
      end
      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] > 10000
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling ReviewsApi.list_reviews, must be smaller than or equal to 10000.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] < 0
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling ReviewsApi.list_reviews, must be greater than or equal to 0.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 100
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling ReviewsApi.list_reviews, must be smaller than or equal to 100.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling ReviewsApi.list_reviews, must be greater than or equal to 1.'
      end

      allowable_values = ["airbnb", "booking", "vrbo", "expedia"]
      if @api_client.config.client_side_validation && opts[:'platform'] && !allowable_values.include?(opts[:'platform'])
        fail ArgumentError, "invalid value for \"platform\", must be one of #{allowable_values}"
      end
      if @api_client.config.client_side_validation && !opts[:'rating_min'].nil? && opts[:'rating_min'] > 5
        fail ArgumentError, 'invalid value for "opts[:"rating_min"]" when calling ReviewsApi.list_reviews, must be smaller than or equal to 5.'
      end

      if @api_client.config.client_side_validation && !opts[:'rating_min'].nil? && opts[:'rating_min'] < 0
        fail ArgumentError, 'invalid value for "opts[:"rating_min"]" when calling ReviewsApi.list_reviews, must be greater than or equal to 0.'
      end

      if @api_client.config.client_side_validation && !opts[:'rating_max'].nil? && opts[:'rating_max'] > 5
        fail ArgumentError, 'invalid value for "opts[:"rating_max"]" when calling ReviewsApi.list_reviews, must be smaller than or equal to 5.'
      end

      if @api_client.config.client_side_validation && !opts[:'rating_max'].nil? && opts[:'rating_max'] < 0
        fail ArgumentError, 'invalid value for "opts[:"rating_max"]" when calling ReviewsApi.list_reviews, must be greater than or equal to 0.'
      end

      allowable_values = ["responded", "unanswered", "all"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      allowable_values = ["guest", "host", "all"]
      if @api_client.config.client_side_validation && opts[:'reviewer_role'] && !allowable_values.include?(opts[:'reviewer_role'])
        fail ArgumentError, "invalid value for \"reviewer_role\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/reviews'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account'] = opts[:'account'] if !opts[:'account'].nil?
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
      query_params[:'offset'] = opts[:'offset'] if !opts[:'offset'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'platform'] = opts[:'platform'] if !opts[:'platform'].nil?
      query_params[:'listingId'] = opts[:'listing_id'] if !opts[:'listing_id'].nil?
      query_params[:'rating_min'] = opts[:'rating_min'] if !opts[:'rating_min'].nil?
      query_params[:'rating_max'] = opts[:'rating_max'] if !opts[:'rating_max'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'reviewerRole'] = opts[:'reviewer_role'] if !opts[:'reviewer_role'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      header_params[:'X-Schema'] = opts[:'x_schema'] if !opts[:'x_schema'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ReviewListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReviewsApi.list_reviews",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReviewsApi#list_reviews\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Reply to a review on any channel
    # Resolves the review, reads its channel and dispatches the reply. Channel-neutral: you do not need to know where the review came from.  Replies work on Airbnb, Booking.com, VRBO and Expedia. Each channel accepts one reply per review (VRBO: a second is `409 already_replied`; a review VRBO no longer takes a response to is `409 reply_not_allowed`). On VRBO the response is signed with a name — the connected account's host name, or `name` if you send it. On Expedia the reply is posted through the connected Partner Central login as a job: the answer is `201` with `status: \"queued\"` and the job's `jobId`, and the reply appears on the review (`response` on `GET /v1/reviews/{id}`) after the next sync. Expedia refusing it is `422 invalid_params`; Partner Central not completing it is `502 expedia_error`. A review from a channel without a reply API returns `422 unsupported_channel` naming the channels that do work.  **Reviews read from a PMS** (`pms` set on the review — Guesty, Hostaway, Hospitable, …) are answered through that PMS. Guesty and Hospitable reply on Airbnb and Booking.com reviews; Hospitable takes one response per review while the channel's window is open, and refuses otherwise with `422 pms_rejected` carrying its reason. A PMS whose API has no reply returns `422 pms_write_unsupported` naming it (Hostaway today); `GET /v1/connect/{provider}` → `capabilities.pms.reviews.reply` says so beforehand. A revoked PMS connection is `403 connection_reauth_required`.  **Booking.com moderates replies.** Every reply is checked by Booking.com before guests see it. The answer (and `GET /v1/reviews/{id}` from then on) carries `response` as Booking.com holds it and `replyStatus`: `pending` (awaiting Booking.com's approval), `published` (approved) or `rejected`. Repull reads the review back from Booking.com right after the reply is sent, and the review sync keeps `replyStatus` current — no webhook needed. Before sending, Repull reads what Booking.com holds: a review that already has a reply (sent through Repull or straight on the Extranet) is `409 already_replied` carrying that reply, `replyStatus` and `replyStatusAt`; a review with a score but no written comment is `422 reply_not_allowed` (Booking.com takes no reply to it). When Booking.com **rejected** the reply, send the edited text with this same call: Repull sends it as an edit through the property's Booking.com Extranet login (Booking.com's Reviews API cannot change a reply), and the review goes back to `pending`. Without an Extranet login for the property the edit is `409 reply_edit_unavailable` — edit it in the Booking.com Extranet. Booking.com shows no reason per rejected reply, only its reply guidelines. Booking.com refusing the reply as sent is `422 booking_rejected` with Booking.com's own reason in `message` (resending the same text is refused again); Booking.com not completing the request (an outage or timeout on their side) is `502 booking_error` — retry with backoff.  To review a guest (Airbnb, Vrbo and Expedia), use `POST /v1/reviews/{id}/guest-review`.  **Inactive listings:** a review of an inactive listing returns `403 listing_inactive` and no reply reaches the channel. Activate the listing first.
    # @param id [Integer] Internal Repull review id.
    # @param reply_to_review_request [ReplyToReviewRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ReplyToReview201Response]
    def reply_to_review(id, reply_to_review_request, opts = {})
      data, _status_code, _headers = reply_to_review_with_http_info(id, reply_to_review_request, opts)
      data
    end

    # Reply to a review on any channel
    # Resolves the review, reads its channel and dispatches the reply. Channel-neutral: you do not need to know where the review came from.  Replies work on Airbnb, Booking.com, VRBO and Expedia. Each channel accepts one reply per review (VRBO: a second is &#x60;409 already_replied&#x60;; a review VRBO no longer takes a response to is &#x60;409 reply_not_allowed&#x60;). On VRBO the response is signed with a name — the connected account&#39;s host name, or &#x60;name&#x60; if you send it. On Expedia the reply is posted through the connected Partner Central login as a job: the answer is &#x60;201&#x60; with &#x60;status: \&quot;queued\&quot;&#x60; and the job&#39;s &#x60;jobId&#x60;, and the reply appears on the review (&#x60;response&#x60; on &#x60;GET /v1/reviews/{id}&#x60;) after the next sync. Expedia refusing it is &#x60;422 invalid_params&#x60;; Partner Central not completing it is &#x60;502 expedia_error&#x60;. A review from a channel without a reply API returns &#x60;422 unsupported_channel&#x60; naming the channels that do work.  **Reviews read from a PMS** (&#x60;pms&#x60; set on the review — Guesty, Hostaway, Hospitable, …) are answered through that PMS. Guesty and Hospitable reply on Airbnb and Booking.com reviews; Hospitable takes one response per review while the channel&#39;s window is open, and refuses otherwise with &#x60;422 pms_rejected&#x60; carrying its reason. A PMS whose API has no reply returns &#x60;422 pms_write_unsupported&#x60; naming it (Hostaway today); &#x60;GET /v1/connect/{provider}&#x60; → &#x60;capabilities.pms.reviews.reply&#x60; says so beforehand. A revoked PMS connection is &#x60;403 connection_reauth_required&#x60;.  **Booking.com moderates replies.** Every reply is checked by Booking.com before guests see it. The answer (and &#x60;GET /v1/reviews/{id}&#x60; from then on) carries &#x60;response&#x60; as Booking.com holds it and &#x60;replyStatus&#x60;: &#x60;pending&#x60; (awaiting Booking.com&#39;s approval), &#x60;published&#x60; (approved) or &#x60;rejected&#x60;. Repull reads the review back from Booking.com right after the reply is sent, and the review sync keeps &#x60;replyStatus&#x60; current — no webhook needed. Before sending, Repull reads what Booking.com holds: a review that already has a reply (sent through Repull or straight on the Extranet) is &#x60;409 already_replied&#x60; carrying that reply, &#x60;replyStatus&#x60; and &#x60;replyStatusAt&#x60;; a review with a score but no written comment is &#x60;422 reply_not_allowed&#x60; (Booking.com takes no reply to it). When Booking.com **rejected** the reply, send the edited text with this same call: Repull sends it as an edit through the property&#39;s Booking.com Extranet login (Booking.com&#39;s Reviews API cannot change a reply), and the review goes back to &#x60;pending&#x60;. Without an Extranet login for the property the edit is &#x60;409 reply_edit_unavailable&#x60; — edit it in the Booking.com Extranet. Booking.com shows no reason per rejected reply, only its reply guidelines. Booking.com refusing the reply as sent is &#x60;422 booking_rejected&#x60; with Booking.com&#39;s own reason in &#x60;message&#x60; (resending the same text is refused again); Booking.com not completing the request (an outage or timeout on their side) is &#x60;502 booking_error&#x60; — retry with backoff.  To review a guest (Airbnb, Vrbo and Expedia), use &#x60;POST /v1/reviews/{id}/guest-review&#x60;.  **Inactive listings:** a review of an inactive listing returns &#x60;403 listing_inactive&#x60; and no reply reaches the channel. Activate the listing first.
    # @param id [Integer] Internal Repull review id.
    # @param reply_to_review_request [ReplyToReviewRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ReplyToReview201Response, Integer, Hash)>] ReplyToReview201Response data, response status code and response headers
    def reply_to_review_with_http_info(id, reply_to_review_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReviewsApi.reply_to_review ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReviewsApi.reply_to_review"
      end
      # verify the required parameter 'reply_to_review_request' is set
      if @api_client.config.client_side_validation && reply_to_review_request.nil?
        fail ArgumentError, "Missing the required parameter 'reply_to_review_request' when calling ReviewsApi.reply_to_review"
      end
      # resource path
      local_var_path = '/v1/reviews/{id}/reply'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      # HTTP header 'Content-Type'
      content_type = @api_client.select_header_content_type(['application/json'])
      if !content_type.nil?
          header_params['Content-Type'] = content_type
      end

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(reply_to_review_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ReplyToReview201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReviewsApi.reply_to_review",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReviewsApi#reply_to_review\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Review a guest
    # Submit your review of a guest — a review with `reviewerRole: \"host\"` from `GET /v1/reviews?reviewerRole=host`. Airbnb, Vrbo and Expedia let hosts review guests; a review from another channel returns `422 unsupported_channel`.  **Airbnb — publishes it, final:** Airbnb has no draft and does not allow edits; a second submission is `409 review_already_submitted`. Airbnb accepts it up to 14 days after checkout (`expiresAt`); after that, `409 review_window_closed`. Required: `publicReview`, `isRevieweeRecommended` (whether you would host the guest again), and a 1–5 rating for **each** of `cleanliness`, `communication` and `respect_house_rules` — send `rating` to use one score for all three, `categoryRatings` to score them individually, or both (`rating` fills any category you did not rate). Optional: `privateFeedback`, a note to the guest that is not published.  ```json {   \"publicReview\": \"Joanne was a great guest.\",   \"rating\": 5,   \"privateFeedback\": \"Thanks for leaving the place so tidy!\",   \"isRevieweeRecommended\": true } ```  **Vrbo — Vrbo's \"Rate guest\":** stars and \"would you rent to this guest again\", with no text, and never shown to the guest. `rating` (the overall experience, 1–5) is required; `categoryRatings` (cleanliness, communication, respect_house_rules) and `isRevieweeRecommended` are optional. `publicReview` and `privateFeedback` must be left out or empty (typed SDKs send them empty) — text is refused by name. A stay already rated is `409 review_already_submitted`; one Vrbo no longer takes a rating for, `409 review_window_closed`.  ```json { \"rating\": 5, \"categoryRatings\": [{ \"category\": \"cleanliness\", \"rating\": 4 }], \"isRevieweeRecommended\": true } ```  **Expedia — Partner Central's \"Rate guest\":** the same form as Vrbo's, and the same body: `rating` (overall, 1–5) is required; `categoryRatings` (cleanliness, communication, respect_house_rules) and `isRevieweeRecommended` (would you host them again) are optional; `publicReview` and `privateFeedback` must be left out or empty — text is refused by name. It is sent through the connected Partner Central login as a job: `200` with `data` (`platform: \"expedia\"`, `submitted`, `rating` as sent) and the `jobId`, or `202` with the `jobId` to poll at `GET /v1/channels/expedia/jobs/{jobId}` while Partner Central is still working. Expedia refusing the rating is `422 expedia_rejected`. To ask the guest of a stay to review it instead, use `POST /v1/channels/expedia/reviews/{id}/request-review`.  A request missing a required piece is refused with `422 invalid_params` naming it, before anything is sent to the channel. A guest's review of you (`reviewerRole: \"guest\"`) cannot be written here — `409 not_host_review` (Vrbo: `422`); answer it with `POST /v1/reviews/{id}/reply`. Guide: https://repull.dev/docs/reviews#review-a-guest
    # @param id [Integer] The review &#x60;id&#x60; from &#x60;GET /v1/reviews&#x60;.
    # @param airbnb_host_review_submit [AirbnbHostReviewSubmit] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitGuestReview200Response]
    def submit_guest_review(id, airbnb_host_review_submit, opts = {})
      data, _status_code, _headers = submit_guest_review_with_http_info(id, airbnb_host_review_submit, opts)
      data
    end

    # Review a guest
    # Submit your review of a guest — a review with &#x60;reviewerRole: \&quot;host\&quot;&#x60; from &#x60;GET /v1/reviews?reviewerRole&#x3D;host&#x60;. Airbnb, Vrbo and Expedia let hosts review guests; a review from another channel returns &#x60;422 unsupported_channel&#x60;.  **Airbnb — publishes it, final:** Airbnb has no draft and does not allow edits; a second submission is &#x60;409 review_already_submitted&#x60;. Airbnb accepts it up to 14 days after checkout (&#x60;expiresAt&#x60;); after that, &#x60;409 review_window_closed&#x60;. Required: &#x60;publicReview&#x60;, &#x60;isRevieweeRecommended&#x60; (whether you would host the guest again), and a 1–5 rating for **each** of &#x60;cleanliness&#x60;, &#x60;communication&#x60; and &#x60;respect_house_rules&#x60; — send &#x60;rating&#x60; to use one score for all three, &#x60;categoryRatings&#x60; to score them individually, or both (&#x60;rating&#x60; fills any category you did not rate). Optional: &#x60;privateFeedback&#x60;, a note to the guest that is not published.  &#x60;&#x60;&#x60;json {   \&quot;publicReview\&quot;: \&quot;Joanne was a great guest.\&quot;,   \&quot;rating\&quot;: 5,   \&quot;privateFeedback\&quot;: \&quot;Thanks for leaving the place so tidy!\&quot;,   \&quot;isRevieweeRecommended\&quot;: true } &#x60;&#x60;&#x60;  **Vrbo — Vrbo&#39;s \&quot;Rate guest\&quot;:** stars and \&quot;would you rent to this guest again\&quot;, with no text, and never shown to the guest. &#x60;rating&#x60; (the overall experience, 1–5) is required; &#x60;categoryRatings&#x60; (cleanliness, communication, respect_house_rules) and &#x60;isRevieweeRecommended&#x60; are optional. &#x60;publicReview&#x60; and &#x60;privateFeedback&#x60; must be left out or empty (typed SDKs send them empty) — text is refused by name. A stay already rated is &#x60;409 review_already_submitted&#x60;; one Vrbo no longer takes a rating for, &#x60;409 review_window_closed&#x60;.  &#x60;&#x60;&#x60;json { \&quot;rating\&quot;: 5, \&quot;categoryRatings\&quot;: [{ \&quot;category\&quot;: \&quot;cleanliness\&quot;, \&quot;rating\&quot;: 4 }], \&quot;isRevieweeRecommended\&quot;: true } &#x60;&#x60;&#x60;  **Expedia — Partner Central&#39;s \&quot;Rate guest\&quot;:** the same form as Vrbo&#39;s, and the same body: &#x60;rating&#x60; (overall, 1–5) is required; &#x60;categoryRatings&#x60; (cleanliness, communication, respect_house_rules) and &#x60;isRevieweeRecommended&#x60; (would you host them again) are optional; &#x60;publicReview&#x60; and &#x60;privateFeedback&#x60; must be left out or empty — text is refused by name. It is sent through the connected Partner Central login as a job: &#x60;200&#x60; with &#x60;data&#x60; (&#x60;platform: \&quot;expedia\&quot;&#x60;, &#x60;submitted&#x60;, &#x60;rating&#x60; as sent) and the &#x60;jobId&#x60;, or &#x60;202&#x60; with the &#x60;jobId&#x60; to poll at &#x60;GET /v1/channels/expedia/jobs/{jobId}&#x60; while Partner Central is still working. Expedia refusing the rating is &#x60;422 expedia_rejected&#x60;. To ask the guest of a stay to review it instead, use &#x60;POST /v1/channels/expedia/reviews/{id}/request-review&#x60;.  A request missing a required piece is refused with &#x60;422 invalid_params&#x60; naming it, before anything is sent to the channel. A guest&#39;s review of you (&#x60;reviewerRole: \&quot;guest\&quot;&#x60;) cannot be written here — &#x60;409 not_host_review&#x60; (Vrbo: &#x60;422&#x60;); answer it with &#x60;POST /v1/reviews/{id}/reply&#x60;. Guide: https://repull.dev/docs/reviews#review-a-guest
    # @param id [Integer] The review &#x60;id&#x60; from &#x60;GET /v1/reviews&#x60;.
    # @param airbnb_host_review_submit [AirbnbHostReviewSubmit] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitGuestReview200Response, Integer, Hash)>] SubmitGuestReview200Response data, response status code and response headers
    def submit_guest_review_with_http_info(id, airbnb_host_review_submit, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReviewsApi.submit_guest_review ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReviewsApi.submit_guest_review"
      end
      # verify the required parameter 'airbnb_host_review_submit' is set
      if @api_client.config.client_side_validation && airbnb_host_review_submit.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_host_review_submit' when calling ReviewsApi.submit_guest_review"
      end
      # resource path
      local_var_path = '/v1/reviews/{id}/guest-review'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      # HTTP header 'Content-Type'
      content_type = @api_client.select_header_content_type(['application/json'])
      if !content_type.nil?
          header_params['Content-Type'] = content_type
      end

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_host_review_submit)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitGuestReview200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReviewsApi.submit_guest_review",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReviewsApi#submit_guest_review\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
