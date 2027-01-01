=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class AirbnbApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Accept Airbnb alteration
    # Accept a pending Airbnb reservation alteration. **Write-side** — calls Airbnb upstream (`respondToAlteration`) to approve the proposed date / guest-count / price change. Requires a connected Airbnb host for the workspace (else `404 no_connection`) and that the alteration id belongs to a reservation in your workspace (else `404 not_found`). No request body is required. The reservation, its tasks and `reservation.*` webhooks move once, and the alteration reads back answered right away.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb alteration id (the &#x60;alterationId&#x60; from a &#x60;GET /v1/channels/airbnb/alterations&#x60; row).
    # @param [Hash] opts the optional parameters
    # @option opts [Object] :body 
    # @return [AcceptAirbnbAlteration200Response]
    def accept_airbnb_alteration(id, opts = {})
      data, _status_code, _headers = accept_airbnb_alteration_with_http_info(id, opts)
      data
    end

    # Accept Airbnb alteration
    # Accept a pending Airbnb reservation alteration. **Write-side** — calls Airbnb upstream (&#x60;respondToAlteration&#x60;) to approve the proposed date / guest-count / price change. Requires a connected Airbnb host for the workspace (else &#x60;404 no_connection&#x60;) and that the alteration id belongs to a reservation in your workspace (else &#x60;404 not_found&#x60;). No request body is required. The reservation, its tasks and &#x60;reservation.*&#x60; webhooks move once, and the alteration reads back answered right away.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb alteration id (the &#x60;alterationId&#x60; from a &#x60;GET /v1/channels/airbnb/alterations&#x60; row).
    # @param [Hash] opts the optional parameters
    # @option opts [Object] :body 
    # @return [Array<(AcceptAirbnbAlteration200Response, Integer, Hash)>] AcceptAirbnbAlteration200Response data, response status code and response headers
    def accept_airbnb_alteration_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.accept_airbnb_alteration ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.accept_airbnb_alteration"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/alterations/{id}/accept'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'body'])

      # return_type
      return_type = opts[:debug_return_type] || 'AcceptAirbnbAlteration200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.accept_airbnb_alteration",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#accept_airbnb_alteration\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Add photos to an Airbnb property
    # The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (`/v1/channels/airbnb/listings/{id}/photos`), and a room needs its own photos even when the property has a full set.  Add photos by public `https://` url (Airbnb fetches them). Each goes to the end of its `collection` (`additional` unless you name `overview`). Up to 20 per request. Returns every photo of the property afterwards. Needs Full access.
    # @param id [String] The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;.
    # @param add_airbnb_property_photos_request [AddAirbnbPropertyPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @return [AddAirbnbPropertyPhotos201Response]
    def add_airbnb_property_photos(id, add_airbnb_property_photos_request, opts = {})
      data, _status_code, _headers = add_airbnb_property_photos_with_http_info(id, add_airbnb_property_photos_request, opts)
      data
    end

    # Add photos to an Airbnb property
    # The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (&#x60;/v1/channels/airbnb/listings/{id}/photos&#x60;), and a room needs its own photos even when the property has a full set.  Add photos by public &#x60;https://&#x60; url (Airbnb fetches them). Each goes to the end of its &#x60;collection&#x60; (&#x60;additional&#x60; unless you name &#x60;overview&#x60;). Up to 20 per request. Returns every photo of the property afterwards. Needs Full access.
    # @param id [String] The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;.
    # @param add_airbnb_property_photos_request [AddAirbnbPropertyPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AddAirbnbPropertyPhotos201Response, Integer, Hash)>] AddAirbnbPropertyPhotos201Response data, response status code and response headers
    def add_airbnb_property_photos_with_http_info(id, add_airbnb_property_photos_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.add_airbnb_property_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.add_airbnb_property_photos"
      end
      pattern = Regexp.new(/^(airbnb:)?\d+$/)
      if @api_client.config.client_side_validation && id !~ pattern
        fail ArgumentError, "invalid value for 'id' when calling AirbnbApi.add_airbnb_property_photos, must conform to the pattern #{pattern}."
      end

      # verify the required parameter 'add_airbnb_property_photos_request' is set
      if @api_client.config.client_side_validation && add_airbnb_property_photos_request.nil?
        fail ArgumentError, "Missing the required parameter 'add_airbnb_property_photos_request' when calling AirbnbApi.add_airbnb_property_photos"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/properties/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(add_airbnb_property_photos_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AddAirbnbPropertyPhotos201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.add_airbnb_property_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#add_airbnb_property_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Listing action (delete/push/publish/unlist/relist/set_sync_category)
    # Apply a state action to a listing by id. The path `id` is the canonical Repull listing id.  **`delete` here never touches Airbnb. Read this before you call it.**  | | `action: \"delete\"` (this endpoint) | `action: \"unlist\"` (this endpoint) | |---|---|---| | What it changes | The Repull record | The live Airbnb listing | | Calls Airbnb | **No. Never.** | Yes | | The guest-facing listing | Stays live and keeps taking bookings | **Goes down** and stops taking bookings | | Billing and plan limits | No longer billed, no longer counts toward the cap | Unchanged | | API access to the listing | `403 listing_inactive` until reactivated | Unchanged — you can still read and write it | | Reverse it with | `PATCH /v1/listings/{id}` `{ \"active\": true }` | `action: \"relist\"` | | Data kept | Yes; activating imports anything missing, including the calendar | Yes |  Neither one deletes anything on Airbnb. **There is no endpoint on this API that deletes an Airbnb listing** — the word `delete` on this route means \"deactivate the Repull record\" and nothing else.  `delete` is idempotent. To take a listing off the market on every channel at once — Airbnb and Booking.com together — use `POST /v1/listings/{id}/offline`.  `unlist` calls Airbnb and **takes the live listing down**: it is deactivated with a valid deactivation reason and then READ BACK, so \"Airbnb accepted the call but the listing is still live\" is reported as a failure rather than a success. Requires `airbnbConnectionId` — a listing can be connected to more than one Airbnb listing, and taking down the wrong one is not undoable through this API. `relist` puts it back up (re-enables sync and makes the listing available again); it does not push content.  `relist` goes through the channel-publish billing gate and `unlist` does not, so on a workspace whose subscription has lapsed a listing can be taken down and not put back until billing is sorted out. That refusal comes back as `402` with the action that fixes it — never as an Airbnb error, because retrying and reconnecting Airbnb do nothing for it.  `push` / `publish` push the listing's content to Airbnb via the same host-side sync orchestrator as `POST /v1/listings/{id}/publish/airbnb` — pass `airbnbConnectionId` to update an already-mapped Airbnb listing, or `hostId` to create + publish a new one under that host. `force` re-pushes every field, ignoring dirty-field tracking. The result is per-section: see `AirbnbPublishResult`.  `set_sync_category` switches what Airbnb lets Repull manage on the listing: `{ \"action\": \"set_sync_category\", \"syncCategory\": \"sync_all\" }` (content, rates and availability) or `\"sync_rates_and_availability\"` (rates and availability only; the host edits content on Airbnb). Airbnb may refuse `sync_rates_and_availability`: on a tested listing it answered `synchronization_category must be one of [sync_all, none]`, returned as `422 airbnb_rejected`, and the listing kept its category; `sync_all` is the switch that works. `none` is not offered: it would stop API management of the listing. Repull sends the switch to Airbnb, reads the listing back, and returns and stores the category Airbnb reports, so `GET /v1/channels/airbnb/listings/{id}` shows it right away. If Airbnb accepts the call but the read-back still shows the old category, the answer is `422 airbnb_rejected`. `none` (disconnect) is not offered: a listing in `none` refuses every API write. `airbnbConnectionId` is optional (defaults to the primary connection). Needs a Full access Airbnb connection: Read only and Messaging & reviews connections get `403 insufficient_access` and nothing is sent. Some listings accept only `sync_all`; Airbnb refusing the value is `422 airbnb_rejected` with its reason, and the listing keeps its category.  Any other action (e.g. `pull`) returns a structured 422 naming the supported actions.  Returns `403 listing_inactive` for `push`/`publish`/`unlist`/`relist`/`set_sync_category` when the listing is inactive. `delete` (deactivation) is always accepted.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [AirbnbListingActionRequest] :airbnb_listing_action_request 
    # @return [AirbnbListingAction200Response]
    def airbnb_listing_action(id, opts = {})
      data, _status_code, _headers = airbnb_listing_action_with_http_info(id, opts)
      data
    end

    # Listing action (delete/push/publish/unlist/relist/set_sync_category)
    # Apply a state action to a listing by id. The path &#x60;id&#x60; is the canonical Repull listing id.  **&#x60;delete&#x60; here never touches Airbnb. Read this before you call it.**  | | &#x60;action: \&quot;delete\&quot;&#x60; (this endpoint) | &#x60;action: \&quot;unlist\&quot;&#x60; (this endpoint) | |---|---|---| | What it changes | The Repull record | The live Airbnb listing | | Calls Airbnb | **No. Never.** | Yes | | The guest-facing listing | Stays live and keeps taking bookings | **Goes down** and stops taking bookings | | Billing and plan limits | No longer billed, no longer counts toward the cap | Unchanged | | API access to the listing | &#x60;403 listing_inactive&#x60; until reactivated | Unchanged — you can still read and write it | | Reverse it with | &#x60;PATCH /v1/listings/{id}&#x60; &#x60;{ \&quot;active\&quot;: true }&#x60; | &#x60;action: \&quot;relist\&quot;&#x60; | | Data kept | Yes; activating imports anything missing, including the calendar | Yes |  Neither one deletes anything on Airbnb. **There is no endpoint on this API that deletes an Airbnb listing** — the word &#x60;delete&#x60; on this route means \&quot;deactivate the Repull record\&quot; and nothing else.  &#x60;delete&#x60; is idempotent. To take a listing off the market on every channel at once — Airbnb and Booking.com together — use &#x60;POST /v1/listings/{id}/offline&#x60;.  &#x60;unlist&#x60; calls Airbnb and **takes the live listing down**: it is deactivated with a valid deactivation reason and then READ BACK, so \&quot;Airbnb accepted the call but the listing is still live\&quot; is reported as a failure rather than a success. Requires &#x60;airbnbConnectionId&#x60; — a listing can be connected to more than one Airbnb listing, and taking down the wrong one is not undoable through this API. &#x60;relist&#x60; puts it back up (re-enables sync and makes the listing available again); it does not push content.  &#x60;relist&#x60; goes through the channel-publish billing gate and &#x60;unlist&#x60; does not, so on a workspace whose subscription has lapsed a listing can be taken down and not put back until billing is sorted out. That refusal comes back as &#x60;402&#x60; with the action that fixes it — never as an Airbnb error, because retrying and reconnecting Airbnb do nothing for it.  &#x60;push&#x60; / &#x60;publish&#x60; push the listing&#39;s content to Airbnb via the same host-side sync orchestrator as &#x60;POST /v1/listings/{id}/publish/airbnb&#x60; — pass &#x60;airbnbConnectionId&#x60; to update an already-mapped Airbnb listing, or &#x60;hostId&#x60; to create + publish a new one under that host. &#x60;force&#x60; re-pushes every field, ignoring dirty-field tracking. The result is per-section: see &#x60;AirbnbPublishResult&#x60;.  &#x60;set_sync_category&#x60; switches what Airbnb lets Repull manage on the listing: &#x60;{ \&quot;action\&quot;: \&quot;set_sync_category\&quot;, \&quot;syncCategory\&quot;: \&quot;sync_all\&quot; }&#x60; (content, rates and availability) or &#x60;\&quot;sync_rates_and_availability\&quot;&#x60; (rates and availability only; the host edits content on Airbnb). Airbnb may refuse &#x60;sync_rates_and_availability&#x60;: on a tested listing it answered &#x60;synchronization_category must be one of [sync_all, none]&#x60;, returned as &#x60;422 airbnb_rejected&#x60;, and the listing kept its category; &#x60;sync_all&#x60; is the switch that works. &#x60;none&#x60; is not offered: it would stop API management of the listing. Repull sends the switch to Airbnb, reads the listing back, and returns and stores the category Airbnb reports, so &#x60;GET /v1/channels/airbnb/listings/{id}&#x60; shows it right away. If Airbnb accepts the call but the read-back still shows the old category, the answer is &#x60;422 airbnb_rejected&#x60;. &#x60;none&#x60; (disconnect) is not offered: a listing in &#x60;none&#x60; refuses every API write. &#x60;airbnbConnectionId&#x60; is optional (defaults to the primary connection). Needs a Full access Airbnb connection: Read only and Messaging &amp; reviews connections get &#x60;403 insufficient_access&#x60; and nothing is sent. Some listings accept only &#x60;sync_all&#x60;; Airbnb refusing the value is &#x60;422 airbnb_rejected&#x60; with its reason, and the listing keeps its category.  Any other action (e.g. &#x60;pull&#x60;) returns a structured 422 naming the supported actions.  Returns &#x60;403 listing_inactive&#x60; for &#x60;push&#x60;/&#x60;publish&#x60;/&#x60;unlist&#x60;/&#x60;relist&#x60;/&#x60;set_sync_category&#x60; when the listing is inactive. &#x60;delete&#x60; (deactivation) is always accepted.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [AirbnbListingActionRequest] :airbnb_listing_action_request 
    # @return [Array<(AirbnbListingAction200Response, Integer, Hash)>] AirbnbListingAction200Response data, response status code and response headers
    def airbnb_listing_action_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.airbnb_listing_action ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.airbnb_listing_action"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling AirbnbApi.airbnb_listing_action, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'airbnb_listing_action_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbListingAction200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.airbnb_listing_action",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#airbnb_listing_action\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Accept, decline or cancel an Airbnb reservation
    # Act on an Airbnb reservation by its Airbnb confirmation code. **Write-side** — calls Airbnb upstream, as the Airbnb account that owns the booking.  - `accept` — accept a pending booking request. - `decline` — decline a pending booking request. Requires `reason` (one of Airbnb's decline reasons) and `message` (sent to the guest, at most 500 characters). - `cancel` — **deprecated: use `POST /v1/reservations/{id}/cancel` with `reasonCode`** (and `dryRun` to preview). This action now runs that same path and answers in its shape. Requires `reason` (one of Airbnb's host-cancellation reasons). **Host cancellations carry Airbnb penalties.**  The body is validated before anything reaches Airbnb; unknown fields are refused. There is no `pre-approve` action: a pre-approval answers an inquiry, which has no confirmation code — use `POST /v1/conversations/{id}/pre-approval`. For accept/decline, `POST /v1/reservations/{id}/accept` and `/decline` do the same by Repull id and keep the reservation in Repull in sync.  Airbnb refusals are mapped rather than returned as a 500: a request that already moved on is `409 request_no_longer_pending` (do not retry), an expired one `409 request_expired`, any other refusal `422 airbnb_rejected` with Airbnb's reason.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Send `Idempotency-Key` to make a retry safe.
    # @param code [String] Airbnb confirmation code, e.g. &#x60;HMEXAMPLE2&#x60;.
    # @param airbnb_reservation_action_request [AirbnbReservationActionRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [AirbnbReservationAction200Response]
    def airbnb_reservation_action(code, airbnb_reservation_action_request, opts = {})
      data, _status_code, _headers = airbnb_reservation_action_with_http_info(code, airbnb_reservation_action_request, opts)
      data
    end

    # Accept, decline or cancel an Airbnb reservation
    # Act on an Airbnb reservation by its Airbnb confirmation code. **Write-side** — calls Airbnb upstream, as the Airbnb account that owns the booking.  - &#x60;accept&#x60; — accept a pending booking request. - &#x60;decline&#x60; — decline a pending booking request. Requires &#x60;reason&#x60; (one of Airbnb&#39;s decline reasons) and &#x60;message&#x60; (sent to the guest, at most 500 characters). - &#x60;cancel&#x60; — **deprecated: use &#x60;POST /v1/reservations/{id}/cancel&#x60; with &#x60;reasonCode&#x60;** (and &#x60;dryRun&#x60; to preview). This action now runs that same path and answers in its shape. Requires &#x60;reason&#x60; (one of Airbnb&#39;s host-cancellation reasons). **Host cancellations carry Airbnb penalties.**  The body is validated before anything reaches Airbnb; unknown fields are refused. There is no &#x60;pre-approve&#x60; action: a pre-approval answers an inquiry, which has no confirmation code — use &#x60;POST /v1/conversations/{id}/pre-approval&#x60;. For accept/decline, &#x60;POST /v1/reservations/{id}/accept&#x60; and &#x60;/decline&#x60; do the same by Repull id and keep the reservation in Repull in sync.  Airbnb refusals are mapped rather than returned as a 500: a request that already moved on is &#x60;409 request_no_longer_pending&#x60; (do not retry), an expired one &#x60;409 request_expired&#x60;, any other refusal &#x60;422 airbnb_rejected&#x60; with Airbnb&#39;s reason.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Send &#x60;Idempotency-Key&#x60; to make a retry safe.
    # @param code [String] Airbnb confirmation code, e.g. &#x60;HMEXAMPLE2&#x60;.
    # @param airbnb_reservation_action_request [AirbnbReservationActionRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(AirbnbReservationAction200Response, Integer, Hash)>] AirbnbReservationAction200Response data, response status code and response headers
    def airbnb_reservation_action_with_http_info(code, airbnb_reservation_action_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.airbnb_reservation_action ...'
      end
      # verify the required parameter 'code' is set
      if @api_client.config.client_side_validation && code.nil?
        fail ArgumentError, "Missing the required parameter 'code' when calling AirbnbApi.airbnb_reservation_action"
      end
      # verify the required parameter 'airbnb_reservation_action_request' is set
      if @api_client.config.client_side_validation && airbnb_reservation_action_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_reservation_action_request' when calling AirbnbApi.airbnb_reservation_action"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling AirbnbApi.airbnb_reservation_action, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/reservations/{code}'.sub('{code}', CGI.escape(code.to_s))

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_reservation_action_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbReservationAction200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.airbnb_reservation_action",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#airbnb_reservation_action\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Airbnb multi-unit property setup actions
    # Build and manage an Airbnb **multi-unit property**: one building (a B&B, a serviced-apartment block) whose bookable rooms are listings. The property owns the settings every room shares — address, check-in/out, house rules (pets, events, commercial photography, lock-up), Instant Book, the cancellation policy, directions and the house manual — and its own photos and spaces. Each room keeps its name, texts, photos, amenities, price, calendar and units. A property is listed in `GET /v1/hotels` as `airbnb:<propertyId>`; `GET /v1/channels/airbnb/properties/{id}` shows it in full.  Select the step with `action`. Every action needs a **Full access** Airbnb connection (`403 forbidden` otherwise; nothing is changed).  ## Building a property  - `create-property` — create a property (`type`: `BNB` or `SERVICED_APARTMENT`; optional `name`). When the workspace has several Airbnb accounts, send `host_id`. Send `listing_id` to copy that Airbnb listing's address, check-in/out, pets/events rules and cancellation policy to the new property (`seeded` names what was copied). The property starts `in_progress`, not visible to guests. Send an `Idempotency-Key`: a retry with the same key returns the same property instead of creating a second one. Returns 201. - `add-room` — create a Repull listing on Airbnb as a NEW room inside the property (`property_id`, `listing_id`). The room takes the property's shared settings, so the listing needs no address of its own. Returns 201 with `pricingReadyAfter`: Airbnb can refuse prices for a new room for up to 24 hours; prices it refused are sent again after that, automatically. - `link-listing` — move an EXISTING Airbnb listing into the property (`property_id`, `listing_id`). **Linking replaces the listing's shared settings with the property's**, and its name and summary become the room's; send `replace_settings: true` to accept that (`422 confirmation_required` otherwise). `replacedFromProperty` names what the property now sets. Repull pulls the room again; each change arrives as a `listing.updated` webhook. - `unlink-listing` — take a linked listing out of the property (`property_id`, `listing_id`). Airbnb restores only its title, not the settings linking replaced. A room created inside the property cannot be unlinked (`409 airbnb_room_cannot_unlink`). - `activate` — activate the property (`property_id`). **One-way.** The property turns `published` by itself once one of its rooms is published. - `delete-property` — delete the property AND every room in it (`property_id`, plus `confirm` equal to the property id). Refused with `409 property_has_upcoming_reservations` while any room has an upcoming stay. Cannot be undone.  ## Limits  A property holds at most **30 rooms**, or **5** for a B&B in France. `add-room` and `link-listing` check Airbnb's live count first and answer `409 airbnb_property_full`. Property ids are 19 digits: always send and store them as **strings**.  ## Instant Book  Instant Book is the property's setting. A property with rooms connected through an API can stay on Instant Book even when asked to turn it off, unless the connection is allowed Request to Book by Airbnb; Repull reads it back and says so in `warnings` (`instant_book_required_for_api_rooms`).
    # @param airbnb_setup_request [AirbnbSetupRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Hash<String, Object>]
    def airbnb_setup(airbnb_setup_request, opts = {})
      data, _status_code, _headers = airbnb_setup_with_http_info(airbnb_setup_request, opts)
      data
    end

    # Airbnb multi-unit property setup actions
    # Build and manage an Airbnb **multi-unit property**: one building (a B&amp;B, a serviced-apartment block) whose bookable rooms are listings. The property owns the settings every room shares — address, check-in/out, house rules (pets, events, commercial photography, lock-up), Instant Book, the cancellation policy, directions and the house manual — and its own photos and spaces. Each room keeps its name, texts, photos, amenities, price, calendar and units. A property is listed in &#x60;GET /v1/hotels&#x60; as &#x60;airbnb:&lt;propertyId&gt;&#x60;; &#x60;GET /v1/channels/airbnb/properties/{id}&#x60; shows it in full.  Select the step with &#x60;action&#x60;. Every action needs a **Full access** Airbnb connection (&#x60;403 forbidden&#x60; otherwise; nothing is changed).  ## Building a property  - &#x60;create-property&#x60; — create a property (&#x60;type&#x60;: &#x60;BNB&#x60; or &#x60;SERVICED_APARTMENT&#x60;; optional &#x60;name&#x60;). When the workspace has several Airbnb accounts, send &#x60;host_id&#x60;. Send &#x60;listing_id&#x60; to copy that Airbnb listing&#39;s address, check-in/out, pets/events rules and cancellation policy to the new property (&#x60;seeded&#x60; names what was copied). The property starts &#x60;in_progress&#x60;, not visible to guests. Send an &#x60;Idempotency-Key&#x60;: a retry with the same key returns the same property instead of creating a second one. Returns 201. - &#x60;add-room&#x60; — create a Repull listing on Airbnb as a NEW room inside the property (&#x60;property_id&#x60;, &#x60;listing_id&#x60;). The room takes the property&#39;s shared settings, so the listing needs no address of its own. Returns 201 with &#x60;pricingReadyAfter&#x60;: Airbnb can refuse prices for a new room for up to 24 hours; prices it refused are sent again after that, automatically. - &#x60;link-listing&#x60; — move an EXISTING Airbnb listing into the property (&#x60;property_id&#x60;, &#x60;listing_id&#x60;). **Linking replaces the listing&#39;s shared settings with the property&#39;s**, and its name and summary become the room&#39;s; send &#x60;replace_settings: true&#x60; to accept that (&#x60;422 confirmation_required&#x60; otherwise). &#x60;replacedFromProperty&#x60; names what the property now sets. Repull pulls the room again; each change arrives as a &#x60;listing.updated&#x60; webhook. - &#x60;unlink-listing&#x60; — take a linked listing out of the property (&#x60;property_id&#x60;, &#x60;listing_id&#x60;). Airbnb restores only its title, not the settings linking replaced. A room created inside the property cannot be unlinked (&#x60;409 airbnb_room_cannot_unlink&#x60;). - &#x60;activate&#x60; — activate the property (&#x60;property_id&#x60;). **One-way.** The property turns &#x60;published&#x60; by itself once one of its rooms is published. - &#x60;delete-property&#x60; — delete the property AND every room in it (&#x60;property_id&#x60;, plus &#x60;confirm&#x60; equal to the property id). Refused with &#x60;409 property_has_upcoming_reservations&#x60; while any room has an upcoming stay. Cannot be undone.  ## Limits  A property holds at most **30 rooms**, or **5** for a B&amp;B in France. &#x60;add-room&#x60; and &#x60;link-listing&#x60; check Airbnb&#39;s live count first and answer &#x60;409 airbnb_property_full&#x60;. Property ids are 19 digits: always send and store them as **strings**.  ## Instant Book  Instant Book is the property&#39;s setting. A property with rooms connected through an API can stay on Instant Book even when asked to turn it off, unless the connection is allowed Request to Book by Airbnb; Repull reads it back and says so in &#x60;warnings&#x60; (&#x60;instant_book_required_for_api_rooms&#x60;).
    # @param airbnb_setup_request [AirbnbSetupRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(Hash<String, Object>, Integer, Hash)>] Hash<String, Object> data, response status code and response headers
    def airbnb_setup_with_http_info(airbnb_setup_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.airbnb_setup ...'
      end
      # verify the required parameter 'airbnb_setup_request' is set
      if @api_client.config.client_side_validation && airbnb_setup_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_setup_request' when calling AirbnbApi.airbnb_setup"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling AirbnbApi.airbnb_setup, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/setup'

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_setup_request)

      # return_type
      return_type = opts[:debug_return_type] || 'Hash<String, Object>'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.airbnb_setup",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#airbnb_setup\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Opt in or out of many Optimize for Airbnb opportunities
    # Opt up to 100 opportunities in (`activated: true`) or out (`activated: false`) in one call. Each item works like `POST /v1/channels/airbnb/listings/{id}/optimize/{opportunityId}` and gets its own result — `ok`, the `status` the single call would answer and, on failure, `error.code` (the same `optimize_*` codes) — so one refusal doesn't stop the rest. An item with `status: 202` was accepted by Airbnb while its nights are still being closed on the other channels.  Items not reached within the call, or skipped after Airbnb refused the feature for the whole app, come back in `deferred`: send them again. Any inactive listing refuses the whole request with `403 listing_inactive`, naming every one.  Guide: https://repull.dev/docs/channels/airbnb-optimize
    # @param airbnb_optimize_bulk_request [AirbnbOptimizeBulkRequest] 
    # @param [Hash] opts the optional parameters
    # @return [AirbnbOptimizeBulkResponse]
    def bulk_decide_airbnb_optimize_opportunities(airbnb_optimize_bulk_request, opts = {})
      data, _status_code, _headers = bulk_decide_airbnb_optimize_opportunities_with_http_info(airbnb_optimize_bulk_request, opts)
      data
    end

    # Opt in or out of many Optimize for Airbnb opportunities
    # Opt up to 100 opportunities in (&#x60;activated: true&#x60;) or out (&#x60;activated: false&#x60;) in one call. Each item works like &#x60;POST /v1/channels/airbnb/listings/{id}/optimize/{opportunityId}&#x60; and gets its own result — &#x60;ok&#x60;, the &#x60;status&#x60; the single call would answer and, on failure, &#x60;error.code&#x60; (the same &#x60;optimize_*&#x60; codes) — so one refusal doesn&#39;t stop the rest. An item with &#x60;status: 202&#x60; was accepted by Airbnb while its nights are still being closed on the other channels.  Items not reached within the call, or skipped after Airbnb refused the feature for the whole app, come back in &#x60;deferred&#x60;: send them again. Any inactive listing refuses the whole request with &#x60;403 listing_inactive&#x60;, naming every one.  Guide: https://repull.dev/docs/channels/airbnb-optimize
    # @param airbnb_optimize_bulk_request [AirbnbOptimizeBulkRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbOptimizeBulkResponse, Integer, Hash)>] AirbnbOptimizeBulkResponse data, response status code and response headers
    def bulk_decide_airbnb_optimize_opportunities_with_http_info(airbnb_optimize_bulk_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.bulk_decide_airbnb_optimize_opportunities ...'
      end
      # verify the required parameter 'airbnb_optimize_bulk_request' is set
      if @api_client.config.client_side_validation && airbnb_optimize_bulk_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_optimize_bulk_request' when calling AirbnbApi.bulk_decide_airbnb_optimize_opportunities"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/optimize/bulk'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_optimize_bulk_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbOptimizeBulkResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.bulk_decide_airbnb_optimize_opportunities",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#bulk_decide_airbnb_optimize_opportunities\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Cancel Airbnb alteration
    # Withdraw an alteration you proposed, before the other side has answered it. **Write-side** — calls Airbnb upstream (`respondToAlteration` with status `canceled`). Use this when you sent the wrong dates, guest count, price or listing: the alteration stops being pending instead of sitting there until the guest acts on it.  This is the third of Airbnb's three answers to a pending alteration, alongside `accept` and `decline`, and behaves identically to them: requires a connected Airbnb host for the workspace (else `404 no_connection`) and that the alteration id belongs to a reservation in your workspace (else `404 not_found`). No request body is required. The reservation, its tasks and `reservation.*` webhooks move once, and the alteration reads back answered right away.  Only an alteration you proposed can be withdrawn: one the guest proposed is refused before Airbnb (`422 airbnb_rejected`, `reason: not_host_proposal`) — decline it instead. One already answered is `422 airbnb_rejected` with `reason: alteration_not_pending`. Otherwise Airbnb decides, and its own reason comes back in `message`.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb alteration id (the &#x60;alterationId&#x60; from a &#x60;GET /v1/channels/airbnb/alterations&#x60; row).
    # @param [Hash] opts the optional parameters
    # @option opts [Object] :body 
    # @return [CancelAirbnbAlteration200Response]
    def cancel_airbnb_alteration(id, opts = {})
      data, _status_code, _headers = cancel_airbnb_alteration_with_http_info(id, opts)
      data
    end

    # Cancel Airbnb alteration
    # Withdraw an alteration you proposed, before the other side has answered it. **Write-side** — calls Airbnb upstream (&#x60;respondToAlteration&#x60; with status &#x60;canceled&#x60;). Use this when you sent the wrong dates, guest count, price or listing: the alteration stops being pending instead of sitting there until the guest acts on it.  This is the third of Airbnb&#39;s three answers to a pending alteration, alongside &#x60;accept&#x60; and &#x60;decline&#x60;, and behaves identically to them: requires a connected Airbnb host for the workspace (else &#x60;404 no_connection&#x60;) and that the alteration id belongs to a reservation in your workspace (else &#x60;404 not_found&#x60;). No request body is required. The reservation, its tasks and &#x60;reservation.*&#x60; webhooks move once, and the alteration reads back answered right away.  Only an alteration you proposed can be withdrawn: one the guest proposed is refused before Airbnb (&#x60;422 airbnb_rejected&#x60;, &#x60;reason: not_host_proposal&#x60;) — decline it instead. One already answered is &#x60;422 airbnb_rejected&#x60; with &#x60;reason: alteration_not_pending&#x60;. Otherwise Airbnb decides, and its own reason comes back in &#x60;message&#x60;.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb alteration id (the &#x60;alterationId&#x60; from a &#x60;GET /v1/channels/airbnb/alterations&#x60; row).
    # @param [Hash] opts the optional parameters
    # @option opts [Object] :body 
    # @return [Array<(CancelAirbnbAlteration200Response, Integer, Hash)>] CancelAirbnbAlteration200Response data, response status code and response headers
    def cancel_airbnb_alteration_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.cancel_airbnb_alteration ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.cancel_airbnb_alteration"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/alterations/{id}/cancel'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'body'])

      # return_type
      return_type = opts[:debug_return_type] || 'CancelAirbnbAlteration200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.cancel_airbnb_alteration",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#cancel_airbnb_alteration\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create Airbnb alteration
    # Propose a change to an existing Airbnb reservation: new dates, a new guest count, a new total price, or a move to a different listing. **Write-side** — calls Airbnb upstream. Requires a connected Airbnb host for the workspace, else `404 no_connection`.  The body is validated before anything reaches Airbnb. `confirmation_code` is required and **at least one** of `check_in`, `check_out`, `number_of_guests`, `total_price` or `listing_id` must be sent with it — an alteration that changes nothing is `422 invalid_params`, not a request Airbnb is asked to act on. Unknown fields are refused rather than ignored, so a misspelling can never look like a successful write.  **Listing transfer.** `listing_id` moves the reservation to another listing in your workspace. Send the **Repull** listing id (the `id` from `GET /v1/properties`); Repull checks you own it, that it is active and connected to Airbnb, translates it to the Airbnb listing id and sends it upstream. Callers who hold the Airbnb-side id instead may send `airbnb_listing_id`. **Airbnb decides** whether to honour a listing change on an alteration — Repull sends it and reports Airbnb’s answer; a refusal comes back as `422 airbnb_rejected` carrying Airbnb’s own message.  Returns `403 listing_inactive` when the reservation’s listing, or the listing it is being moved to, is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param airbnb_alteration_create_request [AirbnbAlterationCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [AirbnbAlteration]
    def create_airbnb_alteration(airbnb_alteration_create_request, opts = {})
      data, _status_code, _headers = create_airbnb_alteration_with_http_info(airbnb_alteration_create_request, opts)
      data
    end

    # Create Airbnb alteration
    # Propose a change to an existing Airbnb reservation: new dates, a new guest count, a new total price, or a move to a different listing. **Write-side** — calls Airbnb upstream. Requires a connected Airbnb host for the workspace, else &#x60;404 no_connection&#x60;.  The body is validated before anything reaches Airbnb. &#x60;confirmation_code&#x60; is required and **at least one** of &#x60;check_in&#x60;, &#x60;check_out&#x60;, &#x60;number_of_guests&#x60;, &#x60;total_price&#x60; or &#x60;listing_id&#x60; must be sent with it — an alteration that changes nothing is &#x60;422 invalid_params&#x60;, not a request Airbnb is asked to act on. Unknown fields are refused rather than ignored, so a misspelling can never look like a successful write.  **Listing transfer.** &#x60;listing_id&#x60; moves the reservation to another listing in your workspace. Send the **Repull** listing id (the &#x60;id&#x60; from &#x60;GET /v1/properties&#x60;); Repull checks you own it, that it is active and connected to Airbnb, translates it to the Airbnb listing id and sends it upstream. Callers who hold the Airbnb-side id instead may send &#x60;airbnb_listing_id&#x60;. **Airbnb decides** whether to honour a listing change on an alteration — Repull sends it and reports Airbnb’s answer; a refusal comes back as &#x60;422 airbnb_rejected&#x60; carrying Airbnb’s own message.  Returns &#x60;403 listing_inactive&#x60; when the reservation’s listing, or the listing it is being moved to, is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param airbnb_alteration_create_request [AirbnbAlterationCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbAlteration, Integer, Hash)>] AirbnbAlteration data, response status code and response headers
    def create_airbnb_alteration_with_http_info(airbnb_alteration_create_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.create_airbnb_alteration ...'
      end
      # verify the required parameter 'airbnb_alteration_create_request' is set
      if @api_client.config.client_side_validation && airbnb_alteration_create_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_alteration_create_request' when calling AirbnbApi.create_airbnb_alteration"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/alterations'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_alteration_create_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbAlteration'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.create_airbnb_alteration",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#create_airbnb_alteration\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create an Airbnb room
    # Create a new room on an Airbnb listing, with its sleeping arrangement. **Write-side** — calls Airbnb upstream. Requires a connected Airbnb host, else `404 no_connection`.  The response is the room object as Airbnb returned it. The new room is also seeded into our own copy, so the very next `GET /rooms` shows it rather than waiting for the sync.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param create_airbnb_listing_room_request [CreateAirbnbListingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def create_airbnb_listing_room(id, create_airbnb_listing_room_request, opts = {})
      create_airbnb_listing_room_with_http_info(id, create_airbnb_listing_room_request, opts)
      nil
    end

    # Create an Airbnb room
    # Create a new room on an Airbnb listing, with its sleeping arrangement. **Write-side** — calls Airbnb upstream. Requires a connected Airbnb host, else &#x60;404 no_connection&#x60;.  The response is the room object as Airbnb returned it. The new room is also seeded into our own copy, so the very next &#x60;GET /rooms&#x60; shows it rather than waiting for the sync.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param create_airbnb_listing_room_request [CreateAirbnbListingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def create_airbnb_listing_room_with_http_info(id, create_airbnb_listing_room_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.create_airbnb_listing_room ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.create_airbnb_listing_room"
      end
      # verify the required parameter 'create_airbnb_listing_room_request' is set
      if @api_client.config.client_side_validation && create_airbnb_listing_room_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_airbnb_listing_room_request' when calling AirbnbApi.create_airbnb_listing_room"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_airbnb_listing_room_request)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.create_airbnb_listing_room",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#create_airbnb_listing_room\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create Airbnb special offer or pre-approval
    # Create a pre-approval or a special offer on an Airbnb thread, addressed by **Airbnb** ids. **Write-side** — calls Airbnb upstream. The Repull-id equivalents, which also update the inquiry in Repull, are `POST /v1/conversations/{id}/pre-approval` and `POST /v1/conversations/{id}/special-offers` — prefer those unless you only hold Airbnb ids.  - `type: \"preapproval\"` — let the guest book the dates and price they asked about. Requires `thread_id`; optional `block_instant_booking`. - `type: \"offer\"` — your own terms. Requires `thread_id`, `listing_id` (the **Airbnb** listing id, as a string), `start_date`, `nights`, `total_price` (whole stay, listing currency) and `guest_details` with `number_of_guests` (or `number_of_adults`; Airbnb counts adults + children).  The body is validated before anything reaches Airbnb (a `422 invalid_params` names the field), and unknown fields are refused. The legacy spellings `threadId` and `blockInstantBooking` still work. The request is sent as the Airbnb account that owns the thread or listing.  Airbnb refusals are mapped rather than returned as a 500: `409 inquiry_no_longer_open` / `inquiry_expired` when the inquiry moved on, `422 airbnb_rejected` with Airbnb’s reason otherwise, `403 connection_reauth_required` when the grant does not allow it.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of acting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx, a `429 airbnb_rate_limited` or a `403 connection_reauth_required` is not stored — nothing was done — so retrying with the same key reaches Airbnb again.
    # @param create_airbnb_offer_request [CreateAirbnbOfferRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [GetAirbnbOffer200Response]
    def create_airbnb_offer(create_airbnb_offer_request, opts = {})
      data, _status_code, _headers = create_airbnb_offer_with_http_info(create_airbnb_offer_request, opts)
      data
    end

    # Create Airbnb special offer or pre-approval
    # Create a pre-approval or a special offer on an Airbnb thread, addressed by **Airbnb** ids. **Write-side** — calls Airbnb upstream. The Repull-id equivalents, which also update the inquiry in Repull, are &#x60;POST /v1/conversations/{id}/pre-approval&#x60; and &#x60;POST /v1/conversations/{id}/special-offers&#x60; — prefer those unless you only hold Airbnb ids.  - &#x60;type: \&quot;preapproval\&quot;&#x60; — let the guest book the dates and price they asked about. Requires &#x60;thread_id&#x60;; optional &#x60;block_instant_booking&#x60;. - &#x60;type: \&quot;offer\&quot;&#x60; — your own terms. Requires &#x60;thread_id&#x60;, &#x60;listing_id&#x60; (the **Airbnb** listing id, as a string), &#x60;start_date&#x60;, &#x60;nights&#x60;, &#x60;total_price&#x60; (whole stay, listing currency) and &#x60;guest_details&#x60; with &#x60;number_of_guests&#x60; (or &#x60;number_of_adults&#x60;; Airbnb counts adults + children).  The body is validated before anything reaches Airbnb (a &#x60;422 invalid_params&#x60; names the field), and unknown fields are refused. The legacy spellings &#x60;threadId&#x60; and &#x60;blockInstantBooking&#x60; still work. The request is sent as the Airbnb account that owns the thread or listing.  Airbnb refusals are mapped rather than returned as a 500: &#x60;409 inquiry_no_longer_open&#x60; / &#x60;inquiry_expired&#x60; when the inquiry moved on, &#x60;422 airbnb_rejected&#x60; with Airbnb’s reason otherwise, &#x60;403 connection_reauth_required&#x60; when the grant does not allow it.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Send &#x60;Idempotency-Key&#x60;: a repeat with the same key replays the first response instead of acting twice (a &#x60;409 idempotency_key_in_use&#x60; while the first is still running). A 5xx, a &#x60;429 airbnb_rate_limited&#x60; or a &#x60;403 connection_reauth_required&#x60; is not stored — nothing was done — so retrying with the same key reaches Airbnb again.
    # @param create_airbnb_offer_request [CreateAirbnbOfferRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(GetAirbnbOffer200Response, Integer, Hash)>] GetAirbnbOffer200Response data, response status code and response headers
    def create_airbnb_offer_with_http_info(create_airbnb_offer_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.create_airbnb_offer ...'
      end
      # verify the required parameter 'create_airbnb_offer_request' is set
      if @api_client.config.client_side_validation && create_airbnb_offer_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_airbnb_offer_request' when calling AirbnbApi.create_airbnb_offer"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling AirbnbApi.create_airbnb_offer, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/offers'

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_airbnb_offer_request)

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbOffer200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.create_airbnb_offer",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#create_airbnb_offer\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Opt in or out of an Optimize for Airbnb opportunity
    # Opt one Optimize for Airbnb opportunity in (`activated: true`) or out (`activated: false`).  **Opt-in:** Repull checks every stay night. Nights that are free are sent to Airbnb and held for Airbnb: while the booking period runs they are closed on every other connected channel, and when it ends the ones still free reopen. Booked, blocked or excluded nights are not held and come back in `declinedNights` with a reason. Pass `exclusions` (date ranges inside `stayPeriod`) to keep some nights open on your other channels.  **Opt-out:** possible at any time; the holds are released and the free nights reopen at once.  Answers `202` with a `warning` when Airbnb has the opt-in but the nights are not closed on every other channel yet — Repull keeps trying every hour (see `holds[].channels[].state`).  Errors: `404 optimize_opportunity_not_found`, `404 optimize_no_airbnb_link`, `409 optimize_opportunity_gone`, `409 optimize_booking_period_over`, `409 optimize_not_enabled` (Airbnb has not switched the feature on for this Airbnb account yet), `409 optimize_read_only_connection`, `422 optimize_invalid_exclusions`, `422 optimize_no_candidate_nights` (with `error.declinedNights`), `502 optimize_airbnb_failed`, `502 optimize_holds_failed` (the opt-in was withdrawn on Airbnb; retry).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-optimize
    # @param id [Integer] Listing ID
    # @param opportunity_id [String] The opportunity&#39;s &#x60;id&#x60; from &#x60;GET /v1/channels/airbnb/listings/{id}/optimize&#x60;.
    # @param airbnb_optimize_decision_request [AirbnbOptimizeDecisionRequest] 
    # @param [Hash] opts the optional parameters
    # @return [AirbnbOptimizeDecisionResponse]
    def decide_airbnb_optimize_opportunity(id, opportunity_id, airbnb_optimize_decision_request, opts = {})
      data, _status_code, _headers = decide_airbnb_optimize_opportunity_with_http_info(id, opportunity_id, airbnb_optimize_decision_request, opts)
      data
    end

    # Opt in or out of an Optimize for Airbnb opportunity
    # Opt one Optimize for Airbnb opportunity in (&#x60;activated: true&#x60;) or out (&#x60;activated: false&#x60;).  **Opt-in:** Repull checks every stay night. Nights that are free are sent to Airbnb and held for Airbnb: while the booking period runs they are closed on every other connected channel, and when it ends the ones still free reopen. Booked, blocked or excluded nights are not held and come back in &#x60;declinedNights&#x60; with a reason. Pass &#x60;exclusions&#x60; (date ranges inside &#x60;stayPeriod&#x60;) to keep some nights open on your other channels.  **Opt-out:** possible at any time; the holds are released and the free nights reopen at once.  Answers &#x60;202&#x60; with a &#x60;warning&#x60; when Airbnb has the opt-in but the nights are not closed on every other channel yet — Repull keeps trying every hour (see &#x60;holds[].channels[].state&#x60;).  Errors: &#x60;404 optimize_opportunity_not_found&#x60;, &#x60;404 optimize_no_airbnb_link&#x60;, &#x60;409 optimize_opportunity_gone&#x60;, &#x60;409 optimize_booking_period_over&#x60;, &#x60;409 optimize_not_enabled&#x60; (Airbnb has not switched the feature on for this Airbnb account yet), &#x60;409 optimize_read_only_connection&#x60;, &#x60;422 optimize_invalid_exclusions&#x60;, &#x60;422 optimize_no_candidate_nights&#x60; (with &#x60;error.declinedNights&#x60;), &#x60;502 optimize_airbnb_failed&#x60;, &#x60;502 optimize_holds_failed&#x60; (the opt-in was withdrawn on Airbnb; retry).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-optimize
    # @param id [Integer] Listing ID
    # @param opportunity_id [String] The opportunity&#39;s &#x60;id&#x60; from &#x60;GET /v1/channels/airbnb/listings/{id}/optimize&#x60;.
    # @param airbnb_optimize_decision_request [AirbnbOptimizeDecisionRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbOptimizeDecisionResponse, Integer, Hash)>] AirbnbOptimizeDecisionResponse data, response status code and response headers
    def decide_airbnb_optimize_opportunity_with_http_info(id, opportunity_id, airbnb_optimize_decision_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.decide_airbnb_optimize_opportunity ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.decide_airbnb_optimize_opportunity"
      end
      # verify the required parameter 'opportunity_id' is set
      if @api_client.config.client_side_validation && opportunity_id.nil?
        fail ArgumentError, "Missing the required parameter 'opportunity_id' when calling AirbnbApi.decide_airbnb_optimize_opportunity"
      end
      # verify the required parameter 'airbnb_optimize_decision_request' is set
      if @api_client.config.client_side_validation && airbnb_optimize_decision_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_optimize_decision_request' when calling AirbnbApi.decide_airbnb_optimize_opportunity"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/optimize/{opportunityId}'.sub('{id}', CGI.escape(id.to_s)).sub('{opportunityId}', CGI.escape(opportunity_id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_optimize_decision_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbOptimizeDecisionResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.decide_airbnb_optimize_opportunity",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#decide_airbnb_optimize_opportunity\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Decline Airbnb alteration
    # Decline a pending Airbnb reservation alteration. **Write-side** — calls Airbnb upstream (`respondToAlteration`) to reject the proposed change. Requires a connected Airbnb host for the workspace (else `404 no_connection`) and that the alteration id belongs to a reservation in your workspace (else `404 not_found`). No request body is required. The reservation, its tasks and `reservation.*` webhooks move once, and the alteration reads back answered right away.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb alteration id (the &#x60;alterationId&#x60; from a &#x60;GET /v1/channels/airbnb/alterations&#x60; row).
    # @param [Hash] opts the optional parameters
    # @option opts [Object] :body 
    # @return [DeclineAirbnbAlteration200Response]
    def decline_airbnb_alteration(id, opts = {})
      data, _status_code, _headers = decline_airbnb_alteration_with_http_info(id, opts)
      data
    end

    # Decline Airbnb alteration
    # Decline a pending Airbnb reservation alteration. **Write-side** — calls Airbnb upstream (&#x60;respondToAlteration&#x60;) to reject the proposed change. Requires a connected Airbnb host for the workspace (else &#x60;404 no_connection&#x60;) and that the alteration id belongs to a reservation in your workspace (else &#x60;404 not_found&#x60;). No request body is required. The reservation, its tasks and &#x60;reservation.*&#x60; webhooks move once, and the alteration reads back answered right away.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb alteration id (the &#x60;alterationId&#x60; from a &#x60;GET /v1/channels/airbnb/alterations&#x60; row).
    # @param [Hash] opts the optional parameters
    # @option opts [Object] :body 
    # @return [Array<(DeclineAirbnbAlteration200Response, Integer, Hash)>] DeclineAirbnbAlteration200Response data, response status code and response headers
    def decline_airbnb_alteration_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.decline_airbnb_alteration ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.decline_airbnb_alteration"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/alterations/{id}/decline'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'body'])

      # return_type
      return_type = opts[:debug_return_type] || 'DeclineAirbnbAlteration200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.decline_airbnb_alteration",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#decline_airbnb_alteration\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete Airbnb listing contract file
    # Remove one language's file. Deleting the last file deletes the whole contract (`contractDeleted: true`), reasons included. Sends `listing.contract.status_changed` with `status: \"deleted\"`. Needs Full access.  Guide: https://repull.dev/docs/channels/airbnb/contracts#delete-a-language.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param locale [String] The language of the file: &#x60;en&#x60;, &#x60;fr&#x60;, &#x60;de&#x60;, &#x60;pt-BR&#x60;… One file per language; guests see the one in their language.
    # @param [Hash] opts the optional parameters
    # @return [DeleteAirbnbListingContract200Response]
    def delete_airbnb_listing_contract(id, locale, opts = {})
      data, _status_code, _headers = delete_airbnb_listing_contract_with_http_info(id, locale, opts)
      data
    end

    # Delete Airbnb listing contract file
    # Remove one language&#39;s file. Deleting the last file deletes the whole contract (&#x60;contractDeleted: true&#x60;), reasons included. Sends &#x60;listing.contract.status_changed&#x60; with &#x60;status: \&quot;deleted\&quot;&#x60;. Needs Full access.  Guide: https://repull.dev/docs/channels/airbnb/contracts#delete-a-language.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param locale [String] The language of the file: &#x60;en&#x60;, &#x60;fr&#x60;, &#x60;de&#x60;, &#x60;pt-BR&#x60;… One file per language; guests see the one in their language.
    # @param [Hash] opts the optional parameters
    # @return [Array<(DeleteAirbnbListingContract200Response, Integer, Hash)>] DeleteAirbnbListingContract200Response data, response status code and response headers
    def delete_airbnb_listing_contract_with_http_info(id, locale, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.delete_airbnb_listing_contract ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.delete_airbnb_listing_contract"
      end
      # verify the required parameter 'locale' is set
      if @api_client.config.client_side_validation && locale.nil?
        fail ArgumentError, "Missing the required parameter 'locale' when calling AirbnbApi.delete_airbnb_listing_contract"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/contracts/{locale}'.sub('{id}', CGI.escape(id.to_s)).sub('{locale}', CGI.escape(locale.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'DeleteAirbnbListingContract200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.delete_airbnb_listing_contract",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#delete_airbnb_listing_contract\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete an Airbnb photo
    # Remove a single photo from an Airbnb listing. Pass the Airbnb-side photo id as `?photoId=`. **Write-side** — calls Airbnb upstream.  The photo is proven to belong to the listing named in the path first; a photo from another listing returns `404`. Airbnb refuses to delete a listing's last photo. Both stored copies drop the photo on success — `stored` reports whether that succeeded.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param photo_id [String] Airbnb-side photo id to delete.
    # @param [Hash] opts the optional parameters
    # @return [DeleteAirbnbListingPhoto200Response]
    def delete_airbnb_listing_photo(id, photo_id, opts = {})
      data, _status_code, _headers = delete_airbnb_listing_photo_with_http_info(id, photo_id, opts)
      data
    end

    # Delete an Airbnb photo
    # Remove a single photo from an Airbnb listing. Pass the Airbnb-side photo id as &#x60;?photoId&#x3D;&#x60;. **Write-side** — calls Airbnb upstream.  The photo is proven to belong to the listing named in the path first; a photo from another listing returns &#x60;404&#x60;. Airbnb refuses to delete a listing&#39;s last photo. Both stored copies drop the photo on success — &#x60;stored&#x60; reports whether that succeeded.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param photo_id [String] Airbnb-side photo id to delete.
    # @param [Hash] opts the optional parameters
    # @return [Array<(DeleteAirbnbListingPhoto200Response, Integer, Hash)>] DeleteAirbnbListingPhoto200Response data, response status code and response headers
    def delete_airbnb_listing_photo_with_http_info(id, photo_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.delete_airbnb_listing_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.delete_airbnb_listing_photo"
      end
      # verify the required parameter 'photo_id' is set
      if @api_client.config.client_side_validation && photo_id.nil?
        fail ArgumentError, "Missing the required parameter 'photo_id' when calling AirbnbApi.delete_airbnb_listing_photo"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'photoId'] = photo_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'DeleteAirbnbListingPhoto200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.delete_airbnb_listing_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#delete_airbnb_listing_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete an Airbnb room
    # Delete a room from an Airbnb listing, and its beds with it. **Write-side** — calls Airbnb upstream. Pass the Airbnb-side room id as `?roomId=`. Requires a connected Airbnb host, else `404 no_connection`.  The room is proven to belong to the listing named in the path first; a room from another listing returns `404`. Both stored copies drop the room on success — `stored` reports whether that succeeded.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param room_id [String] Airbnb-side room id to delete.
    # @param [Hash] opts the optional parameters
    # @return [DeleteAirbnbListingRoom200Response]
    def delete_airbnb_listing_room(id, room_id, opts = {})
      data, _status_code, _headers = delete_airbnb_listing_room_with_http_info(id, room_id, opts)
      data
    end

    # Delete an Airbnb room
    # Delete a room from an Airbnb listing, and its beds with it. **Write-side** — calls Airbnb upstream. Pass the Airbnb-side room id as &#x60;?roomId&#x3D;&#x60;. Requires a connected Airbnb host, else &#x60;404 no_connection&#x60;.  The room is proven to belong to the listing named in the path first; a room from another listing returns &#x60;404&#x60;. Both stored copies drop the room on success — &#x60;stored&#x60; reports whether that succeeded.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param room_id [String] Airbnb-side room id to delete.
    # @param [Hash] opts the optional parameters
    # @return [Array<(DeleteAirbnbListingRoom200Response, Integer, Hash)>] DeleteAirbnbListingRoom200Response data, response status code and response headers
    def delete_airbnb_listing_room_with_http_info(id, room_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.delete_airbnb_listing_room ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.delete_airbnb_listing_room"
      end
      # verify the required parameter 'room_id' is set
      if @api_client.config.client_side_validation && room_id.nil?
        fail ArgumentError, "Missing the required parameter 'room_id' when calling AirbnbApi.delete_airbnb_listing_room"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'roomId'] = room_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'DeleteAirbnbListingRoom200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.delete_airbnb_listing_room",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#delete_airbnb_listing_room\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete an Airbnb property photo
    # The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (`/v1/channels/airbnb/listings/{id}/photos`), and a room needs its own photos even when the property has a full set.  Remove one photo (`?photo_id=`, or `{\"photo_id\": \"…\"}` in the body). Returns every photo left. Needs Full access.
    # @param id [String] The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :photo_id &#x60;photoId&#x60; from &#x60;GET /photos&#x60;.
    # @return [AddAirbnbPropertyPhotos201Response]
    def delete_airbnb_property_photo(id, opts = {})
      data, _status_code, _headers = delete_airbnb_property_photo_with_http_info(id, opts)
      data
    end

    # Delete an Airbnb property photo
    # The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (&#x60;/v1/channels/airbnb/listings/{id}/photos&#x60;), and a room needs its own photos even when the property has a full set.  Remove one photo (&#x60;?photo_id&#x3D;&#x60;, or &#x60;{\&quot;photo_id\&quot;: \&quot;…\&quot;}&#x60; in the body). Returns every photo left. Needs Full access.
    # @param id [String] The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :photo_id &#x60;photoId&#x60; from &#x60;GET /photos&#x60;.
    # @return [Array<(AddAirbnbPropertyPhotos201Response, Integer, Hash)>] AddAirbnbPropertyPhotos201Response data, response status code and response headers
    def delete_airbnb_property_photo_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.delete_airbnb_property_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.delete_airbnb_property_photo"
      end
      pattern = Regexp.new(/^(airbnb:)?\d+$/)
      if @api_client.config.client_side_validation && id !~ pattern
        fail ArgumentError, "invalid value for 'id' when calling AirbnbApi.delete_airbnb_property_photo, must conform to the pattern #{pattern}."
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/properties/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'photo_id'] = opts[:'photo_id'] if !opts[:'photo_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AddAirbnbPropertyPhotos201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.delete_airbnb_property_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#delete_airbnb_property_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Turn Airbnb Seamless Entry off
    # Turn Airbnb Seamless Entry off for one listing: the lock setup is removed on Airbnb and Repull stops sending stays' access windows to Airbnb. Guests keep their door codes. The same as `PUT` with `{ \"enabled\": false }`. Answers the listing's Seamless Entry state.  **Airbnb must enable it first.** Airbnb enables Seamless Entry per partner app and per host. Until it has, every change answers `409 seamless_entry_not_enabled` and `status` stays `not_enabled` or `disabled` — nothing is sent to Airbnb.  Errors: `404 seamless_entry_no_airbnb_link`, `409 seamless_entry_not_enabled`, `502 seamless_entry_airbnb_failed`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-seamless-entry
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [AirbnbSeamlessEntryResponse]
    def disable_airbnb_listing_seamless_entry(id, opts = {})
      data, _status_code, _headers = disable_airbnb_listing_seamless_entry_with_http_info(id, opts)
      data
    end

    # Turn Airbnb Seamless Entry off
    # Turn Airbnb Seamless Entry off for one listing: the lock setup is removed on Airbnb and Repull stops sending stays&#39; access windows to Airbnb. Guests keep their door codes. The same as &#x60;PUT&#x60; with &#x60;{ \&quot;enabled\&quot;: false }&#x60;. Answers the listing&#39;s Seamless Entry state.  **Airbnb must enable it first.** Airbnb enables Seamless Entry per partner app and per host. Until it has, every change answers &#x60;409 seamless_entry_not_enabled&#x60; and &#x60;status&#x60; stays &#x60;not_enabled&#x60; or &#x60;disabled&#x60; — nothing is sent to Airbnb.  Errors: &#x60;404 seamless_entry_no_airbnb_link&#x60;, &#x60;409 seamless_entry_not_enabled&#x60;, &#x60;502 seamless_entry_airbnb_failed&#x60;.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-seamless-entry
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbSeamlessEntryResponse, Integer, Hash)>] AirbnbSeamlessEntryResponse data, response status code and response headers
    def disable_airbnb_listing_seamless_entry_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.disable_airbnb_listing_seamless_entry ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.disable_airbnb_listing_seamless_entry"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/seamless-entry'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbSeamlessEntryResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.disable_airbnb_listing_seamless_entry",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#disable_airbnb_listing_seamless_entry\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit your review of a guest (publishes, final)
    # Submit your review of a guest — the review with `reviewerRole: \"host\"`. **Submitting publishes it and is final:** Airbnb has no draft and does not allow edits; a second submission is `409 review_already_submitted`. Airbnb accepts it up to 14 days after checkout (`expiresAt`).  Required: `publicReview`, `isRevieweeRecommended` (whether you would host the guest again), and a 1–5 rating for **each** of `cleanliness`, `communication` and `respect_house_rules` — send `rating` to use one score for all three, `categoryRatings` to score them individually, or both (`rating` fills any category you did not rate). Optional: `privateFeedback`, a note to the guest that is not published. A request missing a required piece is refused with `422 invalid_params` naming it, before anything is sent to Airbnb.  ```json {   \"publicReview\": \"Joanne was a great guest.\",   \"rating\": 5,   \"privateFeedback\": \"Thanks for leaving the place so tidy!\",   \"isRevieweeRecommended\": true } ```  A guest's review of you (`reviewerRole: \"guest\"`) cannot be written here — `409 not_host_review`; reply to it with `POST /v1/reviews/{id}/reply`. After the window closes: `409 review_window_closed`.  The same submission is available channel-neutrally as `POST /v1/reviews/{id}/guest-review`. Guide: https://repull.dev/docs/reviews#review-a-guest
    # @param id [String] The review&#39;s &#x60;id&#x60; or &#x60;externalReviewId&#x60;, both as returned by &#x60;GET /v1/reviews&#x60;.
    # @param airbnb_host_review_submit [AirbnbHostReviewSubmit] 
    # @param [Hash] opts the optional parameters
    # @return [AirbnbReview]
    def edit_airbnb_review(id, airbnb_host_review_submit, opts = {})
      data, _status_code, _headers = edit_airbnb_review_with_http_info(id, airbnb_host_review_submit, opts)
      data
    end

    # Submit your review of a guest (publishes, final)
    # Submit your review of a guest — the review with &#x60;reviewerRole: \&quot;host\&quot;&#x60;. **Submitting publishes it and is final:** Airbnb has no draft and does not allow edits; a second submission is &#x60;409 review_already_submitted&#x60;. Airbnb accepts it up to 14 days after checkout (&#x60;expiresAt&#x60;).  Required: &#x60;publicReview&#x60;, &#x60;isRevieweeRecommended&#x60; (whether you would host the guest again), and a 1–5 rating for **each** of &#x60;cleanliness&#x60;, &#x60;communication&#x60; and &#x60;respect_house_rules&#x60; — send &#x60;rating&#x60; to use one score for all three, &#x60;categoryRatings&#x60; to score them individually, or both (&#x60;rating&#x60; fills any category you did not rate). Optional: &#x60;privateFeedback&#x60;, a note to the guest that is not published. A request missing a required piece is refused with &#x60;422 invalid_params&#x60; naming it, before anything is sent to Airbnb.  &#x60;&#x60;&#x60;json {   \&quot;publicReview\&quot;: \&quot;Joanne was a great guest.\&quot;,   \&quot;rating\&quot;: 5,   \&quot;privateFeedback\&quot;: \&quot;Thanks for leaving the place so tidy!\&quot;,   \&quot;isRevieweeRecommended\&quot;: true } &#x60;&#x60;&#x60;  A guest&#39;s review of you (&#x60;reviewerRole: \&quot;guest\&quot;&#x60;) cannot be written here — &#x60;409 not_host_review&#x60;; reply to it with &#x60;POST /v1/reviews/{id}/reply&#x60;. After the window closes: &#x60;409 review_window_closed&#x60;.  The same submission is available channel-neutrally as &#x60;POST /v1/reviews/{id}/guest-review&#x60;. Guide: https://repull.dev/docs/reviews#review-a-guest
    # @param id [String] The review&#39;s &#x60;id&#x60; or &#x60;externalReviewId&#x60;, both as returned by &#x60;GET /v1/reviews&#x60;.
    # @param airbnb_host_review_submit [AirbnbHostReviewSubmit] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbReview, Integer, Hash)>] AirbnbReview data, response status code and response headers
    def edit_airbnb_review_with_http_info(id, airbnb_host_review_submit, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.edit_airbnb_review ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.edit_airbnb_review"
      end
      # verify the required parameter 'airbnb_host_review_submit' is set
      if @api_client.config.client_side_validation && airbnb_host_review_submit.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_host_review_submit' when calling AirbnbApi.edit_airbnb_review"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/reviews/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'AirbnbReview'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.edit_airbnb_review",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#edit_airbnb_review\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb alteration
    # Fetch a single Airbnb reservation alteration by its Airbnb alteration id. **Pure DB read**, workspace-scoped via the reservations join. Returns `404 not_found` when no alteration matches the id in your workspace.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb alteration id.
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbAlteration200Response]
    def get_airbnb_alteration(id, opts = {})
      data, _status_code, _headers = get_airbnb_alteration_with_http_info(id, opts)
      data
    end

    # Get Airbnb alteration
    # Fetch a single Airbnb reservation alteration by its Airbnb alteration id. **Pure DB read**, workspace-scoped via the reservations join. Returns &#x60;404 not_found&#x60; when no alteration matches the id in your workspace.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb alteration id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbAlteration200Response, Integer, Hash)>] GetAirbnbAlteration200Response data, response status code and response headers
    def get_airbnb_alteration_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_alteration ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_alteration"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/alterations/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbAlteration200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_alteration",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_alteration\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb booking settings
    # Read how an Airbnb listing takes bookings and what happens when a guest cancels: booking mode, Instant Book state, the good-track-record requirement, check-in/check-out times, advance notice, preparation time, booking window, the short-stay and long-stay cancellation policies with the policies Airbnb lets the listing use (`cancellation.eligiblePolicies`), the non-refundable option, and the guest controls (children, infants, pets, smoking, events).  **Cancellation policies by Airbnb id.** `cancellation.shortStayPolicyId` is Airbnb's id (`CANCEL_FIRM_14`) and `shortStayPolicy` Repull's short name for it. Airbnb's Limited is `limited` (CANCEL_FIRM_14) and its Firm is `firm` (CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD).  **This is Repull's stored copy, not a live call to Airbnb.** Values come from the local Airbnb mirror that the sync workers fill, so the response always carries `dataFreshness` — check `dataFreshness.stale` (and `dataFreshness.accounts[]` when the workspace has several Airbnb accounts) before treating a value as current.  **Not exposed by Airbnb.** The pre-reservation message and automatic stay extension have no field on Airbnb's `booking_settings` resource, so neither can be read or written here; set the pre-reservation message in the Airbnb host dashboard, and handle extensions through `/v1/channels/airbnb/alterations`. The same-day cutoff is Airbnb's advance-notice hours counted back from 11:59 PM on the check-in day: read it as `advanceNotice.sameDayCutoff` (e.g. `23:00`) or `advanceNotice.hours` (e.g. `1`), and write either one.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive — an inactive listing's data is kept, but it cannot be read or changed through the API until it is activated, and activating it imports anything it is missing, including its calendar.  **Grouped listings (Airbnb properties).** For a listing Airbnb has grouped into a property (`airbnbPropertyId`), check-in/out, Instant Book and the cancellation settings (policies and the non-refundable option) are read live from the property — what guests actually see — and listed in `propertyFields`; everything else is Repull's stored copy.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbBookingSettings200Response]
    def get_airbnb_booking_settings(id, opts = {})
      data, _status_code, _headers = get_airbnb_booking_settings_with_http_info(id, opts)
      data
    end

    # Get Airbnb booking settings
    # Read how an Airbnb listing takes bookings and what happens when a guest cancels: booking mode, Instant Book state, the good-track-record requirement, check-in/check-out times, advance notice, preparation time, booking window, the short-stay and long-stay cancellation policies with the policies Airbnb lets the listing use (&#x60;cancellation.eligiblePolicies&#x60;), the non-refundable option, and the guest controls (children, infants, pets, smoking, events).  **Cancellation policies by Airbnb id.** &#x60;cancellation.shortStayPolicyId&#x60; is Airbnb&#39;s id (&#x60;CANCEL_FIRM_14&#x60;) and &#x60;shortStayPolicy&#x60; Repull&#39;s short name for it. Airbnb&#39;s Limited is &#x60;limited&#x60; (CANCEL_FIRM_14) and its Firm is &#x60;firm&#x60; (CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD).  **This is Repull&#39;s stored copy, not a live call to Airbnb.** Values come from the local Airbnb mirror that the sync workers fill, so the response always carries &#x60;dataFreshness&#x60; — check &#x60;dataFreshness.stale&#x60; (and &#x60;dataFreshness.accounts[]&#x60; when the workspace has several Airbnb accounts) before treating a value as current.  **Not exposed by Airbnb.** The pre-reservation message and automatic stay extension have no field on Airbnb&#39;s &#x60;booking_settings&#x60; resource, so neither can be read or written here; set the pre-reservation message in the Airbnb host dashboard, and handle extensions through &#x60;/v1/channels/airbnb/alterations&#x60;. The same-day cutoff is Airbnb&#39;s advance-notice hours counted back from 11:59 PM on the check-in day: read it as &#x60;advanceNotice.sameDayCutoff&#x60; (e.g. &#x60;23:00&#x60;) or &#x60;advanceNotice.hours&#x60; (e.g. &#x60;1&#x60;), and write either one.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive — an inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated, and activating it imports anything it is missing, including its calendar.  **Grouped listings (Airbnb properties).** For a listing Airbnb has grouped into a property (&#x60;airbnbPropertyId&#x60;), check-in/out, Instant Book and the cancellation settings (policies and the non-refundable option) are read live from the property — what guests actually see — and listed in &#x60;propertyFields&#x60;; everything else is Repull&#39;s stored copy.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbBookingSettings200Response, Integer, Hash)>] GetAirbnbBookingSettings200Response data, response status code and response headers
    def get_airbnb_booking_settings_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_booking_settings ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_booking_settings"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/booking-settings'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbBookingSettings200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_booking_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_booking_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb check-in guide
    # Return every published locale variant of an Airbnb listing's check-in guide. **Pure DB read** from `listings_airbnb_check_in_guides`. Pass `?locale=en` to filter to one locale (prefix match). Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :locale Filter to a single locale (prefix match, case-insensitive).
    # @return [GetAirbnbCheckinGuide200Response]
    def get_airbnb_checkin_guide(id, opts = {})
      data, _status_code, _headers = get_airbnb_checkin_guide_with_http_info(id, opts)
      data
    end

    # Get Airbnb check-in guide
    # Return every published locale variant of an Airbnb listing&#39;s check-in guide. **Pure DB read** from &#x60;listings_airbnb_check_in_guides&#x60;. Pass &#x60;?locale&#x3D;en&#x60; to filter to one locale (prefix match). Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :locale Filter to a single locale (prefix match, case-insensitive).
    # @return [Array<(GetAirbnbCheckinGuide200Response, Integer, Hash)>] GetAirbnbCheckinGuide200Response data, response status code and response headers
    def get_airbnb_checkin_guide_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_checkin_guide ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_checkin_guide"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/checkin-guide'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'locale'] = opts[:'locale'] if !opts[:'locale'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbCheckinGuide200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_checkin_guide",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_checkin_guide\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb checkout guide
    # Return the checkout tasks an Airbnb listing shows guests at departure, in the order Airbnb shows them, with the host's note for each (`instructions`, `null` when the task has none). Read from Repull's synced copy of the listing; no call to Airbnb. `taskType` uses the same values as `checkoutTasks[].taskType` on `PUT /v1/listings/{id}/content`. `data` is empty when the listing has no checkout tasks. Returns `404` when the listing has no Airbnb connection in this workspace.  The requests Airbnb keeps on the listing itself are at the top level: `requestsBeforeCheckout` (what the guest is asked to do before leaving, as one text) and `lockUp` (`{ enabled, detail }`). On Airbnb's current API these replace the structured tasks: `data` keeps the older task list as synced, and `requestsBeforeCheckout` / `lockUp` are what Airbnb shows guests now. `?source=live` reads them from Airbnb now.  `contentReview` is Airbnb's review of the checkout additional requests: what it flagged and how to fix it (`null` until Airbnb reviews them; full detail at `GET …/content-reviews`).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :source &#x60;live&#x60; reads the request fields from Airbnb now (and updates Repull&#39;s copy); default is Repull&#39;s stored copy. (default to 'stored')
    # @return [GetAirbnbCheckoutGuide200Response]
    def get_airbnb_checkout_guide(id, opts = {})
      data, _status_code, _headers = get_airbnb_checkout_guide_with_http_info(id, opts)
      data
    end

    # Get Airbnb checkout guide
    # Return the checkout tasks an Airbnb listing shows guests at departure, in the order Airbnb shows them, with the host&#39;s note for each (&#x60;instructions&#x60;, &#x60;null&#x60; when the task has none). Read from Repull&#39;s synced copy of the listing; no call to Airbnb. &#x60;taskType&#x60; uses the same values as &#x60;checkoutTasks[].taskType&#x60; on &#x60;PUT /v1/listings/{id}/content&#x60;. &#x60;data&#x60; is empty when the listing has no checkout tasks. Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace.  The requests Airbnb keeps on the listing itself are at the top level: &#x60;requestsBeforeCheckout&#x60; (what the guest is asked to do before leaving, as one text) and &#x60;lockUp&#x60; (&#x60;{ enabled, detail }&#x60;). On Airbnb&#39;s current API these replace the structured tasks: &#x60;data&#x60; keeps the older task list as synced, and &#x60;requestsBeforeCheckout&#x60; / &#x60;lockUp&#x60; are what Airbnb shows guests now. &#x60;?source&#x3D;live&#x60; reads them from Airbnb now.  &#x60;contentReview&#x60; is Airbnb&#39;s review of the checkout additional requests: what it flagged and how to fix it (&#x60;null&#x60; until Airbnb reviews them; full detail at &#x60;GET …/content-reviews&#x60;).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :source &#x60;live&#x60; reads the request fields from Airbnb now (and updates Repull&#39;s copy); default is Repull&#39;s stored copy. (default to 'stored')
    # @return [Array<(GetAirbnbCheckoutGuide200Response, Integer, Hash)>] GetAirbnbCheckoutGuide200Response data, response status code and response headers
    def get_airbnb_checkout_guide_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_checkout_guide ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_checkout_guide"
      end
      allowable_values = ["live", "stored"]
      if @api_client.config.client_side_validation && opts[:'source'] && !allowable_values.include?(opts[:'source'])
        fail ArgumentError, "invalid value for \"source\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/checkout-guide'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'source'] = opts[:'source'] if !opts[:'source'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbCheckoutGuide200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_checkout_guide",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_checkout_guide\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb connection state
    # Returns the workspace's Airbnb host connection state in one envelope. Use this instead of inferring connection health from per-listing 401s on `GET /v1/channels/airbnb/listings` — that's noisy (every per-listing call has to fail before you know) and ambiguous (a single 5xx looks identical to a deauth).  Pure DB read — does NOT touch Airbnb's API, so it's cheap to poll from a status-page surface.  The response includes one row per Airbnb host the workspace has linked. Each row carries `isConnected`, `lastSyncedAt`, `deactivatedAt`, and `lastDisconnectReason` (most recent non-backfill row in `airbnb_host_events`).  A self-serve `fixUrl` is included whenever `status` is anything other than `connected` — points at the dashboard where the host re-authorizes (or initiates the first OAuth flow for `never_connected` workspaces).
    # @param [Hash] opts the optional parameters
    # @return [AirbnbConnectionResponse]
    def get_airbnb_connection(opts = {})
      data, _status_code, _headers = get_airbnb_connection_with_http_info(opts)
      data
    end

    # Get Airbnb connection state
    # Returns the workspace&#39;s Airbnb host connection state in one envelope. Use this instead of inferring connection health from per-listing 401s on &#x60;GET /v1/channels/airbnb/listings&#x60; — that&#39;s noisy (every per-listing call has to fail before you know) and ambiguous (a single 5xx looks identical to a deauth).  Pure DB read — does NOT touch Airbnb&#39;s API, so it&#39;s cheap to poll from a status-page surface.  The response includes one row per Airbnb host the workspace has linked. Each row carries &#x60;isConnected&#x60;, &#x60;lastSyncedAt&#x60;, &#x60;deactivatedAt&#x60;, and &#x60;lastDisconnectReason&#x60; (most recent non-backfill row in &#x60;airbnb_host_events&#x60;).  A self-serve &#x60;fixUrl&#x60; is included whenever &#x60;status&#x60; is anything other than &#x60;connected&#x60; — points at the dashboard where the host re-authorizes (or initiates the first OAuth flow for &#x60;never_connected&#x60; workspaces).
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbConnectionResponse, Integer, Hash)>] AirbnbConnectionResponse data, response status code and response headers
    def get_airbnb_connection_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_connection ...'
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/connection'

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbConnectionResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_connection",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_connection\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb content review
    # What Airbnb flagged in the text the host writes for guests — the house rules (`requests_during_stay`) and the checkout requests (`requests_before_checkout`) — with the exact flagged text, the issue type and how to fix it. A confirmed issue can lead to enforcement on the listing.  By default this is **Repull's stored copy**, kept current by Airbnb's notifications and Repull's listing sync. `source=live` asks Airbnb now (and stores the answer). Works on Read only connections.  `listing.content_review.status_changed` tells you when a review changes. Guide: https://repull.dev/docs/channels/airbnb/content-review.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :field_types Comma-separated: &#x60;requests_during_stay&#x60;, &#x60;requests_before_checkout&#x60;. Both when left out.
    # @option opts [String] :source &#x60;live&#x60; reads Airbnb now instead of the stored copy. (default to 'stored')
    # @return [GetAirbnbContentReviews200Response]
    def get_airbnb_content_reviews(id, opts = {})
      data, _status_code, _headers = get_airbnb_content_reviews_with_http_info(id, opts)
      data
    end

    # Get Airbnb content review
    # What Airbnb flagged in the text the host writes for guests — the house rules (&#x60;requests_during_stay&#x60;) and the checkout requests (&#x60;requests_before_checkout&#x60;) — with the exact flagged text, the issue type and how to fix it. A confirmed issue can lead to enforcement on the listing.  By default this is **Repull&#39;s stored copy**, kept current by Airbnb&#39;s notifications and Repull&#39;s listing sync. &#x60;source&#x3D;live&#x60; asks Airbnb now (and stores the answer). Works on Read only connections.  &#x60;listing.content_review.status_changed&#x60; tells you when a review changes. Guide: https://repull.dev/docs/channels/airbnb/content-review.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :field_types Comma-separated: &#x60;requests_during_stay&#x60;, &#x60;requests_before_checkout&#x60;. Both when left out.
    # @option opts [String] :source &#x60;live&#x60; reads Airbnb now instead of the stored copy. (default to 'stored')
    # @return [Array<(GetAirbnbContentReviews200Response, Integer, Hash)>] GetAirbnbContentReviews200Response data, response status code and response headers
    def get_airbnb_content_reviews_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_content_reviews ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_content_reviews"
      end
      allowable_values = ["stored", "live"]
      if @api_client.config.client_side_validation && opts[:'source'] && !allowable_values.include?(opts[:'source'])
        fail ArgumentError, "invalid value for \"source\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/content-reviews'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'fieldTypes'] = opts[:'field_types'] if !opts[:'field_types'].nil?
      query_params[:'source'] = opts[:'source'] if !opts[:'source'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbContentReviews200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_content_reviews",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_content_reviews\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb house rules
    # The listing's house rules under the names Vrbo's `GET /v1/channels/vrbo/listings/{id}/house-rules` uses: check-in and check-out times, guest capacity, whether children, infants, pets, smoking and events are allowed, Airbnb's \"things to know\" (`expectations`), and the written rules per language. It also has the rules Airbnb keeps on the listing itself: the requests during the stay (`requestsDuringStay`), local rules from a homeowners association or the local government (`localRules`) and quiet hours (`quietHours`). `contentReview` is Airbnb's review of the written rules — what it flagged and how to fix it (`GET …/content-reviews` has the full detail). **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb. `?source=live` reads the request fields from Airbnb now.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.  **Grouped listings:** when Airbnb has grouped the listing into a property (`airbnbPropertyId`), the fields the property owns are read live from it and named in `propertyFields`.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :source &#x60;live&#x60; reads the request fields from Airbnb now (and updates Repull&#39;s copy); default is Repull&#39;s stored copy. (default to 'stored')
    # @return [GetAirbnbHouseRules200Response]
    def get_airbnb_house_rules(id, opts = {})
      data, _status_code, _headers = get_airbnb_house_rules_with_http_info(id, opts)
      data
    end

    # Get Airbnb house rules
    # The listing&#39;s house rules under the names Vrbo&#39;s &#x60;GET /v1/channels/vrbo/listings/{id}/house-rules&#x60; uses: check-in and check-out times, guest capacity, whether children, infants, pets, smoking and events are allowed, Airbnb&#39;s \&quot;things to know\&quot; (&#x60;expectations&#x60;), and the written rules per language. It also has the rules Airbnb keeps on the listing itself: the requests during the stay (&#x60;requestsDuringStay&#x60;), local rules from a homeowners association or the local government (&#x60;localRules&#x60;) and quiet hours (&#x60;quietHours&#x60;). &#x60;contentReview&#x60; is Airbnb&#39;s review of the written rules — what it flagged and how to fix it (&#x60;GET …/content-reviews&#x60; has the full detail). **Repull&#39;s stored copy**, like every Airbnb read: check &#x60;dataFreshness&#x60; before treating a value as current. &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; refreshes it from Airbnb. &#x60;?source&#x3D;live&#x60; reads the request fields from Airbnb now.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.  **Grouped listings:** when Airbnb has grouped the listing into a property (&#x60;airbnbPropertyId&#x60;), the fields the property owns are read live from it and named in &#x60;propertyFields&#x60;.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :source &#x60;live&#x60; reads the request fields from Airbnb now (and updates Repull&#39;s copy); default is Repull&#39;s stored copy. (default to 'stored')
    # @return [Array<(GetAirbnbHouseRules200Response, Integer, Hash)>] GetAirbnbHouseRules200Response data, response status code and response headers
    def get_airbnb_house_rules_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_house_rules ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_house_rules"
      end
      allowable_values = ["live", "stored"]
      if @api_client.config.client_side_validation && opts[:'source'] && !allowable_values.include?(opts[:'source'])
        fail ArgumentError, "invalid value for \"source\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/house-rules'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'source'] = opts[:'source'] if !opts[:'source'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbHouseRules200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_house_rules",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_house_rules\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb listing
    # Fetch all Airbnb connection rows for a single Repull listing id. A property may be linked from multiple Airbnb hosts — every match is returned. Pass `?include=amenities` to enrich each row with its current Airbnb amenities.  Each row carries `syncCategory` — Airbnb's own per-listing API sync decision (`sync_all`, `sync_rates_and_availability`, or `none`) — and `writable`, which is `false` exactly when that category is `none`, meaning Airbnb refuses every write to the listing and Repull returns `403 listing_not_api_connected` without sending anything. `GET /v1/channels/airbnb/listings` reports both fields for the whole portfolio in one call.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :include Comma-separated expansions. Currently supported: &#x60;amenities&#x60;.
    # @return [GetAirbnbListing200Response]
    def get_airbnb_listing(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_with_http_info(id, opts)
      data
    end

    # Get Airbnb listing
    # Fetch all Airbnb connection rows for a single Repull listing id. A property may be linked from multiple Airbnb hosts — every match is returned. Pass &#x60;?include&#x3D;amenities&#x60; to enrich each row with its current Airbnb amenities.  Each row carries &#x60;syncCategory&#x60; — Airbnb&#39;s own per-listing API sync decision (&#x60;sync_all&#x60;, &#x60;sync_rates_and_availability&#x60;, or &#x60;none&#x60;) — and &#x60;writable&#x60;, which is &#x60;false&#x60; exactly when that category is &#x60;none&#x60;, meaning Airbnb refuses every write to the listing and Repull returns &#x60;403 listing_not_api_connected&#x60; without sending anything. &#x60;GET /v1/channels/airbnb/listings&#x60; reports both fields for the whole portfolio in one call.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :include Comma-separated expansions. Currently supported: &#x60;amenities&#x60;.
    # @return [Array<(GetAirbnbListing200Response, Integer, Hash)>] GetAirbnbListing200Response data, response status code and response headers
    def get_airbnb_listing_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'include'] = opts[:'include'] if !opts[:'include'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbListing200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb availability
    # **Deprecated** — use `GET /v1/availability/{id} (with dates), or GET /v1/listings/{id}/calendar-settings (without dates)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-availability). It is removed only once no one calls it.  Read the per-day availability calendar for an Airbnb listing. Returns one row per day including price overrides, min-stay, and blocked status.  `model` is the listing's Airbnb pricing-and-availability model as Repull last stored it: `{ modelType, inModelTransition, updatedAt }`, or `null` when none is stored yet (`GET .../pricing` reads it from Airbnb on a Full access connection).  The calendar is served from Repull's stored copy, refreshed by the periodic sync. A successful calendar write through `PUT .../availability` or `PUT .../pricing` (`type: \"calendar\"`) updates the stored days immediately, so reading back right after a write returns the values you published. Changes made directly on Airbnb appear after the next sync (`dataFreshness.lastSyncedAt`). When the listing's calendar was never imported from Airbnb (for example, it was connected while unlisted), `dataFreshness` reads `stale: true`, `reason: never_synced`, `lastSyncedAt: null`; activating the listing, or `POST /v1/connections/{id}/imports` with `scope: \"listings\"`, imports the missing nights.  **Coverage:** with `start_date` + `end_date`, `data.coverage` gives `{ from, to }`, the first and last stored date for the listing (the sync keeps about 12 months ahead). A date outside that window is not stored, so a missing date there means \"not covered\", not \"nothing set\". Request it again once `coverage.to` reaches it.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def get_airbnb_listing_availability(id, opts = {})
      get_airbnb_listing_availability_with_http_info(id, opts)
      nil
    end

    # Get Airbnb availability
    # **Deprecated** — use &#x60;GET /v1/availability/{id} (with dates), or GET /v1/listings/{id}/calendar-settings (without dates)&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-availability). It is removed only once no one calls it.  Read the per-day availability calendar for an Airbnb listing. Returns one row per day including price overrides, min-stay, and blocked status.  &#x60;model&#x60; is the listing&#39;s Airbnb pricing-and-availability model as Repull last stored it: &#x60;{ modelType, inModelTransition, updatedAt }&#x60;, or &#x60;null&#x60; when none is stored yet (&#x60;GET .../pricing&#x60; reads it from Airbnb on a Full access connection).  The calendar is served from Repull&#39;s stored copy, refreshed by the periodic sync. A successful calendar write through &#x60;PUT .../availability&#x60; or &#x60;PUT .../pricing&#x60; (&#x60;type: \&quot;calendar\&quot;&#x60;) updates the stored days immediately, so reading back right after a write returns the values you published. Changes made directly on Airbnb appear after the next sync (&#x60;dataFreshness.lastSyncedAt&#x60;). When the listing&#39;s calendar was never imported from Airbnb (for example, it was connected while unlisted), &#x60;dataFreshness&#x60; reads &#x60;stale: true&#x60;, &#x60;reason: never_synced&#x60;, &#x60;lastSyncedAt: null&#x60;; activating the listing, or &#x60;POST /v1/connections/{id}/imports&#x60; with &#x60;scope: \&quot;listings\&quot;&#x60;, imports the missing nights.  **Coverage:** with &#x60;start_date&#x60; + &#x60;end_date&#x60;, &#x60;data.coverage&#x60; gives &#x60;{ from, to }&#x60;, the first and last stored date for the listing (the sync keeps about 12 months ahead). A date outside that window is not stored, so a missing date there means \&quot;not covered\&quot;, not \&quot;nothing set\&quot;. Request it again once &#x60;coverage.to&#x60; reaches it.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def get_airbnb_listing_availability_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_availability ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_availability"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/availability'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get the Airbnb cancellation policy
    # The short-stay and long-stay cancellation policies, the non-refundable option, and the policies Airbnb lets this listing use (`eligiblePolicies`) — the same section as `GET /v1/channels/vrbo/listings/{id}/cancellation`, and the `cancellation` of `GET …/booking-settings`. **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbListingCancellation200Response]
    def get_airbnb_listing_cancellation(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_cancellation_with_http_info(id, opts)
      data
    end

    # Get the Airbnb cancellation policy
    # The short-stay and long-stay cancellation policies, the non-refundable option, and the policies Airbnb lets this listing use (&#x60;eligiblePolicies&#x60;) — the same section as &#x60;GET /v1/channels/vrbo/listings/{id}/cancellation&#x60;, and the &#x60;cancellation&#x60; of &#x60;GET …/booking-settings&#x60;. **Repull&#39;s stored copy**, like every Airbnb read: check &#x60;dataFreshness&#x60; before treating a value as current. &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; refreshes it from Airbnb.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbListingCancellation200Response, Integer, Hash)>] GetAirbnbListingCancellation200Response data, response status code and response headers
    def get_airbnb_listing_cancellation_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_cancellation ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_cancellation"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/cancellation'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbListingCancellation200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_cancellation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_cancellation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb listing contract
    # The rental agreement guests read and download on Airbnb before they book: the reasons, one file per language with Airbnb's status, the reasons this listing can use, and the uploads Airbnb is still checking. Read live from Airbnb. Works on any connection.  Guide: https://repull.dev/docs/channels/airbnb/contracts.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbListingContract200Response]
    def get_airbnb_listing_contract(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_contract_with_http_info(id, opts)
      data
    end

    # Get Airbnb listing contract
    # The rental agreement guests read and download on Airbnb before they book: the reasons, one file per language with Airbnb&#39;s status, the reasons this listing can use, and the uploads Airbnb is still checking. Read live from Airbnb. Works on any connection.  Guide: https://repull.dev/docs/channels/airbnb/contracts.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbListingContract200Response, Integer, Hash)>] GetAirbnbListingContract200Response data, response status code and response headers
    def get_airbnb_listing_contract_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_contract ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_contract"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/contracts'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbListingContract200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_contract",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_contract\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb listing details
    # What kind of property Airbnb thinks this is — property type group and category, room type, capacity, bedrooms, beds, bathrooms — plus the check-in method (`checkInOption`), the Wi-Fi network and password guests see (`wifiNetwork`, `wifiPassword`), the house manual (`houseManual`), the host-only internal name (`listingNickname`), whether the listing is live (`hasAvailability`), and **`lockedFields`: the attributes Airbnb has locked from API updates on this listing**.  **Pure DB read** from the local mirror, one entry per Airbnb connection.  Read `lockedFields` before a content write. Airbnb does not refuse a write to a locked attribute: it returns 200, reports the attribute as locked, and applies nothing — which is why a write can look successful and change nothing. Airbnb locks an attribute when the host edits it on Airbnb. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbListingDetails200Response]
    def get_airbnb_listing_details(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_details_with_http_info(id, opts)
      data
    end

    # Get Airbnb listing details
    # What kind of property Airbnb thinks this is — property type group and category, room type, capacity, bedrooms, beds, bathrooms — plus the check-in method (&#x60;checkInOption&#x60;), the Wi-Fi network and password guests see (&#x60;wifiNetwork&#x60;, &#x60;wifiPassword&#x60;), the house manual (&#x60;houseManual&#x60;), the host-only internal name (&#x60;listingNickname&#x60;), whether the listing is live (&#x60;hasAvailability&#x60;), and **&#x60;lockedFields&#x60;: the attributes Airbnb has locked from API updates on this listing**.  **Pure DB read** from the local mirror, one entry per Airbnb connection.  Read &#x60;lockedFields&#x60; before a content write. Airbnb does not refuse a write to a locked attribute: it returns 200, reports the attribute as locked, and applies nothing — which is why a write can look successful and change nothing. Airbnb locks an attribute when the host edits it on Airbnb. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbListingDetails200Response, Integer, Hash)>] GetAirbnbListingDetails200Response data, response status code and response headers
    def get_airbnb_listing_details_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_details ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_details"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/details'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbListingDetails200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_details",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_details\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb fees
    # The listing's Airbnb fees (cleaning, pets, extra guests, management, linens, …) — the same section as `GET /v1/channels/vrbo/listings/{id}/fees`, and the `fees` of `GET …/pricing`. **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbListingFees200Response]
    def get_airbnb_listing_fees(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_fees_with_http_info(id, opts)
      data
    end

    # Get Airbnb fees
    # The listing&#39;s Airbnb fees (cleaning, pets, extra guests, management, linens, …) — the same section as &#x60;GET /v1/channels/vrbo/listings/{id}/fees&#x60;, and the &#x60;fees&#x60; of &#x60;GET …/pricing&#x60;. **Repull&#39;s stored copy**, like every Airbnb read: check &#x60;dataFreshness&#x60; before treating a value as current. &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; refreshes it from Airbnb.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbListingFees200Response, Integer, Hash)>] GetAirbnbListingFees200Response data, response status code and response headers
    def get_airbnb_listing_fees_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_fees ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_fees"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/fees'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbListingFees200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_fees",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_fees\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Optimize for Airbnb for a listing
    # Optimize for Airbnb for one listing: whether Airbnb has switched it on for the listing's Airbnb account (`feature`), the opportunities Airbnb offers (nights it expects to sell well — a `stayPeriod`, offered during a `bookingPeriod`), the latest decision on each, and the listing's holds with what each other channel is doing.  Opt in or out with `POST /v1/channels/airbnb/listings/{id}/optimize/{opportunityId}`. While a hold is in force its nights sell on Airbnb only: Repull closes them on every other connected channel and reopens the free ones when the booking period ends. Airbnb's demand insight is not a guarantee of bookings.  Opportunities are refreshed when Airbnb announces a change and at least daily; `airbnb.optimize.opportunities_refreshed` fires when something new arrives.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-optimize
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [AirbnbOptimizeListingResponse]
    def get_airbnb_listing_optimize(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_optimize_with_http_info(id, opts)
      data
    end

    # Get Optimize for Airbnb for a listing
    # Optimize for Airbnb for one listing: whether Airbnb has switched it on for the listing&#39;s Airbnb account (&#x60;feature&#x60;), the opportunities Airbnb offers (nights it expects to sell well — a &#x60;stayPeriod&#x60;, offered during a &#x60;bookingPeriod&#x60;), the latest decision on each, and the listing&#39;s holds with what each other channel is doing.  Opt in or out with &#x60;POST /v1/channels/airbnb/listings/{id}/optimize/{opportunityId}&#x60;. While a hold is in force its nights sell on Airbnb only: Repull closes them on every other connected channel and reopens the free ones when the booking period ends. Airbnb&#39;s demand insight is not a guarantee of bookings.  Opportunities are refreshed when Airbnb announces a change and at least daily; &#x60;airbnb.optimize.opportunities_refreshed&#x60; fires when something new arrives.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-optimize
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbOptimizeListingResponse, Integer, Hash)>] AirbnbOptimizeListingResponse data, response status code and response headers
    def get_airbnb_listing_optimize_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_optimize ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_optimize"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/optimize'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbOptimizeListingResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_optimize",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_optimize\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb pricing
    # Repull's stored copy of the listing's Airbnb pricing: `model`, `pricing` (base and weekend price, guests included, extra-person price, service-fee split, `standardFees`, taxes and the default pricing rules: length of stay, last minute, early bird), and the same `fees` and `taxes` as `GET …/fees` and `GET …/taxes`. Every key is camelCase, like every Repull response. Check `dataFreshness`; `POST /v1/listings/{id}/pull/airbnb` refreshes the copy.  **Units:** prices (`defaultDailyPrice`, `weekendPrice`, `pricePerExtraPerson`) are decimal strings in plain units of `listingCurrency`. Fees: Airbnb's units, unchanged by Repull: with `amountType` / `amount_type` `flat` the amount is in **micro-units of the listing currency** (amount × 1,000,000, so `180000000` is 180.00 in `listingCurrency`); with `percent` it is a whole percent (`10` = 10%). Writes (`PUT …/pricing` `type: \"fees\"`, `PUT …/fees`) take the same units.  `model` is the listing's Airbnb pricing-and-availability model: `{ modelType, inModelTransition, updatedAt }`, where `modelType` is `STANDARD`, `LOS_RECORD` or `RATE_PLAN` (null when Airbnb has none set) and `inModelTransition` is true while Airbnb moves the listing between models. It is kept current by `PUT .../pricing` `type: \"model\"`, by `POST /v1/listings/{id}/pull/airbnb` and by the Airbnb import. When Repull has not stored it yet, a Full access connection reads it from Airbnb once; `model` is `null` when the model is not known.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbListingPricing200Response]
    def get_airbnb_listing_pricing(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_pricing_with_http_info(id, opts)
      data
    end

    # Get Airbnb pricing
    # Repull&#39;s stored copy of the listing&#39;s Airbnb pricing: &#x60;model&#x60;, &#x60;pricing&#x60; (base and weekend price, guests included, extra-person price, service-fee split, &#x60;standardFees&#x60;, taxes and the default pricing rules: length of stay, last minute, early bird), and the same &#x60;fees&#x60; and &#x60;taxes&#x60; as &#x60;GET …/fees&#x60; and &#x60;GET …/taxes&#x60;. Every key is camelCase, like every Repull response. Check &#x60;dataFreshness&#x60;; &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; refreshes the copy.  **Units:** prices (&#x60;defaultDailyPrice&#x60;, &#x60;weekendPrice&#x60;, &#x60;pricePerExtraPerson&#x60;) are decimal strings in plain units of &#x60;listingCurrency&#x60;. Fees: Airbnb&#39;s units, unchanged by Repull: with &#x60;amountType&#x60; / &#x60;amount_type&#x60; &#x60;flat&#x60; the amount is in **micro-units of the listing currency** (amount × 1,000,000, so &#x60;180000000&#x60; is 180.00 in &#x60;listingCurrency&#x60;); with &#x60;percent&#x60; it is a whole percent (&#x60;10&#x60; &#x3D; 10%). Writes (&#x60;PUT …/pricing&#x60; &#x60;type: \&quot;fees\&quot;&#x60;, &#x60;PUT …/fees&#x60;) take the same units.  &#x60;model&#x60; is the listing&#39;s Airbnb pricing-and-availability model: &#x60;{ modelType, inModelTransition, updatedAt }&#x60;, where &#x60;modelType&#x60; is &#x60;STANDARD&#x60;, &#x60;LOS_RECORD&#x60; or &#x60;RATE_PLAN&#x60; (null when Airbnb has none set) and &#x60;inModelTransition&#x60; is true while Airbnb moves the listing between models. It is kept current by &#x60;PUT .../pricing&#x60; &#x60;type: \&quot;model\&quot;&#x60;, by &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; and by the Airbnb import. When Repull has not stored it yet, a Full access connection reads it from Airbnb once; &#x60;model&#x60; is &#x60;null&#x60; when the model is not known.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbListingPricing200Response, Integer, Hash)>] GetAirbnbListingPricing200Response data, response status code and response headers
    def get_airbnb_listing_pricing_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_pricing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_pricing"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/pricing'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbListingPricing200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb listing quality
    # Return an Airbnb listing's quality signals — standards, reservation issues, and monthly quality stats. **Pure DB read** from the local quality mirrors. Scope the response with `?type=all|standards|issues|stats` (default `all`, which returns `{ standards, issues }`). With `type=stats` and `type=all` the answer also carries `host`: monthly quality statistics for the Airbnb host account the listing is connected through (`airbnbHostId`, `source`, `monthly`): Airbnb's own host numbers when Repull has them (`source: \"airbnb\"`), otherwise the counts summed from that host's listings in your workspace with the rates `null` (`source: \"listings_aggregate\"`). Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Which quality slice to return. &#x60;all&#x60; returns &#x60;{ standards, issues }&#x60; plus &#x60;host&#x60;; &#x60;stats&#x60; returns the listing&#39;s monthly stats plus &#x60;host&#x60;. (default to 'all')
    # @return [GetAirbnbListingQuality200Response]
    def get_airbnb_listing_quality(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_quality_with_http_info(id, opts)
      data
    end

    # Get Airbnb listing quality
    # Return an Airbnb listing&#39;s quality signals — standards, reservation issues, and monthly quality stats. **Pure DB read** from the local quality mirrors. Scope the response with &#x60;?type&#x3D;all|standards|issues|stats&#x60; (default &#x60;all&#x60;, which returns &#x60;{ standards, issues }&#x60;). With &#x60;type&#x3D;stats&#x60; and &#x60;type&#x3D;all&#x60; the answer also carries &#x60;host&#x60;: monthly quality statistics for the Airbnb host account the listing is connected through (&#x60;airbnbHostId&#x60;, &#x60;source&#x60;, &#x60;monthly&#x60;): Airbnb&#39;s own host numbers when Repull has them (&#x60;source: \&quot;airbnb\&quot;&#x60;), otherwise the counts summed from that host&#39;s listings in your workspace with the rates &#x60;null&#x60; (&#x60;source: \&quot;listings_aggregate\&quot;&#x60;). Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Which quality slice to return. &#x60;all&#x60; returns &#x60;{ standards, issues }&#x60; plus &#x60;host&#x60;; &#x60;stats&#x60; returns the listing&#39;s monthly stats plus &#x60;host&#x60;. (default to 'all')
    # @return [Array<(GetAirbnbListingQuality200Response, Integer, Hash)>] GetAirbnbListingQuality200Response data, response status code and response headers
    def get_airbnb_listing_quality_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_quality ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_quality"
      end
      allowable_values = ["all", "standards", "issues", "stats"]
      if @api_client.config.client_side_validation && opts[:'type'] && !allowable_values.include?(opts[:'type'])
        fail ArgumentError, "invalid value for \"type\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/quality'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbListingQuality200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_quality",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_quality\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb Seamless Entry for a listing
    # Airbnb Seamless Entry for one listing: whether it is on, its `status`, the lock Repull sends to Airbnb (`lockPreview`), the backup entry instruction, and `blockers` — anything that stops it from being turned on right now. Makes no call to Airbnb, and never returns a door code.  With Seamless Entry on, Airbnb shows each guest their door code and how to use the lock in the Airbnb app; Repull sends each stay's access window to Airbnb (see `channelDetails.airbnb.seamlessEntry` on the reservation).  **Airbnb must enable it first.** Airbnb enables Seamless Entry per partner app and per host. Until it has, every change answers `409 seamless_entry_not_enabled` and `status` stays `not_enabled` or `disabled` — nothing is sent to Airbnb.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-seamless-entry
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [AirbnbSeamlessEntryResponse]
    def get_airbnb_listing_seamless_entry(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_seamless_entry_with_http_info(id, opts)
      data
    end

    # Get Airbnb Seamless Entry for a listing
    # Airbnb Seamless Entry for one listing: whether it is on, its &#x60;status&#x60;, the lock Repull sends to Airbnb (&#x60;lockPreview&#x60;), the backup entry instruction, and &#x60;blockers&#x60; — anything that stops it from being turned on right now. Makes no call to Airbnb, and never returns a door code.  With Seamless Entry on, Airbnb shows each guest their door code and how to use the lock in the Airbnb app; Repull sends each stay&#39;s access window to Airbnb (see &#x60;channelDetails.airbnb.seamlessEntry&#x60; on the reservation).  **Airbnb must enable it first.** Airbnb enables Seamless Entry per partner app and per host. Until it has, every change answers &#x60;409 seamless_entry_not_enabled&#x60; and &#x60;status&#x60; stays &#x60;not_enabled&#x60; or &#x60;disabled&#x60; — nothing is sent to Airbnb.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-seamless-entry
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbSeamlessEntryResponse, Integer, Hash)>] AirbnbSeamlessEntryResponse data, response status code and response headers
    def get_airbnb_listing_seamless_entry_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_seamless_entry ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_seamless_entry"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/seamless-entry'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbSeamlessEntryResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_seamless_entry",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_seamless_entry\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb listing settings
    # Return an Airbnb listing's host roles, published locales, and regulatory permits. **Pure DB read** — host roles from `listings_airbnb_details.host_roles`, locales from distinct `listings_airbnb_descriptions.locale`, permits from `listings_airbnb_permits`. Scope with `?type=all|hosts|permits|locales` (default `all`, which returns `{ hosts, locales }`). Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Which settings slice to return. &#x60;all&#x60; returns &#x60;{ hosts, locales }&#x60;. (default to 'all')
    # @return [GetAirbnbListingSettings200Response]
    def get_airbnb_listing_settings(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_settings_with_http_info(id, opts)
      data
    end

    # Get Airbnb listing settings
    # Return an Airbnb listing&#39;s host roles, published locales, and regulatory permits. **Pure DB read** — host roles from &#x60;listings_airbnb_details.host_roles&#x60;, locales from distinct &#x60;listings_airbnb_descriptions.locale&#x60;, permits from &#x60;listings_airbnb_permits&#x60;. Scope with &#x60;?type&#x3D;all|hosts|permits|locales&#x60; (default &#x60;all&#x60;, which returns &#x60;{ hosts, locales }&#x60;). Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Which settings slice to return. &#x60;all&#x60; returns &#x60;{ hosts, locales }&#x60;. (default to 'all')
    # @return [Array<(GetAirbnbListingSettings200Response, Integer, Hash)>] GetAirbnbListingSettings200Response data, response status code and response headers
    def get_airbnb_listing_settings_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_settings ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_settings"
      end
      allowable_values = ["all", "hosts", "permits", "locales"]
      if @api_client.config.client_side_validation && opts[:'type'] && !allowable_values.include?(opts[:'type'])
        fail ArgumentError, "invalid value for \"type\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/settings'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbListingSettings200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb taxes
    # The listing's taxes — host-remitted pass-through taxes and the taxes Airbnb collects itself, each with `source` (`pass_through` | `airbnb_collected`) — the same section as `GET /v1/channels/vrbo/listings/{id}/taxes`, and the `taxes` of `GET …/pricing`. Read-only here: Airbnb's pass-through taxes are part of its pricing settings (`PUT …/pricing` `{ \"type\": \"standard\" }`). **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbListingTaxes200Response]
    def get_airbnb_listing_taxes(id, opts = {})
      data, _status_code, _headers = get_airbnb_listing_taxes_with_http_info(id, opts)
      data
    end

    # Get Airbnb taxes
    # The listing&#39;s taxes — host-remitted pass-through taxes and the taxes Airbnb collects itself, each with &#x60;source&#x60; (&#x60;pass_through&#x60; | &#x60;airbnb_collected&#x60;) — the same section as &#x60;GET /v1/channels/vrbo/listings/{id}/taxes&#x60;, and the &#x60;taxes&#x60; of &#x60;GET …/pricing&#x60;. Read-only here: Airbnb&#39;s pass-through taxes are part of its pricing settings (&#x60;PUT …/pricing&#x60; &#x60;{ \&quot;type\&quot;: \&quot;standard\&quot; }&#x60;). **Repull&#39;s stored copy**, like every Airbnb read: check &#x60;dataFreshness&#x60; before treating a value as current. &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; refreshes it from Airbnb.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbListingTaxes200Response, Integer, Hash)>] GetAirbnbListingTaxes200Response data, response status code and response headers
    def get_airbnb_listing_taxes_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_listing_taxes ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_listing_taxes"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/taxes'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbListingTaxes200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_listing_taxes",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_listing_taxes\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get the Airbnb location
    # The listing's address, map pin, directions and whether guests see the exact location — the same section as `GET /v1/channels/vrbo/listings/{id}/location`. Read-only: Airbnb changes a listed address only in its own flow in the host app (`addressEditable: false`). **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.  **Grouped listings:** when Airbnb has grouped the listing into a property (`airbnbPropertyId`), the fields the property owns are read live from it and named in `propertyFields`.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbLocation200Response]
    def get_airbnb_location(id, opts = {})
      data, _status_code, _headers = get_airbnb_location_with_http_info(id, opts)
      data
    end

    # Get the Airbnb location
    # The listing&#39;s address, map pin, directions and whether guests see the exact location — the same section as &#x60;GET /v1/channels/vrbo/listings/{id}/location&#x60;. Read-only: Airbnb changes a listed address only in its own flow in the host app (&#x60;addressEditable: false&#x60;). **Repull&#39;s stored copy**, like every Airbnb read: check &#x60;dataFreshness&#x60; before treating a value as current. &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; refreshes it from Airbnb.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.  **Grouped listings:** when Airbnb has grouped the listing into a property (&#x60;airbnbPropertyId&#x60;), the fields the property owns are read live from it and named in &#x60;propertyFields&#x60;.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbLocation200Response, Integer, Hash)>] GetAirbnbLocation200Response data, response status code and response headers
    def get_airbnb_location_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_location ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_location"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/location'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbLocation200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_location",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_location\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb special offer
    # Read a pre-approval or special offer from Airbnb by its Airbnb id. **Live read** — calls Airbnb upstream. Pass the id as `?offerId=`. The Repull-id equivalent is `GET /v1/conversations/{id}/special-offers/{offerId}`, which also confirms the offer belongs to that conversation.
    # @param offer_id [String] Airbnb special-offer id (the &#x60;id&#x60; Airbnb returned when the offer was created).
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbOffer200Response]
    def get_airbnb_offer(offer_id, opts = {})
      data, _status_code, _headers = get_airbnb_offer_with_http_info(offer_id, opts)
      data
    end

    # Get Airbnb special offer
    # Read a pre-approval or special offer from Airbnb by its Airbnb id. **Live read** — calls Airbnb upstream. Pass the id as &#x60;?offerId&#x3D;&#x60;. The Repull-id equivalent is &#x60;GET /v1/conversations/{id}/special-offers/{offerId}&#x60;, which also confirms the offer belongs to that conversation.
    # @param offer_id [String] Airbnb special-offer id (the &#x60;id&#x60; Airbnb returned when the offer was created).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbOffer200Response, Integer, Hash)>] GetAirbnbOffer200Response data, response status code and response headers
    def get_airbnb_offer_with_http_info(offer_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_offer ...'
      end
      # verify the required parameter 'offer_id' is set
      if @api_client.config.client_side_validation && offer_id.nil?
        fail ArgumentError, "Missing the required parameter 'offer_id' when calling AirbnbApi.get_airbnb_offer"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/offers'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'offerId'] = offer_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbOffer200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_offer",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_offer\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get an Airbnb multi-unit property
    # One Airbnb multi-unit property, read live from Airbnb: its rooms (with their Repull listing ids), `status`, the room limit (`unitLimit`, 30 or 5 for a French B&B) and `unitsUsed`, the settings every room shares (`attributes`), the shared texts (`descriptions`) and `spaces`. Photos: `GET /v1/channels/airbnb/properties/{id}/photos`.  A property is in this workspace when it was created here or when one of the workspace's listings is grouped into it; any other id is `404 not_found`.
    # @param id [String] The Airbnb property id (&#x60;propertyId&#x60; from &#x60;create-property&#x60;), or the hotel id &#x60;airbnb:&lt;propertyId&gt;&#x60; from &#x60;GET /v1/hotels&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbProperty200Response]
    def get_airbnb_property(id, opts = {})
      data, _status_code, _headers = get_airbnb_property_with_http_info(id, opts)
      data
    end

    # Get an Airbnb multi-unit property
    # One Airbnb multi-unit property, read live from Airbnb: its rooms (with their Repull listing ids), &#x60;status&#x60;, the room limit (&#x60;unitLimit&#x60;, 30 or 5 for a French B&amp;B) and &#x60;unitsUsed&#x60;, the settings every room shares (&#x60;attributes&#x60;), the shared texts (&#x60;descriptions&#x60;) and &#x60;spaces&#x60;. Photos: &#x60;GET /v1/channels/airbnb/properties/{id}/photos&#x60;.  A property is in this workspace when it was created here or when one of the workspace&#39;s listings is grouped into it; any other id is &#x60;404 not_found&#x60;.
    # @param id [String] The Airbnb property id (&#x60;propertyId&#x60; from &#x60;create-property&#x60;), or the hotel id &#x60;airbnb:&lt;propertyId&gt;&#x60; from &#x60;GET /v1/hotels&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbProperty200Response, Integer, Hash)>] GetAirbnbProperty200Response data, response status code and response headers
    def get_airbnb_property_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_property ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.get_airbnb_property"
      end
      pattern = Regexp.new(/^(airbnb:)?\d+$/)
      if @api_client.config.client_side_validation && id !~ pattern
        fail ArgumentError, "invalid value for 'id' when calling AirbnbApi.get_airbnb_property, must conform to the pattern #{pattern}."
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/properties/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbProperty200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_property",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_property\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb reservation
    # **Deprecated** — use `GET /v1/reservations/{code}?include=channel_data`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-reservations). It is removed only once no one calls it.  Fetch a single Airbnb reservation by Airbnb confirmation code (e.g. `HMABCDEF12`).  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param code [String] 
    # @param [Hash] opts the optional parameters
    # @return [AirbnbReservationDetailResponse]
    def get_airbnb_reservation(code, opts = {})
      data, _status_code, _headers = get_airbnb_reservation_with_http_info(code, opts)
      data
    end

    # Get Airbnb reservation
    # **Deprecated** — use &#x60;GET /v1/reservations/{code}?include&#x3D;channel_data&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-reservations). It is removed only once no one calls it.  Fetch a single Airbnb reservation by Airbnb confirmation code (e.g. &#x60;HMABCDEF12&#x60;).  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param code [String] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbReservationDetailResponse, Integer, Hash)>] AirbnbReservationDetailResponse data, response status code and response headers
    def get_airbnb_reservation_with_http_info(code, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_reservation ...'
      end
      # verify the required parameter 'code' is set
      if @api_client.config.client_side_validation && code.nil?
        fail ArgumentError, "Missing the required parameter 'code' when calling AirbnbApi.get_airbnb_reservation"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/reservations/{code}'.sub('{code}', CGI.escape(code.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbReservationDetailResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_reservation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_reservation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb thread
    # Fetch a single Airbnb message thread by its Airbnb thread id. **Pure DB read** from the local `message_threads` mirror, workspace-scoped. Returns `404 not_found` when no thread matches. For the messages within a thread use `GET /v1/channels/airbnb/messaging/{threadId}/messages`.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param thread_id [String] Airbnb thread id (matches the external thread id).
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbThread200Response]
    def get_airbnb_thread(thread_id, opts = {})
      data, _status_code, _headers = get_airbnb_thread_with_http_info(thread_id, opts)
      data
    end

    # Get Airbnb thread
    # Fetch a single Airbnb message thread by its Airbnb thread id. **Pure DB read** from the local &#x60;message_threads&#x60; mirror, workspace-scoped. Returns &#x60;404 not_found&#x60; when no thread matches. For the messages within a thread use &#x60;GET /v1/channels/airbnb/messaging/{threadId}/messages&#x60;.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param thread_id [String] Airbnb thread id (matches the external thread id).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbThread200Response, Integer, Hash)>] GetAirbnbThread200Response data, response status code and response headers
    def get_airbnb_thread_with_http_info(thread_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.get_airbnb_thread ...'
      end
      # verify the required parameter 'thread_id' is set
      if @api_client.config.client_side_validation && thread_id.nil?
        fail ArgumentError, "Missing the required parameter 'thread_id' when calling AirbnbApi.get_airbnb_thread"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/messaging/{threadId}'.sub('{threadId}', CGI.escape(thread_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbThread200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.get_airbnb_thread",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#get_airbnb_thread\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb alterations
    # List reservation alteration requests for Airbnb reservations in this workspace. **Pure DB read** from the local `reservation_alterations` mirror — never calls Airbnb upstream — scoped to your workspace via the reservations join.  Default returns only pending alterations; pass `?type=all` for the full history. Filter to a single reservation with `?reservation_code=<confirmation code>`. Every response carries the `dataFreshness` envelope.  Each row carries the proposed change in its `new*` fields. A **listing transfer** shows up as `newListingId` (Repull listing id) and `newAirbnbListingId` (Airbnb's own id); both are `null` when the alteration does not move the reservation.  Alterations of reservations on inactive listings are left out. Filtering by a reservation on an inactive listing (`reservation_code`) returns `403 listing_inactive`.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [String] :type Scope: &#x60;pending&#x60; (default) returns only alterations awaiting a decision; &#x60;all&#x60; returns every alteration. (default to 'pending')
    # @option opts [String] :reservation_code Airbnb confirmation code — restricts results to a single reservation. Returns an empty array when no reservation matches within your workspace.
    # @return [ListAirbnbAlterations200Response]
    def list_airbnb_alterations(opts = {})
      data, _status_code, _headers = list_airbnb_alterations_with_http_info(opts)
      data
    end

    # List Airbnb alterations
    # List reservation alteration requests for Airbnb reservations in this workspace. **Pure DB read** from the local &#x60;reservation_alterations&#x60; mirror — never calls Airbnb upstream — scoped to your workspace via the reservations join.  Default returns only pending alterations; pass &#x60;?type&#x3D;all&#x60; for the full history. Filter to a single reservation with &#x60;?reservation_code&#x3D;&lt;confirmation code&gt;&#x60;. Every response carries the &#x60;dataFreshness&#x60; envelope.  Each row carries the proposed change in its &#x60;new*&#x60; fields. A **listing transfer** shows up as &#x60;newListingId&#x60; (Repull listing id) and &#x60;newAirbnbListingId&#x60; (Airbnb&#39;s own id); both are &#x60;null&#x60; when the alteration does not move the reservation.  Alterations of reservations on inactive listings are left out. Filtering by a reservation on an inactive listing (&#x60;reservation_code&#x60;) returns &#x60;403 listing_inactive&#x60;.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account&#39;s rows; pass &#x60;?account_id&#x3D;&lt;airbnb host id&gt;&#x60; to scope to one. Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, and &#x60;dataFreshness.accounts[]&#x60; reports each account&#39;s freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [String] :type Scope: &#x60;pending&#x60; (default) returns only alterations awaiting a decision; &#x60;all&#x60; returns every alteration. (default to 'pending')
    # @option opts [String] :reservation_code Airbnb confirmation code — restricts results to a single reservation. Returns an empty array when no reservation matches within your workspace.
    # @return [Array<(ListAirbnbAlterations200Response, Integer, Hash)>] ListAirbnbAlterations200Response data, response status code and response headers
    def list_airbnb_alterations_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_alterations ...'
      end
      allowable_values = ["pending", "all"]
      if @api_client.config.client_side_validation && opts[:'type'] && !allowable_values.include?(opts[:'type'])
        fail ArgumentError, "invalid value for \"type\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/alterations'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account_id'] = opts[:'account_id'] if !opts[:'account_id'].nil?
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?
      query_params[:'reservation_code'] = opts[:'reservation_code'] if !opts[:'reservation_code'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListAirbnbAlterations200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_alterations",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_alterations\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb amenities
    # List an Airbnb listing's amenities. **Pure DB read** from the local `listings_airbnb_amenities` cache — never calls Airbnb upstream. The response splits amenities into `amenities` (regular) and `accessibility_amenities` (step-free access, wide doorways, grab rails, disabled parking, wheelchair, accessible-height fixtures, hoists, etc). Both are arrays (`[]` when none). Consult `dataFreshness` to disambiguate \"never synced\" from \"fresh and genuinely empty\". Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [ListAirbnbListingAmenities200Response]
    def list_airbnb_listing_amenities(id, opts = {})
      data, _status_code, _headers = list_airbnb_listing_amenities_with_http_info(id, opts)
      data
    end

    # List Airbnb amenities
    # List an Airbnb listing&#39;s amenities. **Pure DB read** from the local &#x60;listings_airbnb_amenities&#x60; cache — never calls Airbnb upstream. The response splits amenities into &#x60;amenities&#x60; (regular) and &#x60;accessibility_amenities&#x60; (step-free access, wide doorways, grab rails, disabled parking, wheelchair, accessible-height fixtures, hoists, etc). Both are arrays (&#x60;[]&#x60; when none). Consult &#x60;dataFreshness&#x60; to disambiguate \&quot;never synced\&quot; from \&quot;fresh and genuinely empty\&quot;. Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListAirbnbListingAmenities200Response, Integer, Hash)>] ListAirbnbListingAmenities200Response data, response status code and response headers
    def list_airbnb_listing_amenities_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_listing_amenities ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.list_airbnb_listing_amenities"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/amenities'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListAirbnbListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_listing_amenities",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_listing_amenities\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb descriptions
    # List an Airbnb listing's per-locale content (name, summary, house rules, etc). **Pure DB read** from `listings_airbnb_descriptions`. Filter to one locale with `?locale=en` (the legacy `?country=` param is accepted as a soft alias). Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :locale Filter to a single locale (prefix match, case-insensitive).
    # @option opts [String] :country Legacy alias for &#x60;locale&#x60;. Prefer &#x60;locale&#x60;.
    # @return [GetAirbnbCheckinGuide200Response]
    def list_airbnb_listing_descriptions(id, opts = {})
      data, _status_code, _headers = list_airbnb_listing_descriptions_with_http_info(id, opts)
      data
    end

    # List Airbnb descriptions
    # List an Airbnb listing&#39;s per-locale content (name, summary, house rules, etc). **Pure DB read** from &#x60;listings_airbnb_descriptions&#x60;. Filter to one locale with &#x60;?locale&#x3D;en&#x60; (the legacy &#x60;?country&#x3D;&#x60; param is accepted as a soft alias). Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :locale Filter to a single locale (prefix match, case-insensitive).
    # @option opts [String] :country Legacy alias for &#x60;locale&#x60;. Prefer &#x60;locale&#x60;.
    # @return [Array<(GetAirbnbCheckinGuide200Response, Integer, Hash)>] GetAirbnbCheckinGuide200Response data, response status code and response headers
    def list_airbnb_listing_descriptions_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_listing_descriptions ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.list_airbnb_listing_descriptions"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/descriptions'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'locale'] = opts[:'locale'] if !opts[:'locale'].nil?
      query_params[:'country'] = opts[:'country'] if !opts[:'country'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbCheckinGuide200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_listing_descriptions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_listing_descriptions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb permits and licences
    # The regulatory permits, licences and registration numbers attached to an Airbnb listing.  **DB-only by default.** `?source=cache` (the default) returns the permits as last mirrored by the sync worker — regulatory body, regulation type, status, permit number — with no upstream call.  **`?source=live` also returns the QUESTIONS.** The mirror stores the RESULT of a permit, not what Airbnb asks for it, so a caller that is about to write needs `?source=live` once: it returns each permit's `flows[]` with the `answer_key`, `type` and `choices` of every question, and the answers already on file. Airbnb refuses an `answer_key` it did not ask for on this listing, so this is not optional guesswork you can skip.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :source &#x60;cache&#x60; (default) reads the local mirror only. &#x60;live&#x60; additionally asks Airbnb for the permit questions. (default to 'cache')
    # @return [ListAirbnbListingPermits200Response]
    def list_airbnb_listing_permits(id, opts = {})
      data, _status_code, _headers = list_airbnb_listing_permits_with_http_info(id, opts)
      data
    end

    # List Airbnb permits and licences
    # The regulatory permits, licences and registration numbers attached to an Airbnb listing.  **DB-only by default.** &#x60;?source&#x3D;cache&#x60; (the default) returns the permits as last mirrored by the sync worker — regulatory body, regulation type, status, permit number — with no upstream call.  **&#x60;?source&#x3D;live&#x60; also returns the QUESTIONS.** The mirror stores the RESULT of a permit, not what Airbnb asks for it, so a caller that is about to write needs &#x60;?source&#x3D;live&#x60; once: it returns each permit&#39;s &#x60;flows[]&#x60; with the &#x60;answer_key&#x60;, &#x60;type&#x60; and &#x60;choices&#x60; of every question, and the answers already on file. Airbnb refuses an &#x60;answer_key&#x60; it did not ask for on this listing, so this is not optional guesswork you can skip.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :source &#x60;cache&#x60; (default) reads the local mirror only. &#x60;live&#x60; additionally asks Airbnb for the permit questions. (default to 'cache')
    # @return [Array<(ListAirbnbListingPermits200Response, Integer, Hash)>] ListAirbnbListingPermits200Response data, response status code and response headers
    def list_airbnb_listing_permits_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_listing_permits ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.list_airbnb_listing_permits"
      end
      allowable_values = ["cache", "live"]
      if @api_client.config.client_side_validation && opts[:'source'] && !allowable_values.include?(opts[:'source'])
        fail ArgumentError, "invalid value for \"source\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/permits'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'source'] = opts[:'source'] if !opts[:'source'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListAirbnbListingPermits200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_listing_permits",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_listing_permits\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb photos
    # List photos attached to an Airbnb listing in display order. Returns the public CDN URL plus Airbnb-side metadata (id, caption, room).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def list_airbnb_listing_photos(id, opts = {})
      list_airbnb_listing_photos_with_http_info(id, opts)
      nil
    end

    # List Airbnb photos
    # List photos attached to an Airbnb listing in display order. Returns the public CDN URL plus Airbnb-side metadata (id, caption, room).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def list_airbnb_listing_photos_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.list_airbnb_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb rooms
    # List the rooms configured on an Airbnb listing, in Airbnb's order and numbered within each room type (`roomNumber`), each with its sleeping arrangement in `beds`, its accessibility features in `roomAccessibilityFeatures` (as Airbnb returns them) and the fixtures written through Repull in `roomAmenities` (Airbnb does not return fixtures on its rooms read). Only the rooms of the Airbnb listing the connection is live on are returned. Bathrooms come as `full_bathroom` or `half_bathroom`, the outside of the home as `exterior`. **Pure DB read** of Repull's copy. Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [ListAirbnbListingRooms200Response]
    def list_airbnb_listing_rooms(id, opts = {})
      data, _status_code, _headers = list_airbnb_listing_rooms_with_http_info(id, opts)
      data
    end

    # List Airbnb rooms
    # List the rooms configured on an Airbnb listing, in Airbnb&#39;s order and numbered within each room type (&#x60;roomNumber&#x60;), each with its sleeping arrangement in &#x60;beds&#x60;, its accessibility features in &#x60;roomAccessibilityFeatures&#x60; (as Airbnb returns them) and the fixtures written through Repull in &#x60;roomAmenities&#x60; (Airbnb does not return fixtures on its rooms read). Only the rooms of the Airbnb listing the connection is live on are returned. Bathrooms come as &#x60;full_bathroom&#x60; or &#x60;half_bathroom&#x60;, the outside of the home as &#x60;exterior&#x60;. **Pure DB read** of Repull&#39;s copy. Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListAirbnbListingRooms200Response, Integer, Hash)>] ListAirbnbListingRooms200Response data, response status code and response headers
    def list_airbnb_listing_rooms_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_listing_rooms ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.list_airbnb_listing_rooms"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListAirbnbListingRooms200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_listing_rooms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_listing_rooms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List guest-safety disclosures
    # What a guest is told about the property before they book — exterior security cameras, a decibel noise monitor, pets on the property, stairs, a pool with no fence, weapons, shared spaces, limited parking. Airbnb calls them `listing_expectations_for_guests` and shows them at booking time.  **Pure DB read** from the local mirror. EVERY supported disclosure type is returned, including the ones this listing has not declared (`value: false`), so \"does this property have cameras?\" has an answer rather than a missing key — `declared` tells you whether Airbnb holds an explicit answer. Types Airbnb returns that are not in the documented set are passed through rather than dropped.  Where a listing is connected to several Airbnb listings, a disclosure declared on any of them is reported as true of the property.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [ListAirbnbListingSafetyDisclosures200Response]
    def list_airbnb_listing_safety_disclosures(id, opts = {})
      data, _status_code, _headers = list_airbnb_listing_safety_disclosures_with_http_info(id, opts)
      data
    end

    # List guest-safety disclosures
    # What a guest is told about the property before they book — exterior security cameras, a decibel noise monitor, pets on the property, stairs, a pool with no fence, weapons, shared spaces, limited parking. Airbnb calls them &#x60;listing_expectations_for_guests&#x60; and shows them at booking time.  **Pure DB read** from the local mirror. EVERY supported disclosure type is returned, including the ones this listing has not declared (&#x60;value: false&#x60;), so \&quot;does this property have cameras?\&quot; has an answer rather than a missing key — &#x60;declared&#x60; tells you whether Airbnb holds an explicit answer. Types Airbnb returns that are not in the documented set are passed through rather than dropped.  Where a listing is connected to several Airbnb listings, a disclosure declared on any of them is reported as true of the property.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListAirbnbListingSafetyDisclosures200Response, Integer, Hash)>] ListAirbnbListingSafetyDisclosures200Response data, response status code and response headers
    def list_airbnb_listing_safety_disclosures_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_listing_safety_disclosures ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.list_airbnb_listing_safety_disclosures"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/safety-disclosures'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListAirbnbListingSafetyDisclosures200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_listing_safety_disclosures",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_listing_safety_disclosures\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb listings
    # List every Airbnb listing this workspace has access to via the connected Airbnb account. **Pure DB read — never calls Airbnb upstream.** The connect flow is what populates the local cache; the API serves what's already there. Customers with a disconnected host still see their last-synced data, with the top-level `dataFreshness` envelope flagging the staleness and pointing at the reconnect URL.  Pass `?include=amenities` to enrich each connection with its locally-cached amenity set. Returns `null` per connection when the cache is empty.  Pass `?include=thumbnail` to add `thumbnailUrl` to each listing — one extra column on the query that already runs, so a selection screen renders from a single request instead of one call per listing. `null` when the listing has no thumbnail stored. Combine comma-separated, e.g. `?include=amenities,thumbnail`.  **Can this listing be written to?** Every connection carries `syncCategory` — Airbnb's own per-listing API sync decision (`sync_all`, `sync_rates_and_availability`, or `none`) — and `writable`, which is `false` exactly when that category is `none`. Airbnb authorises sync one listing at a time, so a connected account can still hold listings Airbnb refuses every write to; a write to one of those returns `403 listing_not_api_connected` before anything is sent, until Repull switches the listing on: reconnect the account with Full access (the import that follows switches every listing on), or use the `relist` action on `POST /v1/channels/airbnb/listings/{id}` for one listing. There is no setting for it in Airbnb. Check `writable` here before a portfolio-wide push instead of discovering it one 403 at a time.  Inactive listings are left out unless `?status=inactive|all` asks for them; they then come back with identity fields only — `listingId`, `name`, `city`, `status`, `inactiveReason` (`plan_limit`, `unlisted_on_airbnb` or `deactivated`) and each connection's ids and account — so you can show the user what to activate. They keep syncing and are complete again once activated.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :status &#x60;active&#x60; (default) leaves inactive listings out. &#x60;inactive&#x60; returns only them and &#x60;all&#x60; returns both. An inactive listing comes back with identity fields only (ids, &#x60;name&#x60;, &#x60;city&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60;, its account), which is enough to show what can be activated. Every row carries &#x60;status&#x60;. (default to 'active')
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [String] :include Comma-separated expansions. Currently supported: &#x60;amenities&#x60; (adds &#x60;amenities&#x60; and &#x60;accessibility_amenities&#x60; arrays to each connection, sourced from the local &#x60;listings_airbnb_amenities&#x60; cache) and &#x60;thumbnail&#x60; (adds &#x60;thumbnailUrl&#x60; to each listing). Unknown values return 422 with a &#x60;valid_values&#x60; envelope.
    # @return [AirbnbListingListResponse]
    def list_airbnb_listings(opts = {})
      data, _status_code, _headers = list_airbnb_listings_with_http_info(opts)
      data
    end

    # List Airbnb listings
    # List every Airbnb listing this workspace has access to via the connected Airbnb account. **Pure DB read — never calls Airbnb upstream.** The connect flow is what populates the local cache; the API serves what&#39;s already there. Customers with a disconnected host still see their last-synced data, with the top-level &#x60;dataFreshness&#x60; envelope flagging the staleness and pointing at the reconnect URL.  Pass &#x60;?include&#x3D;amenities&#x60; to enrich each connection with its locally-cached amenity set. Returns &#x60;null&#x60; per connection when the cache is empty.  Pass &#x60;?include&#x3D;thumbnail&#x60; to add &#x60;thumbnailUrl&#x60; to each listing — one extra column on the query that already runs, so a selection screen renders from a single request instead of one call per listing. &#x60;null&#x60; when the listing has no thumbnail stored. Combine comma-separated, e.g. &#x60;?include&#x3D;amenities,thumbnail&#x60;.  **Can this listing be written to?** Every connection carries &#x60;syncCategory&#x60; — Airbnb&#39;s own per-listing API sync decision (&#x60;sync_all&#x60;, &#x60;sync_rates_and_availability&#x60;, or &#x60;none&#x60;) — and &#x60;writable&#x60;, which is &#x60;false&#x60; exactly when that category is &#x60;none&#x60;. Airbnb authorises sync one listing at a time, so a connected account can still hold listings Airbnb refuses every write to; a write to one of those returns &#x60;403 listing_not_api_connected&#x60; before anything is sent, until Repull switches the listing on: reconnect the account with Full access (the import that follows switches every listing on), or use the &#x60;relist&#x60; action on &#x60;POST /v1/channels/airbnb/listings/{id}&#x60; for one listing. There is no setting for it in Airbnb. Check &#x60;writable&#x60; here before a portfolio-wide push instead of discovering it one 403 at a time.  Inactive listings are left out unless &#x60;?status&#x3D;inactive|all&#x60; asks for them; they then come back with identity fields only — &#x60;listingId&#x60;, &#x60;name&#x60;, &#x60;city&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60; (&#x60;plan_limit&#x60;, &#x60;unlisted_on_airbnb&#x60; or &#x60;deactivated&#x60;) and each connection&#39;s ids and account — so you can show the user what to activate. They keep syncing and are complete again once activated.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account&#39;s rows; pass &#x60;?account_id&#x3D;&lt;airbnb host id&gt;&#x60; to scope to one. Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, and &#x60;dataFreshness.accounts[]&#x60; reports each account&#39;s freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :status &#x60;active&#x60; (default) leaves inactive listings out. &#x60;inactive&#x60; returns only them and &#x60;all&#x60; returns both. An inactive listing comes back with identity fields only (ids, &#x60;name&#x60;, &#x60;city&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60;, its account), which is enough to show what can be activated. Every row carries &#x60;status&#x60;. (default to 'active')
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [String] :include Comma-separated expansions. Currently supported: &#x60;amenities&#x60; (adds &#x60;amenities&#x60; and &#x60;accessibility_amenities&#x60; arrays to each connection, sourced from the local &#x60;listings_airbnb_amenities&#x60; cache) and &#x60;thumbnail&#x60; (adds &#x60;thumbnailUrl&#x60; to each listing). Unknown values return 422 with a &#x60;valid_values&#x60; envelope.
    # @return [Array<(AirbnbListingListResponse, Integer, Hash)>] AirbnbListingListResponse data, response status code and response headers
    def list_airbnb_listings_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_listings ...'
      end
      allowable_values = ["active", "inactive", "all"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'account_id'] = opts[:'account_id'] if !opts[:'account_id'].nil?
      query_params[:'include'] = opts[:'include'] if !opts[:'include'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbListingListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_listings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_listings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Optimize for Airbnb opportunities across the workspace
    # Every listing with Optimize for Airbnb opportunities Airbnb still offers (withdrawn ones are left out), with each opportunity's state and latest decision, plus `feature`: how many of the workspace's Airbnb accounts Airbnb has switched the feature on for. Inactive listings are left out.  Opt several in or out at once with `POST /v1/channels/airbnb/optimize/bulk`. Airbnb's demand insight is not a guarantee of bookings.  Guide: https://repull.dev/docs/channels/airbnb-optimize
    # @param [Hash] opts the optional parameters
    # @option opts [String] :state Only opportunities in this state; listings left with none are left out.
    # @option opts [Integer] :listing_id Only this listing.
    # @option opts [Integer] :limit Listings per page. (default to 50)
    # @option opts [String] :cursor &#x60;pagination.nextCursor&#x60; from the previous page.
    # @option opts [Integer] :offset Alternative to &#x60;cursor&#x60;: listings to skip.
    # @option opts [Boolean] :include_total Include &#x60;pagination.total&#x60;. (default to true)
    # @return [AirbnbOptimizeWorkspaceResponse]
    def list_airbnb_optimize_opportunities(opts = {})
      data, _status_code, _headers = list_airbnb_optimize_opportunities_with_http_info(opts)
      data
    end

    # List Optimize for Airbnb opportunities across the workspace
    # Every listing with Optimize for Airbnb opportunities Airbnb still offers (withdrawn ones are left out), with each opportunity&#39;s state and latest decision, plus &#x60;feature&#x60;: how many of the workspace&#39;s Airbnb accounts Airbnb has switched the feature on for. Inactive listings are left out.  Opt several in or out at once with &#x60;POST /v1/channels/airbnb/optimize/bulk&#x60;. Airbnb&#39;s demand insight is not a guarantee of bookings.  Guide: https://repull.dev/docs/channels/airbnb-optimize
    # @param [Hash] opts the optional parameters
    # @option opts [String] :state Only opportunities in this state; listings left with none are left out.
    # @option opts [Integer] :listing_id Only this listing.
    # @option opts [Integer] :limit Listings per page. (default to 50)
    # @option opts [String] :cursor &#x60;pagination.nextCursor&#x60; from the previous page.
    # @option opts [Integer] :offset Alternative to &#x60;cursor&#x60;: listings to skip.
    # @option opts [Boolean] :include_total Include &#x60;pagination.total&#x60;. (default to true)
    # @return [Array<(AirbnbOptimizeWorkspaceResponse, Integer, Hash)>] AirbnbOptimizeWorkspaceResponse data, response status code and response headers
    def list_airbnb_optimize_opportunities_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_optimize_opportunities ...'
      end
      allowable_values = ["open", "opted_in", "opted_out", "expired"]
      if @api_client.config.client_side_validation && opts[:'state'] && !allowable_values.include?(opts[:'state'])
        fail ArgumentError, "invalid value for \"state\", must be one of #{allowable_values}"
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 100
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling AirbnbApi.list_airbnb_optimize_opportunities, must be smaller than or equal to 100.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] < 0
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling AirbnbApi.list_airbnb_optimize_opportunities, must be greater than or equal to 0.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/optimize'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'state'] = opts[:'state'] if !opts[:'state'].nil?
      query_params[:'listing_id'] = opts[:'listing_id'] if !opts[:'listing_id'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
      query_params[:'offset'] = opts[:'offset'] if !opts[:'offset'].nil?
      query_params[:'include_total'] = opts[:'include_total'] if !opts[:'include_total'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbOptimizeWorkspaceResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_optimize_opportunities",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_optimize_opportunities\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List an Airbnb property's photos
    # The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (`/v1/channels/airbnb/listings/{id}/photos`), and a room needs its own photos even when the property has a full set. The `overview` collection comes first; its first photo is the property's cover.
    # @param id [String] The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [ListAirbnbPropertyPhotos200Response]
    def list_airbnb_property_photos(id, opts = {})
      data, _status_code, _headers = list_airbnb_property_photos_with_http_info(id, opts)
      data
    end

    # List an Airbnb property&#39;s photos
    # The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (&#x60;/v1/channels/airbnb/listings/{id}/photos&#x60;), and a room needs its own photos even when the property has a full set. The &#x60;overview&#x60; collection comes first; its first photo is the property&#39;s cover.
    # @param id [String] The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListAirbnbPropertyPhotos200Response, Integer, Hash)>] ListAirbnbPropertyPhotos200Response data, response status code and response headers
    def list_airbnb_property_photos_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_property_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.list_airbnb_property_photos"
      end
      pattern = Regexp.new(/^(airbnb:)?\d+$/)
      if @api_client.config.client_side_validation && id !~ pattern
        fail ArgumentError, "invalid value for 'id' when calling AirbnbApi.list_airbnb_property_photos, must conform to the pattern #{pattern}."
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/properties/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListAirbnbPropertyPhotos200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_property_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_property_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb reservations
    # **Deprecated** — use `GET /v1/reservations?platform=airbnb&include=channel_data (airbnb_listing_id, account, start_date / end_date, status)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-reservations). It is removed only once no one calls it.  Cursor-paginated list of reservations sourced directly from Airbnb. Use this when you need Airbnb-specific fields (guest payout split, cancellation policy snapshot) that the unified `/v1/reservations` endpoint flattens away.  Each row has the Airbnb `confirmationCode`, the `reservationId` of the same stay on `GET /v1/reservations/{id}`, the Repull `listingId` and Airbnb `airbnbListingId`, a normalised `status`, `checkIn`/`checkOut` dates, `totalPrice` + `currency` (what the guest paid) and `payout` + `payoutCurrency` (what the host receives). Airbnb's own record follows (`airbnbStatus`, `totalPaidAmount`, `expectedPayoutAmount`, …) for integrations already reading it.  **Real time.** Airbnb notifies Repull of every new booking, change and cancellation as it happens, on every access level (read-only included): it is here within seconds and fires `reservation.created` / `reservation.updated` / `reservation.cancelled` within about a minute. `dataFreshness.lastSyncedAt` is the last full re-read of the account, not the age of these rows.  Walk pages with `?cursor=<pagination.nextCursor>` until `pagination.hasMore` is `false`. The cursor is opaque — never construct or parse it client-side.  `?offset=` is also accepted as a first-class alias for shallow paging (0..10000) — see the `offset` parameter below. Mutually exclusive with `cursor`. Internally this walks upstream Airbnb cursor pages to skip rows, so deep offsets cost N/limit upstream round-trips; cursor remains the better choice for deep pagination.  When `status` is omitted, all statuses are returned (Airbnb defaults to `accepted` only on its own surface, but this endpoint normalises to \"all\"). Pass `?status=accepted` to scope.  Reservations on inactive listings are left out (counts and cursors included); they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (`listing_id`) returns `403 listing_inactive`.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [String] :cursor Opaque cursor returned by the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Integer] :limit Max items per page. Hard cap is 100. (default to 50)
    # @option opts [String] :listing_id Filter to one Airbnb listing id (numeric string).
    # @option opts [String] :status Filter by the normalised &#x60;status&#x60;. &#x60;completed&#x60; &#x3D; accepted and already checked out. Airbnb&#39;s raw values (&#x60;accept&#x60;, &#x60;cancelled_by_guest&#x60;, …) are accepted too. Omit to receive all statuses; an unknown value returns &#x60;400 invalid_params&#x60;.
    # @option opts [Date] :start_date ISO 8601 (YYYY-MM-DD) lower bound on Airbnb&#39;s date range filter.
    # @option opts [Date] :end_date ISO 8601 (YYYY-MM-DD) upper bound on Airbnb&#39;s date range filter.
    # @option opts [Boolean] :include_total Whether to include &#x60;pagination.total&#x60;. Always populated when Airbnb returns a total count (effectively always); accepted for shape symmetry with the rest of the API. (default to true)
    # @return [AirbnbReservationListResponse]
    def list_airbnb_reservations(opts = {})
      data, _status_code, _headers = list_airbnb_reservations_with_http_info(opts)
      data
    end

    # List Airbnb reservations
    # **Deprecated** — use &#x60;GET /v1/reservations?platform&#x3D;airbnb&amp;include&#x3D;channel_data (airbnb_listing_id, account, start_date / end_date, status)&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-reservations). It is removed only once no one calls it.  Cursor-paginated list of reservations sourced directly from Airbnb. Use this when you need Airbnb-specific fields (guest payout split, cancellation policy snapshot) that the unified &#x60;/v1/reservations&#x60; endpoint flattens away.  Each row has the Airbnb &#x60;confirmationCode&#x60;, the &#x60;reservationId&#x60; of the same stay on &#x60;GET /v1/reservations/{id}&#x60;, the Repull &#x60;listingId&#x60; and Airbnb &#x60;airbnbListingId&#x60;, a normalised &#x60;status&#x60;, &#x60;checkIn&#x60;/&#x60;checkOut&#x60; dates, &#x60;totalPrice&#x60; + &#x60;currency&#x60; (what the guest paid) and &#x60;payout&#x60; + &#x60;payoutCurrency&#x60; (what the host receives). Airbnb&#39;s own record follows (&#x60;airbnbStatus&#x60;, &#x60;totalPaidAmount&#x60;, &#x60;expectedPayoutAmount&#x60;, …) for integrations already reading it.  **Real time.** Airbnb notifies Repull of every new booking, change and cancellation as it happens, on every access level (read-only included): it is here within seconds and fires &#x60;reservation.created&#x60; / &#x60;reservation.updated&#x60; / &#x60;reservation.cancelled&#x60; within about a minute. &#x60;dataFreshness.lastSyncedAt&#x60; is the last full re-read of the account, not the age of these rows.  Walk pages with &#x60;?cursor&#x3D;&lt;pagination.nextCursor&gt;&#x60; until &#x60;pagination.hasMore&#x60; is &#x60;false&#x60;. The cursor is opaque — never construct or parse it client-side.  &#x60;?offset&#x3D;&#x60; is also accepted as a first-class alias for shallow paging (0..10000) — see the &#x60;offset&#x60; parameter below. Mutually exclusive with &#x60;cursor&#x60;. Internally this walks upstream Airbnb cursor pages to skip rows, so deep offsets cost N/limit upstream round-trips; cursor remains the better choice for deep pagination.  When &#x60;status&#x60; is omitted, all statuses are returned (Airbnb defaults to &#x60;accepted&#x60; only on its own surface, but this endpoint normalises to \&quot;all\&quot;). Pass &#x60;?status&#x3D;accepted&#x60; to scope.  Reservations on inactive listings are left out (counts and cursors included); they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (&#x60;listing_id&#x60;) returns &#x60;403 listing_inactive&#x60;.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account&#39;s rows; pass &#x60;?account_id&#x3D;&lt;airbnb host id&gt;&#x60; to scope to one. Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, and &#x60;dataFreshness.accounts[]&#x60; reports each account&#39;s freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [String] :cursor Opaque cursor returned by the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Integer] :limit Max items per page. Hard cap is 100. (default to 50)
    # @option opts [String] :listing_id Filter to one Airbnb listing id (numeric string).
    # @option opts [String] :status Filter by the normalised &#x60;status&#x60;. &#x60;completed&#x60; &#x3D; accepted and already checked out. Airbnb&#39;s raw values (&#x60;accept&#x60;, &#x60;cancelled_by_guest&#x60;, …) are accepted too. Omit to receive all statuses; an unknown value returns &#x60;400 invalid_params&#x60;.
    # @option opts [Date] :start_date ISO 8601 (YYYY-MM-DD) lower bound on Airbnb&#39;s date range filter.
    # @option opts [Date] :end_date ISO 8601 (YYYY-MM-DD) upper bound on Airbnb&#39;s date range filter.
    # @option opts [Boolean] :include_total Whether to include &#x60;pagination.total&#x60;. Always populated when Airbnb returns a total count (effectively always); accepted for shape symmetry with the rest of the API. (default to true)
    # @return [Array<(AirbnbReservationListResponse, Integer, Hash)>] AirbnbReservationListResponse data, response status code and response headers
    def list_airbnb_reservations_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_reservations ...'
      end
      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] > 10000
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling AirbnbApi.list_airbnb_reservations, must be smaller than or equal to 10000.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] < 0
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling AirbnbApi.list_airbnb_reservations, must be greater than or equal to 0.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 100
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling AirbnbApi.list_airbnb_reservations, must be smaller than or equal to 100.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling AirbnbApi.list_airbnb_reservations, must be greater than or equal to 1.'
      end

      allowable_values = ["pending", "accepted", "denied", "cancelled", "completed", "failed_verification", "request_voided", "expired", "error"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/reservations'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account_id'] = opts[:'account_id'] if !opts[:'account_id'].nil?
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
      query_params[:'offset'] = opts[:'offset'] if !opts[:'offset'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'listing_id'] = opts[:'listing_id'] if !opts[:'listing_id'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'start_date'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'end_date'] = opts[:'end_date'] if !opts[:'end_date'].nil?
      query_params[:'include_total'] = opts[:'include_total'] if !opts[:'include_total'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbReservationListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_reservations",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_reservations\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb reviews
    # List reviews left by guests on Airbnb listings in this workspace. Includes both reviews of the host and reviews of the guest (where the host has not yet submitted theirs).  Newest first, with reviews not yet submitted ahead of them. Walk pages with `?cursor=<pagination.nextCursor>` until `pagination.hasMore` is `false`; `pagination.total` is the number of reviews matching the filters. The cursor is opaque — never construct or parse it client-side.  Reviews of inactive listings are left out; they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (`listing_id`) returns `403 listing_inactive`.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [String] :cursor Opaque cursor returned by the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Integer] :limit Max items per page — max 200 per page. A larger value returns 200 per page; follow &#x60;pagination.nextCursor&#x60; for the rest. (default to 200)
    # @option opts [String] :listing_id Filter to one listing: its Airbnb listing id (&#x60;airbnbListingId&#x60; on each review) or its Repull listing id.
    # @return [AirbnbReviewListResponse]
    def list_airbnb_reviews(opts = {})
      data, _status_code, _headers = list_airbnb_reviews_with_http_info(opts)
      data
    end

    # List Airbnb reviews
    # List reviews left by guests on Airbnb listings in this workspace. Includes both reviews of the host and reviews of the guest (where the host has not yet submitted theirs).  Newest first, with reviews not yet submitted ahead of them. Walk pages with &#x60;?cursor&#x3D;&lt;pagination.nextCursor&gt;&#x60; until &#x60;pagination.hasMore&#x60; is &#x60;false&#x60;; &#x60;pagination.total&#x60; is the number of reviews matching the filters. The cursor is opaque — never construct or parse it client-side.  Reviews of inactive listings are left out; they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (&#x60;listing_id&#x60;) returns &#x60;403 listing_inactive&#x60;.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account&#39;s rows; pass &#x60;?account_id&#x3D;&lt;airbnb host id&gt;&#x60; to scope to one. Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, and &#x60;dataFreshness.accounts[]&#x60; reports each account&#39;s freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [String] :cursor Opaque cursor returned by the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Integer] :limit Max items per page — max 200 per page. A larger value returns 200 per page; follow &#x60;pagination.nextCursor&#x60; for the rest. (default to 200)
    # @option opts [String] :listing_id Filter to one listing: its Airbnb listing id (&#x60;airbnbListingId&#x60; on each review) or its Repull listing id.
    # @return [Array<(AirbnbReviewListResponse, Integer, Hash)>] AirbnbReviewListResponse data, response status code and response headers
    def list_airbnb_reviews_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_reviews ...'
      end
      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] > 10000
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling AirbnbApi.list_airbnb_reviews, must be smaller than or equal to 10000.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] < 0
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling AirbnbApi.list_airbnb_reviews, must be greater than or equal to 0.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling AirbnbApi.list_airbnb_reviews, must be greater than or equal to 1.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/reviews'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account_id'] = opts[:'account_id'] if !opts[:'account_id'].nil?
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
      query_params[:'offset'] = opts[:'offset'] if !opts[:'offset'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'listing_id'] = opts[:'listing_id'] if !opts[:'listing_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbReviewListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_reviews",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_reviews\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Airbnb messages
    # Messages stored for an Airbnb thread, as recorded rows (not the unified `Message` shape — use `GET /v1/conversations/{id}/messages` for that). By default returns 50 per page, newest first; walk older pages with `?cursor=` (the `pagination.nextCursor` of the previous page) until `pagination.hasMore` is `false`. `?all=true` returns up to 1000 rows oldest-first in one response, with no `pagination`.  Each row carries `attachments` — photos and other files on that message, inbound or outbound — in the same shape as the unified endpoint.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param thread_id [String] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :cursor &#x60;pagination.nextCursor&#x60; from the previous page.
    # @option opts [Boolean] :all &#x60;true&#x60; returns up to 1000 messages oldest-first in one response, without &#x60;pagination&#x60;.
    # @return [ListAirbnbThreadMessages200Response]
    def list_airbnb_thread_messages(thread_id, opts = {})
      data, _status_code, _headers = list_airbnb_thread_messages_with_http_info(thread_id, opts)
      data
    end

    # Get Airbnb messages
    # Messages stored for an Airbnb thread, as recorded rows (not the unified &#x60;Message&#x60; shape — use &#x60;GET /v1/conversations/{id}/messages&#x60; for that). By default returns 50 per page, newest first; walk older pages with &#x60;?cursor&#x3D;&#x60; (the &#x60;pagination.nextCursor&#x60; of the previous page) until &#x60;pagination.hasMore&#x60; is &#x60;false&#x60;. &#x60;?all&#x3D;true&#x60; returns up to 1000 rows oldest-first in one response, with no &#x60;pagination&#x60;.  Each row carries &#x60;attachments&#x60; — photos and other files on that message, inbound or outbound — in the same shape as the unified endpoint.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param thread_id [String] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :cursor &#x60;pagination.nextCursor&#x60; from the previous page.
    # @option opts [Boolean] :all &#x60;true&#x60; returns up to 1000 messages oldest-first in one response, without &#x60;pagination&#x60;.
    # @return [Array<(ListAirbnbThreadMessages200Response, Integer, Hash)>] ListAirbnbThreadMessages200Response data, response status code and response headers
    def list_airbnb_thread_messages_with_http_info(thread_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_thread_messages ...'
      end
      # verify the required parameter 'thread_id' is set
      if @api_client.config.client_side_validation && thread_id.nil?
        fail ArgumentError, "Missing the required parameter 'thread_id' when calling AirbnbApi.list_airbnb_thread_messages"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/messaging/{threadId}/messages'.sub('{threadId}', CGI.escape(thread_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
      query_params[:'all'] = opts[:'all'] if !opts[:'all'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListAirbnbThreadMessages200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_thread_messages",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_thread_messages\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb message threads
    # List Airbnb message threads (one per guest conversation), newest activity first (up to 200). Only Airbnb threads: conversations from other channels are on their own channel routes (`GET /v1/channels/vrbo/messaging`) or `GET /v1/conversations`.  Threads on inactive listings are left out; they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (`listing_id`) returns `403 listing_inactive`.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @return [AirbnbThreadListResponse]
    def list_airbnb_threads(opts = {})
      data, _status_code, _headers = list_airbnb_threads_with_http_info(opts)
      data
    end

    # List Airbnb message threads
    # List Airbnb message threads (one per guest conversation), newest activity first (up to 200). Only Airbnb threads: conversations from other channels are on their own channel routes (&#x60;GET /v1/channels/vrbo/messaging&#x60;) or &#x60;GET /v1/conversations&#x60;.  Threads on inactive listings are left out; they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (&#x60;listing_id&#x60;) returns &#x60;403 listing_inactive&#x60;.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account&#39;s rows; pass &#x60;?account_id&#x3D;&lt;airbnb host id&gt;&#x60; to scope to one. Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, and &#x60;dataFreshness.accounts[]&#x60; reports each account&#39;s freshness separately, so one disconnected host no longer marks the whole response stale.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @return [Array<(AirbnbThreadListResponse, Integer, Hash)>] AirbnbThreadListResponse data, response status code and response headers
    def list_airbnb_threads_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_threads ...'
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/messaging'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account_id'] = opts[:'account_id'] if !opts[:'account_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbThreadListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_threads",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_threads\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Airbnb transactions (settlement ledger)
    # **Deprecated** — use `GET /v1/transactions?platform=airbnb (account_id, start_date, end_date, status, type, payout_id, confirmation_code; Airbnb fields in `details.airbnb`)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-transactions). It is removed only once no one calls it.  The Airbnb settlement ledger for this workspace: every payout Airbnb sent to the host, each followed by the lines it paid — reservations and their installments, adjustments, resolution payouts and adjustments, cancellation fees. A payout's lines' signed `amount`s sum to its `payout.paidOutAmount` exactly, negative lines included (an adjustment offset against a later payout appears under that payout). Lines not paid out yet belong to no payout: `status: RELEASED` lines were released by Airbnb (their date has passed) and are waiting for a payout — a held payout, or one accumulating toward the host's payout threshold or schedule; `status: UPCOMING` lines are not released yet. When a line is paid it appears as `COMPLETED` under its payout and its unpaid line goes away.  **Ids are stable.** Airbnb sends no line id and no payout id on lines, so Repull derives them deterministically: a Payout row's id is Airbnb's payout id; a line's is `<payoutId>:<type>:<confirmationCode>:<n>`. The same line has the same id on every refresh and every page, so you can upsert on `transactionId`. A payout that nets to $0.00 has no Airbnb id; it gets a derived `Z-<date>-<hash>` id with `payout.payoutIdSynthetic: true`.  **Order:** newest first by the payout's date; each Payout row is followed by its lines in Airbnb's order (`payout.lineIndex`).  **Dates:** `start_date` / `end_date` match the payout's date for settled lines (a line can be dated the day before its payout, and is still returned with it) and the line's own date for UPCOMING lines.  **Pure DB read** — never calls Airbnb. Refresh with `POST` on this path. `dataFreshness` reports when each account's ledger was last refreshed.  Nothing about a listing that is inactive in Repull (not billed) is served — no lines, no counts, no totals: its lines are left out, paid or not; a payout whose lines are all on inactive listings is left out; a payout that also paid active listings shows only those lines, and its `amount` / `payout.paidOutAmount` are their sum, not the bank transfer. A line tied to no listing (an account-level adjustment) is served only when its account has an active listing; a line on an Airbnb listing not in Repull at all is served. Activate the listings to see each line. Lines Repull cannot match to a reservation keep `reservationId: null`.  **Not in Airbnb's transaction history** (listed in `unavailableFields`): taxes Airbnb collects and remits itself, and the guest-paid total (see the reservation's financial breakdown); pass-through occupancy tax paid to the host does appear, as its own `Pass Through Tot` lines, the original line a refund or reversal reverses (it names the stay and the resolution), and currency-conversion amounts (only the payout currency is reported).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [Date] :start_date Inclusive lower bound on the payout&#39;s date (the line&#39;s own date for unpaid &#x60;RELEASED&#x60; / &#x60;UPCOMING&#x60; lines). YYYY-MM-DD.
    # @option opts [Date] :end_date Inclusive upper bound, as &#x60;start_date&#x60;.
    # @option opts [String] :status &#x60;COMPLETED&#x60; (paid out), &#x60;RELEASED&#x60; (released by Airbnb, not paid out yet) or &#x60;UPCOMING&#x60; (not released yet).
    # @option opts [String] :type Airbnb&#39;s line type, exact match ignoring case — e.g. &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Adjustment&#x60;, &#x60;Resolution Payout&#x60;.
    # @option opts [String] :payout_id One payout: its Payout row and all its lines.
    # @option opts [String] :confirmation_code Every line for one reservation — each installment, adjustment and resolution.
    # @option opts [Integer] :limit Lines per page. Hard cap is 500. (default to 100)
    # @option opts [String] :cursor Opaque cursor returned by the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @return [ListAirbnbTransactions200Response]
    def list_airbnb_transactions(opts = {})
      data, _status_code, _headers = list_airbnb_transactions_with_http_info(opts)
      data
    end

    # List Airbnb transactions (settlement ledger)
    # **Deprecated** — use &#x60;GET /v1/transactions?platform&#x3D;airbnb (account_id, start_date, end_date, status, type, payout_id, confirmation_code; Airbnb fields in &#x60;details.airbnb&#x60;)&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-transactions). It is removed only once no one calls it.  The Airbnb settlement ledger for this workspace: every payout Airbnb sent to the host, each followed by the lines it paid — reservations and their installments, adjustments, resolution payouts and adjustments, cancellation fees. A payout&#39;s lines&#39; signed &#x60;amount&#x60;s sum to its &#x60;payout.paidOutAmount&#x60; exactly, negative lines included (an adjustment offset against a later payout appears under that payout). Lines not paid out yet belong to no payout: &#x60;status: RELEASED&#x60; lines were released by Airbnb (their date has passed) and are waiting for a payout — a held payout, or one accumulating toward the host&#39;s payout threshold or schedule; &#x60;status: UPCOMING&#x60; lines are not released yet. When a line is paid it appears as &#x60;COMPLETED&#x60; under its payout and its unpaid line goes away.  **Ids are stable.** Airbnb sends no line id and no payout id on lines, so Repull derives them deterministically: a Payout row&#39;s id is Airbnb&#39;s payout id; a line&#39;s is &#x60;&lt;payoutId&gt;:&lt;type&gt;:&lt;confirmationCode&gt;:&lt;n&gt;&#x60;. The same line has the same id on every refresh and every page, so you can upsert on &#x60;transactionId&#x60;. A payout that nets to $0.00 has no Airbnb id; it gets a derived &#x60;Z-&lt;date&gt;-&lt;hash&gt;&#x60; id with &#x60;payout.payoutIdSynthetic: true&#x60;.  **Order:** newest first by the payout&#39;s date; each Payout row is followed by its lines in Airbnb&#39;s order (&#x60;payout.lineIndex&#x60;).  **Dates:** &#x60;start_date&#x60; / &#x60;end_date&#x60; match the payout&#39;s date for settled lines (a line can be dated the day before its payout, and is still returned with it) and the line&#39;s own date for UPCOMING lines.  **Pure DB read** — never calls Airbnb. Refresh with &#x60;POST&#x60; on this path. &#x60;dataFreshness&#x60; reports when each account&#39;s ledger was last refreshed.  Nothing about a listing that is inactive in Repull (not billed) is served — no lines, no counts, no totals: its lines are left out, paid or not; a payout whose lines are all on inactive listings is left out; a payout that also paid active listings shows only those lines, and its &#x60;amount&#x60; / &#x60;payout.paidOutAmount&#x60; are their sum, not the bank transfer. A line tied to no listing (an account-level adjustment) is served only when its account has an active listing; a line on an Airbnb listing not in Repull at all is served. Activate the listings to see each line. Lines Repull cannot match to a reservation keep &#x60;reservationId: null&#x60;.  **Not in Airbnb&#39;s transaction history** (listed in &#x60;unavailableFields&#x60;): taxes Airbnb collects and remits itself, and the guest-paid total (see the reservation&#39;s financial breakdown); pass-through occupancy tax paid to the host does appear, as its own &#x60;Pass Through Tot&#x60; lines, the original line a refund or reversal reverses (it names the stay and the resolution), and currency-conversion amounts (only the payout currency is reported).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [Date] :start_date Inclusive lower bound on the payout&#39;s date (the line&#39;s own date for unpaid &#x60;RELEASED&#x60; / &#x60;UPCOMING&#x60; lines). YYYY-MM-DD.
    # @option opts [Date] :end_date Inclusive upper bound, as &#x60;start_date&#x60;.
    # @option opts [String] :status &#x60;COMPLETED&#x60; (paid out), &#x60;RELEASED&#x60; (released by Airbnb, not paid out yet) or &#x60;UPCOMING&#x60; (not released yet).
    # @option opts [String] :type Airbnb&#39;s line type, exact match ignoring case — e.g. &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Adjustment&#x60;, &#x60;Resolution Payout&#x60;.
    # @option opts [String] :payout_id One payout: its Payout row and all its lines.
    # @option opts [String] :confirmation_code Every line for one reservation — each installment, adjustment and resolution.
    # @option opts [Integer] :limit Lines per page. Hard cap is 500. (default to 100)
    # @option opts [String] :cursor Opaque cursor returned by the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @return [Array<(ListAirbnbTransactions200Response, Integer, Hash)>] ListAirbnbTransactions200Response data, response status code and response headers
    def list_airbnb_transactions_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.list_airbnb_transactions ...'
      end
      allowable_values = ["COMPLETED", "RELEASED", "UPCOMING"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 500
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling AirbnbApi.list_airbnb_transactions, must be smaller than or equal to 500.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling AirbnbApi.list_airbnb_transactions, must be greater than or equal to 1.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/transactions'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account_id'] = opts[:'account_id'] if !opts[:'account_id'].nil?
      query_params[:'start_date'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'end_date'] = opts[:'end_date'] if !opts[:'end_date'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?
      query_params[:'payout_id'] = opts[:'payout_id'] if !opts[:'payout_id'].nil?
      query_params[:'confirmation_code'] = opts[:'confirmation_code'] if !opts[:'confirmation_code'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListAirbnbTransactions200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.list_airbnb_transactions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#list_airbnb_transactions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Map an Airbnb listing to a Repull listing
    # Link an existing Airbnb listing to a canonical Repull listing/property. **API-key-scoped** (unlike the Booking room mapping, which is Connect-session-scoped).  Discover the `airbnbId` (+ `hostId`) via `GET /v1/channels/airbnb/listings`, then re-point it at the `listingId` of your choice — the dedup / consolidation case where the Airbnb sync auto-created its own listing but you want the inventory under an existing property.  Repoints both the Airbnb record and its platform link to the target listing in one transaction. Idempotent — re-mapping to the same listing is a 200 no-op (`alreadyMapped: true`). Scope is enforced against your workspace on both the target listing and the existing Airbnb record; a listing that already links a different Airbnb listing returns 409.  Returns `403 listing_inactive` when the target listing, or the listing the Airbnb listing is mapped to now, is inactive; nothing is changed.
    # @param map_airbnb_listing_request [MapAirbnbListingRequest] 
    # @param [Hash] opts the optional parameters
    # @return [MapAirbnbListingResponse]
    def map_airbnb_listing(map_airbnb_listing_request, opts = {})
      data, _status_code, _headers = map_airbnb_listing_with_http_info(map_airbnb_listing_request, opts)
      data
    end

    # Map an Airbnb listing to a Repull listing
    # Link an existing Airbnb listing to a canonical Repull listing/property. **API-key-scoped** (unlike the Booking room mapping, which is Connect-session-scoped).  Discover the &#x60;airbnbId&#x60; (+ &#x60;hostId&#x60;) via &#x60;GET /v1/channels/airbnb/listings&#x60;, then re-point it at the &#x60;listingId&#x60; of your choice — the dedup / consolidation case where the Airbnb sync auto-created its own listing but you want the inventory under an existing property.  Repoints both the Airbnb record and its platform link to the target listing in one transaction. Idempotent — re-mapping to the same listing is a 200 no-op (&#x60;alreadyMapped: true&#x60;). Scope is enforced against your workspace on both the target listing and the existing Airbnb record; a listing that already links a different Airbnb listing returns 409.  Returns &#x60;403 listing_inactive&#x60; when the target listing, or the listing the Airbnb listing is mapped to now, is inactive; nothing is changed.
    # @param map_airbnb_listing_request [MapAirbnbListingRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(MapAirbnbListingResponse, Integer, Hash)>] MapAirbnbListingResponse data, response status code and response headers
    def map_airbnb_listing_with_http_info(map_airbnb_listing_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.map_airbnb_listing ...'
      end
      # verify the required parameter 'map_airbnb_listing_request' is set
      if @api_client.config.client_side_validation && map_airbnb_listing_request.nil?
        fail ArgumentError, "Missing the required parameter 'map_airbnb_listing_request' when calling AirbnbApi.map_airbnb_listing"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/map'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(map_airbnb_listing_request)

      # return_type
      return_type = opts[:debug_return_type] || 'MapAirbnbListingResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.map_airbnb_listing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#map_airbnb_listing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Reorder the Airbnb photo tour
    # Set the order of a listing's photo tour in one call. **Write-side** — calls Airbnb upstream.  Send the photo ids in the order you want them shown, first photo first. Ids you leave out keep their current relative order behind the ones you list, so moving one photo to the front is `{\"photo_ids\": [\"<id>\"]}`. Positions are then written as a dense run starting at 1.  Airbnb has no bulk photo endpoint — order is one `sort_order` per photo — so this saves a loop of up to 200 requests against your rate limit and makes the partial-failure case reportable. How much is atomic:  - Everything is validated before anything is written. A duplicate id, an id that is not on this listing, an inactive listing or a missing connection all fail with **zero** upstream writes. - Only photos whose position actually changes are written; re-sending the order you already have writes nothing. - On the first upstream failure the run stops — nothing after it is attempted. The error carries `applied`, `failed_photo_id` and `not_attempted`, uses Airbnb's own status (`422` rejected / `403` reauth / `429` / `502`), and the operation is idempotent: re-send the identical body to finish the run. - Our stored copy records what actually landed, never the intent.  Validation is against our cached copy of the tour, so a listing whose photos have never synced returns `404` — use `PATCH /photos` (which needs no cache) until the first sync lands.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param reorder_airbnb_listing_photos_request [ReorderAirbnbListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ReorderAirbnbListingPhotos200Response]
    def reorder_airbnb_listing_photos(id, reorder_airbnb_listing_photos_request, opts = {})
      data, _status_code, _headers = reorder_airbnb_listing_photos_with_http_info(id, reorder_airbnb_listing_photos_request, opts)
      data
    end

    # Reorder the Airbnb photo tour
    # Set the order of a listing&#39;s photo tour in one call. **Write-side** — calls Airbnb upstream.  Send the photo ids in the order you want them shown, first photo first. Ids you leave out keep their current relative order behind the ones you list, so moving one photo to the front is &#x60;{\&quot;photo_ids\&quot;: [\&quot;&lt;id&gt;\&quot;]}&#x60;. Positions are then written as a dense run starting at 1.  Airbnb has no bulk photo endpoint — order is one &#x60;sort_order&#x60; per photo — so this saves a loop of up to 200 requests against your rate limit and makes the partial-failure case reportable. How much is atomic:  - Everything is validated before anything is written. A duplicate id, an id that is not on this listing, an inactive listing or a missing connection all fail with **zero** upstream writes. - Only photos whose position actually changes are written; re-sending the order you already have writes nothing. - On the first upstream failure the run stops — nothing after it is attempted. The error carries &#x60;applied&#x60;, &#x60;failed_photo_id&#x60; and &#x60;not_attempted&#x60;, uses Airbnb&#39;s own status (&#x60;422&#x60; rejected / &#x60;403&#x60; reauth / &#x60;429&#x60; / &#x60;502&#x60;), and the operation is idempotent: re-send the identical body to finish the run. - Our stored copy records what actually landed, never the intent.  Validation is against our cached copy of the tour, so a listing whose photos have never synced returns &#x60;404&#x60; — use &#x60;PATCH /photos&#x60; (which needs no cache) until the first sync lands.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param reorder_airbnb_listing_photos_request [ReorderAirbnbListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ReorderAirbnbListingPhotos200Response, Integer, Hash)>] ReorderAirbnbListingPhotos200Response data, response status code and response headers
    def reorder_airbnb_listing_photos_with_http_info(id, reorder_airbnb_listing_photos_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.reorder_airbnb_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.reorder_airbnb_listing_photos"
      end
      # verify the required parameter 'reorder_airbnb_listing_photos_request' is set
      if @api_client.config.client_side_validation && reorder_airbnb_listing_photos_request.nil?
        fail ArgumentError, "Missing the required parameter 'reorder_airbnb_listing_photos_request' when calling AirbnbApi.reorder_airbnb_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/photos/order'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(reorder_airbnb_listing_photos_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ReorderAirbnbListingPhotos200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.reorder_airbnb_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#reorder_airbnb_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Respond to Airbnb review
    # **Deprecated — use `POST /v1/reviews/{id}/reply`**, which replies to a review from any channel. This route keeps working unchanged.  Post a public host response to a guest review. Airbnb allows one response per review — repeated POSTs return 409. Response text is capped at 1000 characters.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb review id.
    # @param respond_airbnb_review_request [RespondAirbnbReviewRequest] 
    # @param [Hash] opts the optional parameters
    # @return [AirbnbReview]
    def respond_airbnb_review(id, respond_airbnb_review_request, opts = {})
      data, _status_code, _headers = respond_airbnb_review_with_http_info(id, respond_airbnb_review_request, opts)
      data
    end

    # Respond to Airbnb review
    # **Deprecated — use &#x60;POST /v1/reviews/{id}/reply&#x60;**, which replies to a review from any channel. This route keeps working unchanged.  Post a public host response to a guest review. Airbnb allows one response per review — repeated POSTs return 409. Response text is capped at 1000 characters.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Airbnb review id.
    # @param respond_airbnb_review_request [RespondAirbnbReviewRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbReview, Integer, Hash)>] AirbnbReview data, response status code and response headers
    def respond_airbnb_review_with_http_info(id, respond_airbnb_review_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.respond_airbnb_review ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.respond_airbnb_review"
      end
      # verify the required parameter 'respond_airbnb_review_request' is set
      if @api_client.config.client_side_validation && respond_airbnb_review_request.nil?
        fail ArgumentError, "Missing the required parameter 'respond_airbnb_review_request' when calling AirbnbApi.respond_airbnb_review"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/reviews/{id}/respond'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(respond_airbnb_review_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbReview'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.respond_airbnb_review",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#respond_airbnb_review\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Respond to / submit Airbnb review (legacy)
    # Legacy action-based shape. Body `{ action: \"respond\"|\"submit\", reviewId, response?, review? }`. Kept for backwards compatibility — prefer `POST /v1/reviews/{id}/guest-review` (review a guest) and `POST /v1/reviews/{id}/reply` (reply) for new integrations.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def respond_airbnb_review_legacy(opts = {})
      respond_airbnb_review_legacy_with_http_info(opts)
      nil
    end

    # Respond to / submit Airbnb review (legacy)
    # Legacy action-based shape. Body &#x60;{ action: \&quot;respond\&quot;|\&quot;submit\&quot;, reviewId, response?, review? }&#x60;. Kept for backwards compatibility — prefer &#x60;POST /v1/reviews/{id}/guest-review&#x60; (review a guest) and &#x60;POST /v1/reviews/{id}/reply&#x60; (reply) for new integrations.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def respond_airbnb_review_legacy_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.respond_airbnb_review_legacy ...'
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/reviews'

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.respond_airbnb_review_legacy",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#respond_airbnb_review_legacy\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Send Airbnb message
    # Send a message in an Airbnb thread as the host. Airbnb enforces content rules (no off-platform contact info, no external URLs) — violating messages are rejected upstream and surface as `422 airbnb_rejected` carrying Airbnb's own reason. Resending the same text is refused again; edit it first. `502 airbnb_error` is the other answer and means something else entirely: Airbnb did not complete the send, so retry it unchanged.  ### Sending a photo or video (`mediaUrl`)  Airbnb only accepts media uploaded to a signed URL it issues, one file per message and no text on the same message. With `mediaUrl`, Repull downloads the file (public `https://` only, 10 MB max), reads its real type from the bytes (JPEG, PNG, GIF, WebP — converted to JPEG — or MP4/QuickTime), uploads it to Airbnb and sends it; `message`, if given, follows as a separate message. This is the same flow as `POST /v1/conversations/{id}/messages` with `attachments` — prefer that endpoint, which also takes several files per request. The response is a `SendMessageResponse`, the send is recorded in the conversation, and failures are the 422 codes documented there (`attachment_type_not_supported`, `attachment_too_large`, `message_not_sent` for a pre-booking thread, …). The thread must already be synced to Repull (`GET /v1/conversations` lists them), otherwise `404`.  Text-only sends (no `mediaUrl`) go straight to Airbnb and return Airbnb's message object.  The `{threadId}` is the Airbnb thread id — the `externalThreadId` field on a unified `Conversation` (`GET /v1/conversations`).  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param thread_id [String] Airbnb thread id (the &#x60;externalThreadId&#x60; on a unified &#x60;Conversation&#x60;).
    # @param send_airbnb_message_request [SendAirbnbMessageRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SendAirbnbMessage201Response]
    def send_airbnb_message(thread_id, send_airbnb_message_request, opts = {})
      data, _status_code, _headers = send_airbnb_message_with_http_info(thread_id, send_airbnb_message_request, opts)
      data
    end

    # Send Airbnb message
    # Send a message in an Airbnb thread as the host. Airbnb enforces content rules (no off-platform contact info, no external URLs) — violating messages are rejected upstream and surface as &#x60;422 airbnb_rejected&#x60; carrying Airbnb&#39;s own reason. Resending the same text is refused again; edit it first. &#x60;502 airbnb_error&#x60; is the other answer and means something else entirely: Airbnb did not complete the send, so retry it unchanged.  ### Sending a photo or video (&#x60;mediaUrl&#x60;)  Airbnb only accepts media uploaded to a signed URL it issues, one file per message and no text on the same message. With &#x60;mediaUrl&#x60;, Repull downloads the file (public &#x60;https://&#x60; only, 10 MB max), reads its real type from the bytes (JPEG, PNG, GIF, WebP — converted to JPEG — or MP4/QuickTime), uploads it to Airbnb and sends it; &#x60;message&#x60;, if given, follows as a separate message. This is the same flow as &#x60;POST /v1/conversations/{id}/messages&#x60; with &#x60;attachments&#x60; — prefer that endpoint, which also takes several files per request. The response is a &#x60;SendMessageResponse&#x60;, the send is recorded in the conversation, and failures are the 422 codes documented there (&#x60;attachment_type_not_supported&#x60;, &#x60;attachment_too_large&#x60;, &#x60;message_not_sent&#x60; for a pre-booking thread, …). The thread must already be synced to Repull (&#x60;GET /v1/conversations&#x60; lists them), otherwise &#x60;404&#x60;.  Text-only sends (no &#x60;mediaUrl&#x60;) go straight to Airbnb and return Airbnb&#39;s message object.  The &#x60;{threadId}&#x60; is the Airbnb thread id — the &#x60;externalThreadId&#x60; field on a unified &#x60;Conversation&#x60; (&#x60;GET /v1/conversations&#x60;).  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param thread_id [String] Airbnb thread id (the &#x60;externalThreadId&#x60; on a unified &#x60;Conversation&#x60;).
    # @param send_airbnb_message_request [SendAirbnbMessageRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SendAirbnbMessage201Response, Integer, Hash)>] SendAirbnbMessage201Response data, response status code and response headers
    def send_airbnb_message_with_http_info(thread_id, send_airbnb_message_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.send_airbnb_message ...'
      end
      # verify the required parameter 'thread_id' is set
      if @api_client.config.client_side_validation && thread_id.nil?
        fail ArgumentError, "Missing the required parameter 'thread_id' when calling AirbnbApi.send_airbnb_message"
      end
      # verify the required parameter 'send_airbnb_message_request' is set
      if @api_client.config.client_side_validation && send_airbnb_message_request.nil?
        fail ArgumentError, "Missing the required parameter 'send_airbnb_message_request' when calling AirbnbApi.send_airbnb_message"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/messaging/{threadId}/messages'.sub('{threadId}', CGI.escape(thread_id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(send_airbnb_message_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SendAirbnbMessage201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.send_airbnb_message",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#send_airbnb_message\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set Airbnb listing contract reasons
    # Replace the reasons for the listing's contract (why the host needs guests to read it). Needs Full access. The first file's upload sets the reasons too; use this to change them later.  Guide: https://repull.dev/docs/channels/airbnb/contracts#reasons.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param set_airbnb_listing_contract_reasons_request [SetAirbnbListingContractReasonsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SetAirbnbListingContractReasons200Response]
    def set_airbnb_listing_contract_reasons(id, set_airbnb_listing_contract_reasons_request, opts = {})
      data, _status_code, _headers = set_airbnb_listing_contract_reasons_with_http_info(id, set_airbnb_listing_contract_reasons_request, opts)
      data
    end

    # Set Airbnb listing contract reasons
    # Replace the reasons for the listing&#39;s contract (why the host needs guests to read it). Needs Full access. The first file&#39;s upload sets the reasons too; use this to change them later.  Guide: https://repull.dev/docs/channels/airbnb/contracts#reasons.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param set_airbnb_listing_contract_reasons_request [SetAirbnbListingContractReasonsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SetAirbnbListingContractReasons200Response, Integer, Hash)>] SetAirbnbListingContractReasons200Response data, response status code and response headers
    def set_airbnb_listing_contract_reasons_with_http_info(id, set_airbnb_listing_contract_reasons_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.set_airbnb_listing_contract_reasons ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.set_airbnb_listing_contract_reasons"
      end
      # verify the required parameter 'set_airbnb_listing_contract_reasons_request' is set
      if @api_client.config.client_side_validation && set_airbnb_listing_contract_reasons_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_airbnb_listing_contract_reasons_request' when calling AirbnbApi.set_airbnb_listing_contract_reasons"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/contracts'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_airbnb_listing_contract_reasons_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SetAirbnbListingContractReasons200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.set_airbnb_listing_contract_reasons",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#set_airbnb_listing_contract_reasons\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the Airbnb cover photo
    # Choose which photo leads the listing. **Write-side** — calls Airbnb upstream.  Airbnb has no \"cover\" field: the cover is the first photo of the tour, so this is a position write. Usually it is a single upstream request — the chosen photo takes a position below the current first one and nothing else moves. When the tour already starts at position 1 and there is no room below it, the tour is renumbered instead, one request per photo whose position actually changes, with the same stop-at-first-failure reporting as `PUT /photos/order` (`applied`, `failed_photo_id`, `not_attempted`; re-send the identical body to finish).  The listing thumbnail — what every list view renders — is repointed at the new cover, so the change is not visible only inside the photo tour.  The photo must already be in our cached copy of the tour; one uploaded since the last sync returns `404`, and `PATCH /photos` can set its position in the meantime.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param set_airbnb_listing_cover_photo_request [SetAirbnbListingCoverPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SetAirbnbListingCoverPhoto200Response]
    def set_airbnb_listing_cover_photo(id, set_airbnb_listing_cover_photo_request, opts = {})
      data, _status_code, _headers = set_airbnb_listing_cover_photo_with_http_info(id, set_airbnb_listing_cover_photo_request, opts)
      data
    end

    # Set the Airbnb cover photo
    # Choose which photo leads the listing. **Write-side** — calls Airbnb upstream.  Airbnb has no \&quot;cover\&quot; field: the cover is the first photo of the tour, so this is a position write. Usually it is a single upstream request — the chosen photo takes a position below the current first one and nothing else moves. When the tour already starts at position 1 and there is no room below it, the tour is renumbered instead, one request per photo whose position actually changes, with the same stop-at-first-failure reporting as &#x60;PUT /photos/order&#x60; (&#x60;applied&#x60;, &#x60;failed_photo_id&#x60;, &#x60;not_attempted&#x60;; re-send the identical body to finish).  The listing thumbnail — what every list view renders — is repointed at the new cover, so the change is not visible only inside the photo tour.  The photo must already be in our cached copy of the tour; one uploaded since the last sync returns &#x60;404&#x60;, and &#x60;PATCH /photos&#x60; can set its position in the meantime.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param set_airbnb_listing_cover_photo_request [SetAirbnbListingCoverPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SetAirbnbListingCoverPhoto200Response, Integer, Hash)>] SetAirbnbListingCoverPhoto200Response data, response status code and response headers
    def set_airbnb_listing_cover_photo_with_http_info(id, set_airbnb_listing_cover_photo_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.set_airbnb_listing_cover_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.set_airbnb_listing_cover_photo"
      end
      # verify the required parameter 'set_airbnb_listing_cover_photo_request' is set
      if @api_client.config.client_side_validation && set_airbnb_listing_cover_photo_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_airbnb_listing_cover_photo_request' when calling AirbnbApi.set_airbnb_listing_cover_photo"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/photos/cover'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_airbnb_listing_cover_photo_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SetAirbnbListingCoverPhoto200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.set_airbnb_listing_cover_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#set_airbnb_listing_cover_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Refresh Airbnb transactions
    # **Deprecated** — use `POST /v1/transactions/refresh with `platform: \"airbnb\"``, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-transactions). It is removed only once no one calls it.  Pull the transaction history from Airbnb into the ledger `GET` serves. Every connected Airbnb account is refreshed, or only `?account_id=`. Without dates: settled lines from the last 12 months, and every line not paid out yet from 12 months back to 12 months ahead — released lines that are held or accumulating keep their past release date, so the window reaches back for them. Safe to repeat: settled lines are upserted on their stable ids, never duplicated or removed; the unpaid lines inside the fetched window are replaced, so a line that has since been paid out moves to its payout. Each account reports its own outcome in `accounts[]`: one account Airbnb refuses (a revoked host, a listing Airbnb no longer serves) is reported there with Airbnb's reason and does not stop the others. When every account fails, the response is Airbnb's answer with its usual code.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [SyncAirbnbTransactionsRequest] :sync_airbnb_transactions_request 
    # @return [SyncAirbnbTransactions200Response]
    def sync_airbnb_transactions(opts = {})
      data, _status_code, _headers = sync_airbnb_transactions_with_http_info(opts)
      data
    end

    # Refresh Airbnb transactions
    # **Deprecated** — use &#x60;POST /v1/transactions/refresh with &#x60;platform: \&quot;airbnb\&quot;&#x60;&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-transactions). It is removed only once no one calls it.  Pull the transaction history from Airbnb into the ledger &#x60;GET&#x60; serves. Every connected Airbnb account is refreshed, or only &#x60;?account_id&#x3D;&#x60;. Without dates: settled lines from the last 12 months, and every line not paid out yet from 12 months back to 12 months ahead — released lines that are held or accumulating keep their past release date, so the window reaches back for them. Safe to repeat: settled lines are upserted on their stable ids, never duplicated or removed; the unpaid lines inside the fetched window are replaced, so a line that has since been paid out moves to its payout. Each account reports its own outcome in &#x60;accounts[]&#x60;: one account Airbnb refuses (a revoked host, a listing Airbnb no longer serves) is reported there with Airbnb&#39;s reason and does not stop the others. When every account fails, the response is Airbnb&#39;s answer with its usual code.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart.
    # @option opts [SyncAirbnbTransactionsRequest] :sync_airbnb_transactions_request 
    # @return [Array<(SyncAirbnbTransactions200Response, Integer, Hash)>] SyncAirbnbTransactions200Response data, response status code and response headers
    def sync_airbnb_transactions_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.sync_airbnb_transactions ...'
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/transactions'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account_id'] = opts[:'account_id'] if !opts[:'account_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'sync_airbnb_transactions_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'SyncAirbnbTransactions200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.sync_airbnb_transactions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#sync_airbnb_transactions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Airbnb booking settings
    # Set any subset of a listing's booking settings on Airbnb. Partial — a field you do not send is left as it is.  `{id}` is the **Repull listing id** (from `GET /v1/properties` or `GET /v1/channels/airbnb/listings`), not the Airbnb listing id; Repull translates it before calling Airbnb.  The body is validated before anything reaches Airbnb, so a bad value is a `422` naming the field rather than a failed upstream call. Unknown fields are refused rather than dropped.  **Two groups, applied in order.** Instant Book, check-in/out and the cancellation fields go to Airbnb's booking-settings resource. Advance notice, preparation time and booking window go to Airbnb's availability rules — Airbnb replaces that whole document, so Repull reads the current rules first and merges your change onto them, which is why setting a preparation time does not blank the listing's min/max nights. The response's `applied` array names the groups that were written.  **Grouped listings (Airbnb properties).** When Airbnb has grouped the listing into a property (`airbnbPropertyId` is set), Airbnb ignores a listing-level change of `instantBook`, `checkIn`, `checkOut` and `cancellation` (both policies and the non-refundable option), so Repull writes those to the property — **the change reaches every room of the property** — and the stay rules (`advanceNotice`, `preparationTime`, `bookingWindow`) to this listing. `appliedTo` says which went where. The property only accepts the cancellation policies it is eligible for: any other is a `422 invalid_params` with `valid_values`, and nothing is written.  **Cancellation policies.** `cancellation.shortStayPolicy` takes a short name (`flexible`, `moderate`, `limited`, `firm`, `strict`, `super_strict`) or Airbnb's id (`CANCEL_FIRM_14`). Before writing, Repull reads the policies Airbnb lets the listing use; any other policy is `422 invalid_params` with `field`, `valid_values` (the eligible ids) and a `fix` naming them, and nothing is written. `strict` and `super_strict` are deprecated by Airbnb and accepted only where the listing is still eligible for them. Before Dec 2026 Repull sent `firm` as CANCEL_FIRM_14, which is Airbnb's Limited; `firm` is now Airbnb's Firm, CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD.  **Guest controls.** `guestControls` sets whether the place suits children and infants and allows pets, smoking and events: `{\"guestControls\": {\"allowsPets\": true}}`. The ones you leave out keep their value.  **Non-refundable is a percentage here, a factor on Airbnb.** Send `cancellation.nonRefundable` `{ \"enabled\": true, \"discountPercent\": 10 }` (a whole percent, 1-30) and Repull switches on Airbnb's non-refundable option (CANCEL_TIERED_PRICING_NON_REFUNDABLE) with a price factor of 0.9, alongside the listing's cancellation policy. `enabled: false` (or `discountPercent: 0`) switches the option off. The response and `GET …/cancellation` report what Airbnb holds after the write, read back from Airbnb. The option is an add-on to the short-stay policy, so it is never listed in `eligiblePolicies`.  **Not exposed by Airbnb:** `preReservationMessage` and `automaticStayExtension`. Sending either returns a `422` explaining where to set it instead.  **Errors:** `403 connection_reauth_required` — Airbnb no longer accepts the connection for this listing (reconnect; retrying won't help). `403 listing_inactive` — the listing is inactive. `404 not_found` — no Airbnb-connected listing with this id in the workspace. `422 invalid_params` — the body is wrong; `field` names it. `422 airbnb_rejected` — Airbnb refused the change; `message` carries its reason. `429 airbnb_rate_limited` — back off. `502 airbnb_error` — Airbnb outage or timeout; retry.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param update_airbnb_booking_settings_request [UpdateAirbnbBookingSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbBookingSettings200Response]
    def update_airbnb_booking_settings(id, update_airbnb_booking_settings_request, opts = {})
      data, _status_code, _headers = update_airbnb_booking_settings_with_http_info(id, update_airbnb_booking_settings_request, opts)
      data
    end

    # Update Airbnb booking settings
    # Set any subset of a listing&#39;s booking settings on Airbnb. Partial — a field you do not send is left as it is.  &#x60;{id}&#x60; is the **Repull listing id** (from &#x60;GET /v1/properties&#x60; or &#x60;GET /v1/channels/airbnb/listings&#x60;), not the Airbnb listing id; Repull translates it before calling Airbnb.  The body is validated before anything reaches Airbnb, so a bad value is a &#x60;422&#x60; naming the field rather than a failed upstream call. Unknown fields are refused rather than dropped.  **Two groups, applied in order.** Instant Book, check-in/out and the cancellation fields go to Airbnb&#39;s booking-settings resource. Advance notice, preparation time and booking window go to Airbnb&#39;s availability rules — Airbnb replaces that whole document, so Repull reads the current rules first and merges your change onto them, which is why setting a preparation time does not blank the listing&#39;s min/max nights. The response&#39;s &#x60;applied&#x60; array names the groups that were written.  **Grouped listings (Airbnb properties).** When Airbnb has grouped the listing into a property (&#x60;airbnbPropertyId&#x60; is set), Airbnb ignores a listing-level change of &#x60;instantBook&#x60;, &#x60;checkIn&#x60;, &#x60;checkOut&#x60; and &#x60;cancellation&#x60; (both policies and the non-refundable option), so Repull writes those to the property — **the change reaches every room of the property** — and the stay rules (&#x60;advanceNotice&#x60;, &#x60;preparationTime&#x60;, &#x60;bookingWindow&#x60;) to this listing. &#x60;appliedTo&#x60; says which went where. The property only accepts the cancellation policies it is eligible for: any other is a &#x60;422 invalid_params&#x60; with &#x60;valid_values&#x60;, and nothing is written.  **Cancellation policies.** &#x60;cancellation.shortStayPolicy&#x60; takes a short name (&#x60;flexible&#x60;, &#x60;moderate&#x60;, &#x60;limited&#x60;, &#x60;firm&#x60;, &#x60;strict&#x60;, &#x60;super_strict&#x60;) or Airbnb&#39;s id (&#x60;CANCEL_FIRM_14&#x60;). Before writing, Repull reads the policies Airbnb lets the listing use; any other policy is &#x60;422 invalid_params&#x60; with &#x60;field&#x60;, &#x60;valid_values&#x60; (the eligible ids) and a &#x60;fix&#x60; naming them, and nothing is written. &#x60;strict&#x60; and &#x60;super_strict&#x60; are deprecated by Airbnb and accepted only where the listing is still eligible for them. Before Dec 2026 Repull sent &#x60;firm&#x60; as CANCEL_FIRM_14, which is Airbnb&#39;s Limited; &#x60;firm&#x60; is now Airbnb&#39;s Firm, CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD.  **Guest controls.** &#x60;guestControls&#x60; sets whether the place suits children and infants and allows pets, smoking and events: &#x60;{\&quot;guestControls\&quot;: {\&quot;allowsPets\&quot;: true}}&#x60;. The ones you leave out keep their value.  **Non-refundable is a percentage here, a factor on Airbnb.** Send &#x60;cancellation.nonRefundable&#x60; &#x60;{ \&quot;enabled\&quot;: true, \&quot;discountPercent\&quot;: 10 }&#x60; (a whole percent, 1-30) and Repull switches on Airbnb&#39;s non-refundable option (CANCEL_TIERED_PRICING_NON_REFUNDABLE) with a price factor of 0.9, alongside the listing&#39;s cancellation policy. &#x60;enabled: false&#x60; (or &#x60;discountPercent: 0&#x60;) switches the option off. The response and &#x60;GET …/cancellation&#x60; report what Airbnb holds after the write, read back from Airbnb. The option is an add-on to the short-stay policy, so it is never listed in &#x60;eligiblePolicies&#x60;.  **Not exposed by Airbnb:** &#x60;preReservationMessage&#x60; and &#x60;automaticStayExtension&#x60;. Sending either returns a &#x60;422&#x60; explaining where to set it instead.  **Errors:** &#x60;403 connection_reauth_required&#x60; — Airbnb no longer accepts the connection for this listing (reconnect; retrying won&#39;t help). &#x60;403 listing_inactive&#x60; — the listing is inactive. &#x60;404 not_found&#x60; — no Airbnb-connected listing with this id in the workspace. &#x60;422 invalid_params&#x60; — the body is wrong; &#x60;field&#x60; names it. &#x60;422 airbnb_rejected&#x60; — Airbnb refused the change; &#x60;message&#x60; carries its reason. &#x60;429 airbnb_rate_limited&#x60; — back off. &#x60;502 airbnb_error&#x60; — Airbnb outage or timeout; retry.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param update_airbnb_booking_settings_request [UpdateAirbnbBookingSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbBookingSettings200Response, Integer, Hash)>] UpdateAirbnbBookingSettings200Response data, response status code and response headers
    def update_airbnb_booking_settings_with_http_info(id, update_airbnb_booking_settings_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_booking_settings ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_booking_settings"
      end
      # verify the required parameter 'update_airbnb_booking_settings_request' is set
      if @api_client.config.client_side_validation && update_airbnb_booking_settings_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_booking_settings_request' when calling AirbnbApi.update_airbnb_booking_settings"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/booking-settings'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_booking_settings_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbBookingSettings200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_booking_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_booking_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Replace the steps of an Airbnb check-in guide
    # Write the check-in guide guests see before arrival: an ordered list of text steps. **Replaces** every existing step, so send the whole guide; `{\"steps\": []}` removes them all. The response is the guide re-read from Airbnb after the write.  If the listing has no guide yet, one is created in `locale` (default: the existing guide's, else `en`).  Safe on failure: the new steps are created before the old ones are removed, and if a create fails the steps this call added are removed again, so the guide is never left emptier than it was.  Text steps only. Steps with photos need Airbnb's media upload and are not supported here yet. For the other arrival details use `PUT /v1/channels/airbnb/listings/{id}/details`: `check_in_option.instruction` (arrival instructions), `house_manual`, `directions`, `wifi_network`, `wifi_password`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param update_airbnb_checkin_guide_request [UpdateAirbnbCheckinGuideRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbCheckinGuide200Response]
    def update_airbnb_checkin_guide(id, update_airbnb_checkin_guide_request, opts = {})
      data, _status_code, _headers = update_airbnb_checkin_guide_with_http_info(id, update_airbnb_checkin_guide_request, opts)
      data
    end

    # Replace the steps of an Airbnb check-in guide
    # Write the check-in guide guests see before arrival: an ordered list of text steps. **Replaces** every existing step, so send the whole guide; &#x60;{\&quot;steps\&quot;: []}&#x60; removes them all. The response is the guide re-read from Airbnb after the write.  If the listing has no guide yet, one is created in &#x60;locale&#x60; (default: the existing guide&#39;s, else &#x60;en&#x60;).  Safe on failure: the new steps are created before the old ones are removed, and if a create fails the steps this call added are removed again, so the guide is never left emptier than it was.  Text steps only. Steps with photos need Airbnb&#39;s media upload and are not supported here yet. For the other arrival details use &#x60;PUT /v1/channels/airbnb/listings/{id}/details&#x60;: &#x60;check_in_option.instruction&#x60; (arrival instructions), &#x60;house_manual&#x60;, &#x60;directions&#x60;, &#x60;wifi_network&#x60;, &#x60;wifi_password&#x60;.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param update_airbnb_checkin_guide_request [UpdateAirbnbCheckinGuideRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbCheckinGuide200Response, Integer, Hash)>] UpdateAirbnbCheckinGuide200Response data, response status code and response headers
    def update_airbnb_checkin_guide_with_http_info(id, update_airbnb_checkin_guide_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_checkin_guide ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_checkin_guide"
      end
      # verify the required parameter 'update_airbnb_checkin_guide_request' is set
      if @api_client.config.client_side_validation && update_airbnb_checkin_guide_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_checkin_guide_request' when calling AirbnbApi.update_airbnb_checkin_guide"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/checkin-guide'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_checkin_guide_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbCheckinGuide200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_checkin_guide",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_checkin_guide\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update the Airbnb checkout requests
    # Set what the guest is asked to do before leaving (`requestsBeforeCheckout`, one text) and the lock-up step (`lockUp: { enabled, detail }`) on the Airbnb listing. This is how checkout tasks reach Airbnb on its current API, and it needs no extra certification. Tasks such as returning keys, taking out the trash or turning things off go in `requestsBeforeCheckout` as text. The answer is what Airbnb holds after the write, read back.  Send only the fields to change; a field you leave out keeps its value. `null` (or `\"\"` for text) removes a field — Repull sends Airbnb the value that clears it. Turning lock-up off (`{ \"enabled\": false }` or `null`) removes its detail.  Airbnb allows 300 writes per minute that change the requests during the stay or before checkout, shared by every app user. Over it Airbnb rejects the **whole** update — no field in it is saved. Repull retries with backoff first; if it still fails you get `429 airbnb_rate_limited` saying so, and the same request can be sent again.  Airbnb reviews the requests text after saving it and never blocks the save: `contentReview` shows the result (webhook `listing.content_review.status_changed`).  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string).
    # @param update_airbnb_checkout_guide_request [UpdateAirbnbCheckoutGuideRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbCheckoutGuide200Response]
    def update_airbnb_checkout_guide(id, update_airbnb_checkout_guide_request, opts = {})
      data, _status_code, _headers = update_airbnb_checkout_guide_with_http_info(id, update_airbnb_checkout_guide_request, opts)
      data
    end

    # Update the Airbnb checkout requests
    # Set what the guest is asked to do before leaving (&#x60;requestsBeforeCheckout&#x60;, one text) and the lock-up step (&#x60;lockUp: { enabled, detail }&#x60;) on the Airbnb listing. This is how checkout tasks reach Airbnb on its current API, and it needs no extra certification. Tasks such as returning keys, taking out the trash or turning things off go in &#x60;requestsBeforeCheckout&#x60; as text. The answer is what Airbnb holds after the write, read back.  Send only the fields to change; a field you leave out keeps its value. &#x60;null&#x60; (or &#x60;\&quot;\&quot;&#x60; for text) removes a field — Repull sends Airbnb the value that clears it. Turning lock-up off (&#x60;{ \&quot;enabled\&quot;: false }&#x60; or &#x60;null&#x60;) removes its detail.  Airbnb allows 300 writes per minute that change the requests during the stay or before checkout, shared by every app user. Over it Airbnb rejects the **whole** update — no field in it is saved. Repull retries with backoff first; if it still fails you get &#x60;429 airbnb_rate_limited&#x60; saying so, and the same request can be sent again.  Airbnb reviews the requests text after saving it and never blocks the save: &#x60;contentReview&#x60; shows the result (webhook &#x60;listing.content_review.status_changed&#x60;).  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string).
    # @param update_airbnb_checkout_guide_request [UpdateAirbnbCheckoutGuideRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbCheckoutGuide200Response, Integer, Hash)>] UpdateAirbnbCheckoutGuide200Response data, response status code and response headers
    def update_airbnb_checkout_guide_with_http_info(id, update_airbnb_checkout_guide_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_checkout_guide ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_checkout_guide"
      end
      # verify the required parameter 'update_airbnb_checkout_guide_request' is set
      if @api_client.config.client_side_validation && update_airbnb_checkout_guide_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_checkout_guide_request' when calling AirbnbApi.update_airbnb_checkout_guide"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/checkout-guide'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_checkout_guide_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbCheckoutGuide200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_checkout_guide",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_checkout_guide\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Airbnb house rules
    # Two kinds of write, one per request:  **Listing-wide rules** — any of `requestsDuringStay` (the house rules as one text), `localRules` (`{ types, description }`, types `HOMEOWNERS_ASSOCIATION` / `LOCAL_GOVERNMENT`; rules that carry fines go here) and `quietHours` (`{ start, end }`, whole hours, one window that may not overlap 9:00–17:00). Written to the listing on Airbnb; the answer is what Airbnb holds after the write, read back. Send only the fields to change; a field you leave out keeps its value. `null` (or `\"\"` for text) removes a field — Repull sends Airbnb the value that clears it.  Airbnb allows 300 writes per minute that change the requests during the stay or before checkout, shared by every app user. Over it Airbnb rejects the **whole** update — no field in it is saved. Repull retries with backoff first; if it still fails you get `429 airbnb_rate_limited` saying so, and the same request can be sent again.  Airbnb reviews the requests text after saving it and never blocks the save: `contentReview` shows the result (webhook `listing.content_review.status_changed`).  **Written rules for one language** — `{ locale, houseRules }`, the same write as `PUT …/descriptions` `{ locale, description: { house_rules } }`, with the same answer (`written`, `blockedFields`).  On Airbnb the check-in and check-out times are booking settings: set them with `PUT …/booking-settings`. Whether children, infants, pets, smoking and events are allowed is set with `PUT …/booking-settings` and `guestControls` (e.g. `{\"guestControls\": {\"allowsPets\": true}}`); sending `pets` & co. here is a `422` that says so.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param update_airbnb_house_rules_request [UpdateAirbnbHouseRulesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbHouseRules200Response]
    def update_airbnb_house_rules(id, update_airbnb_house_rules_request, opts = {})
      data, _status_code, _headers = update_airbnb_house_rules_with_http_info(id, update_airbnb_house_rules_request, opts)
      data
    end

    # Update Airbnb house rules
    # Two kinds of write, one per request:  **Listing-wide rules** — any of &#x60;requestsDuringStay&#x60; (the house rules as one text), &#x60;localRules&#x60; (&#x60;{ types, description }&#x60;, types &#x60;HOMEOWNERS_ASSOCIATION&#x60; / &#x60;LOCAL_GOVERNMENT&#x60;; rules that carry fines go here) and &#x60;quietHours&#x60; (&#x60;{ start, end }&#x60;, whole hours, one window that may not overlap 9:00–17:00). Written to the listing on Airbnb; the answer is what Airbnb holds after the write, read back. Send only the fields to change; a field you leave out keeps its value. &#x60;null&#x60; (or &#x60;\&quot;\&quot;&#x60; for text) removes a field — Repull sends Airbnb the value that clears it.  Airbnb allows 300 writes per minute that change the requests during the stay or before checkout, shared by every app user. Over it Airbnb rejects the **whole** update — no field in it is saved. Repull retries with backoff first; if it still fails you get &#x60;429 airbnb_rate_limited&#x60; saying so, and the same request can be sent again.  Airbnb reviews the requests text after saving it and never blocks the save: &#x60;contentReview&#x60; shows the result (webhook &#x60;listing.content_review.status_changed&#x60;).  **Written rules for one language** — &#x60;{ locale, houseRules }&#x60;, the same write as &#x60;PUT …/descriptions&#x60; &#x60;{ locale, description: { house_rules } }&#x60;, with the same answer (&#x60;written&#x60;, &#x60;blockedFields&#x60;).  On Airbnb the check-in and check-out times are booking settings: set them with &#x60;PUT …/booking-settings&#x60;. Whether children, infants, pets, smoking and events are allowed is set with &#x60;PUT …/booking-settings&#x60; and &#x60;guestControls&#x60; (e.g. &#x60;{\&quot;guestControls\&quot;: {\&quot;allowsPets\&quot;: true}}&#x60;); sending &#x60;pets&#x60; &amp; co. here is a &#x60;422&#x60; that says so.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param update_airbnb_house_rules_request [UpdateAirbnbHouseRulesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbHouseRules200Response, Integer, Hash)>] UpdateAirbnbHouseRules200Response data, response status code and response headers
    def update_airbnb_house_rules_with_http_info(id, update_airbnb_house_rules_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_house_rules ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_house_rules"
      end
      # verify the required parameter 'update_airbnb_house_rules_request' is set
      if @api_client.config.client_side_validation && update_airbnb_house_rules_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_house_rules_request' when calling AirbnbApi.update_airbnb_house_rules"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/house-rules'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_house_rules_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbHouseRules200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_house_rules",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_house_rules\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Airbnb amenities
    # Set amenities on an Airbnb listing. **Write-side** — calls Airbnb upstream.  **Partial by design**: only the amenities you name change, so turning one off is a one-line body and nothing else on the listing moves. Ids are the `id` values `GET /amenities` returns (e.g. `wireless_internet`, `ac`, `kitchen`); case is ignored. Airbnb refuses ids outside its vocabulary — that comes back as `422 airbnb_rejected` carrying Airbnb's own message.  `accessibility_amenities` go to Airbnb's separate accessibility resource, which has **no read side at all** — Airbnb offers no endpoint to fetch them back, and the combined amenities GET 404s on production listings. What you can read back is our own copy: this endpoint updates it on success, and `GET /amenities` returns it under `accessibilityAmenities`. Airbnb may also hold an accessibility claim for review until photo evidence is attached; pass `photo_ids` to supply it.  Our Airbnb copy is updated on success so a read straight after this write returns the new values. The platform-neutral copy behind `GET /v1/listings/{id}?include=amenities` uses a different amenity vocabulary and is refreshed by the next sync, except where an id happens to be identical in both.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param update_airbnb_listing_amenities_request [UpdateAirbnbListingAmenitiesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbListingAmenities200Response]
    def update_airbnb_listing_amenities(id, update_airbnb_listing_amenities_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_amenities_with_http_info(id, update_airbnb_listing_amenities_request, opts)
      data
    end

    # Update Airbnb amenities
    # Set amenities on an Airbnb listing. **Write-side** — calls Airbnb upstream.  **Partial by design**: only the amenities you name change, so turning one off is a one-line body and nothing else on the listing moves. Ids are the &#x60;id&#x60; values &#x60;GET /amenities&#x60; returns (e.g. &#x60;wireless_internet&#x60;, &#x60;ac&#x60;, &#x60;kitchen&#x60;); case is ignored. Airbnb refuses ids outside its vocabulary — that comes back as &#x60;422 airbnb_rejected&#x60; carrying Airbnb&#39;s own message.  &#x60;accessibility_amenities&#x60; go to Airbnb&#39;s separate accessibility resource, which has **no read side at all** — Airbnb offers no endpoint to fetch them back, and the combined amenities GET 404s on production listings. What you can read back is our own copy: this endpoint updates it on success, and &#x60;GET /amenities&#x60; returns it under &#x60;accessibilityAmenities&#x60;. Airbnb may also hold an accessibility claim for review until photo evidence is attached; pass &#x60;photo_ids&#x60; to supply it.  Our Airbnb copy is updated on success so a read straight after this write returns the new values. The platform-neutral copy behind &#x60;GET /v1/listings/{id}?include&#x3D;amenities&#x60; uses a different amenity vocabulary and is refreshed by the next sync, except where an id happens to be identical in both.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param update_airbnb_listing_amenities_request [UpdateAirbnbListingAmenitiesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbListingAmenities200Response, Integer, Hash)>] UpdateAirbnbListingAmenities200Response data, response status code and response headers
    def update_airbnb_listing_amenities_with_http_info(id, update_airbnb_listing_amenities_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_amenities ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_amenities"
      end
      # verify the required parameter 'update_airbnb_listing_amenities_request' is set
      if @api_client.config.client_side_validation && update_airbnb_listing_amenities_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_listing_amenities_request' when calling AirbnbApi.update_airbnb_listing_amenities"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/amenities'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_listing_amenities_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_amenities",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_amenities\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Airbnb availability
    # **Deprecated** — use `PUT /v1/availability/{id} with channels [\"airbnb\"] (type calendar), or PATCH /v1/listings/{id}/calendar-settings (type rules)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-availability). It is removed only once no one calls it.  Push availability + restrictions to Airbnb. `type: \"calendar\"` writes per-date restrictions — min/max nights, closed-to-arrival, closed-to-departure, and stop-sell (`availability: \"unavailable\"`) — via a batch of operations that each target either a date range or an explicit date list. `type: \"rules\"` writes listing-level availability rules (default min/max nights, booking lead time, turnover days, seasonal/day-of-week min nights). Restrictions never leak across channels — this endpoint writes only to Airbnb.  `{id}` is the **Repull listing id** (from `GET /v1/properties` or `GET /v1/channels/airbnb/listings`), not the Airbnb listing id — Repull translates it before calling Airbnb.  The body is validated before anything reaches Airbnb: a malformed body is `422 invalid_params` naming the `field`. Calendar operations accept only the documented fields.  **Blocking dates:** Airbnb requires a `busy_subtype` whenever `availability` is `\"unavailable\"`. If an operation leaves it out, Repull sends `busy_subtype: \"BLOCKED_BY_HOST\"`; send `\"OUTSIDE_RESERVATION\"` for dates held by a booking made on another channel.  **Errors:** `403 listing_not_api_connected` — Airbnb was never told to sync this listing (its `syncCategory` is `none`); reconnect the Airbnb account with Full access (the import that follows switches every listing on) or use the `relist` action on `POST /v1/channels/airbnb/listings/{id}`; there is no setting for it in Airbnb. `403 connection_reauth_required` — Airbnb no longer accepts the connection at all (reconnect; retrying won't help). `403 listing_inactive` — the listing is inactive. `404 not_found` — no Airbnb-connected listing with this id in the workspace. `422 airbnb_rejected` — Airbnb refused the change; `message` carries its reason. `422 airbnb_pricing_model_required` — Airbnb has no pricing model set for the listing; set one with `PUT /v1/channels/airbnb/listings/{id}/pricing` `{\"type\":\"model\",\"modelType\":\"STANDARD\"}` and retry. On Full access a `type: \"calendar\"` write sets STANDARD itself when Airbnb reports no model and retries once; the response then carries `pricingModelSet: \"STANDARD\"` and a `warning`. `429 airbnb_rate_limited` — back off. `502 airbnb_error` — Airbnb outage or timeout; retry.  **Nights a reservation holds.** Airbnb receives every operation as sent, but Repull's calendar never opens a night a reservation (from any channel) holds, so the next calendar push from Repull closes that night on Airbnb again. Each such night is listed in `keptClosed` with the reservation, and `warning` is set. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).
    # @param id [String] 
    # @param airbnb_availability_write_request [AirbnbAvailabilityWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @return [AirbnbCalendarWriteResult]
    def update_airbnb_listing_availability(id, airbnb_availability_write_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_availability_with_http_info(id, airbnb_availability_write_request, opts)
      data
    end

    # Update Airbnb availability
    # **Deprecated** — use &#x60;PUT /v1/availability/{id} with channels [\&quot;airbnb\&quot;] (type calendar), or PATCH /v1/listings/{id}/calendar-settings (type rules)&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-availability). It is removed only once no one calls it.  Push availability + restrictions to Airbnb. &#x60;type: \&quot;calendar\&quot;&#x60; writes per-date restrictions — min/max nights, closed-to-arrival, closed-to-departure, and stop-sell (&#x60;availability: \&quot;unavailable\&quot;&#x60;) — via a batch of operations that each target either a date range or an explicit date list. &#x60;type: \&quot;rules\&quot;&#x60; writes listing-level availability rules (default min/max nights, booking lead time, turnover days, seasonal/day-of-week min nights). Restrictions never leak across channels — this endpoint writes only to Airbnb.  &#x60;{id}&#x60; is the **Repull listing id** (from &#x60;GET /v1/properties&#x60; or &#x60;GET /v1/channels/airbnb/listings&#x60;), not the Airbnb listing id — Repull translates it before calling Airbnb.  The body is validated before anything reaches Airbnb: a malformed body is &#x60;422 invalid_params&#x60; naming the &#x60;field&#x60;. Calendar operations accept only the documented fields.  **Blocking dates:** Airbnb requires a &#x60;busy_subtype&#x60; whenever &#x60;availability&#x60; is &#x60;\&quot;unavailable\&quot;&#x60;. If an operation leaves it out, Repull sends &#x60;busy_subtype: \&quot;BLOCKED_BY_HOST\&quot;&#x60;; send &#x60;\&quot;OUTSIDE_RESERVATION\&quot;&#x60; for dates held by a booking made on another channel.  **Errors:** &#x60;403 listing_not_api_connected&#x60; — Airbnb was never told to sync this listing (its &#x60;syncCategory&#x60; is &#x60;none&#x60;); reconnect the Airbnb account with Full access (the import that follows switches every listing on) or use the &#x60;relist&#x60; action on &#x60;POST /v1/channels/airbnb/listings/{id}&#x60;; there is no setting for it in Airbnb. &#x60;403 connection_reauth_required&#x60; — Airbnb no longer accepts the connection at all (reconnect; retrying won&#39;t help). &#x60;403 listing_inactive&#x60; — the listing is inactive. &#x60;404 not_found&#x60; — no Airbnb-connected listing with this id in the workspace. &#x60;422 airbnb_rejected&#x60; — Airbnb refused the change; &#x60;message&#x60; carries its reason. &#x60;422 airbnb_pricing_model_required&#x60; — Airbnb has no pricing model set for the listing; set one with &#x60;PUT /v1/channels/airbnb/listings/{id}/pricing&#x60; &#x60;{\&quot;type\&quot;:\&quot;model\&quot;,\&quot;modelType\&quot;:\&quot;STANDARD\&quot;}&#x60; and retry. On Full access a &#x60;type: \&quot;calendar\&quot;&#x60; write sets STANDARD itself when Airbnb reports no model and retries once; the response then carries &#x60;pricingModelSet: \&quot;STANDARD\&quot;&#x60; and a &#x60;warning&#x60;. &#x60;429 airbnb_rate_limited&#x60; — back off. &#x60;502 airbnb_error&#x60; — Airbnb outage or timeout; retry.  **Nights a reservation holds.** Airbnb receives every operation as sent, but Repull&#39;s calendar never opens a night a reservation (from any channel) holds, so the next calendar push from Repull closes that night on Airbnb again. Each such night is listed in &#x60;keptClosed&#x60; with the reservation, and &#x60;warning&#x60; is set. To release a booked night, cancel the reservation: &#x60;POST /v1/reservations/{id}/cancel&#x60; (with &#x60;scope: \&quot;repull\&quot;&#x60; for a channel booking).
    # @param id [String] 
    # @param airbnb_availability_write_request [AirbnbAvailabilityWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbCalendarWriteResult, Integer, Hash)>] AirbnbCalendarWriteResult data, response status code and response headers
    def update_airbnb_listing_availability_with_http_info(id, airbnb_availability_write_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_availability ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_availability"
      end
      # verify the required parameter 'airbnb_availability_write_request' is set
      if @api_client.config.client_side_validation && airbnb_availability_write_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_availability_write_request' when calling AirbnbApi.update_airbnb_listing_availability"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/availability'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_availability_write_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbCalendarWriteResult'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update the Airbnb cancellation policy
    # Set any of `shortStayPolicy`, `longStayPolicy`, `nonRefundable` (`{ enabled, discountPercent }`, 0–30%). The same write as `PUT …/booking-settings` `{ \"cancellation\": … }`; the answer is the policy Airbnb holds after it.  `shortStayPolicy` takes a short name or Airbnb's id: `flexible`, `moderate`, `limited` (CANCEL_FIRM_14, Airbnb's Limited), `firm` (CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD, Airbnb's Firm), and the deprecated `strict` / `super_strict`. Repull first reads the policies Airbnb lets the listing use: any other is `422 invalid_params` with `valid_values` (the eligible ids) and nothing is written. Non-refundable (CANCEL_TIERED_PRICING_NON_REFUNDABLE) is the `nonRefundable` option, not a `shortStayPolicy`.  On a listing Airbnb has grouped into a property (`airbnbPropertyId`), the whole cancellation setting — both policies and the non-refundable option — is the property's: it is written there and applies to **every room** of it (`appliedTo.property`). Only policies the property is eligible for are accepted — any other is a `422 invalid_params` with `valid_values`, and nothing is written.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param update_airbnb_listing_cancellation_request [UpdateAirbnbListingCancellationRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbListingCancellation200Response]
    def update_airbnb_listing_cancellation(id, update_airbnb_listing_cancellation_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_cancellation_with_http_info(id, update_airbnb_listing_cancellation_request, opts)
      data
    end

    # Update the Airbnb cancellation policy
    # Set any of &#x60;shortStayPolicy&#x60;, &#x60;longStayPolicy&#x60;, &#x60;nonRefundable&#x60; (&#x60;{ enabled, discountPercent }&#x60;, 0–30%). The same write as &#x60;PUT …/booking-settings&#x60; &#x60;{ \&quot;cancellation\&quot;: … }&#x60;; the answer is the policy Airbnb holds after it.  &#x60;shortStayPolicy&#x60; takes a short name or Airbnb&#39;s id: &#x60;flexible&#x60;, &#x60;moderate&#x60;, &#x60;limited&#x60; (CANCEL_FIRM_14, Airbnb&#39;s Limited), &#x60;firm&#x60; (CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD, Airbnb&#39;s Firm), and the deprecated &#x60;strict&#x60; / &#x60;super_strict&#x60;. Repull first reads the policies Airbnb lets the listing use: any other is &#x60;422 invalid_params&#x60; with &#x60;valid_values&#x60; (the eligible ids) and nothing is written. Non-refundable (CANCEL_TIERED_PRICING_NON_REFUNDABLE) is the &#x60;nonRefundable&#x60; option, not a &#x60;shortStayPolicy&#x60;.  On a listing Airbnb has grouped into a property (&#x60;airbnbPropertyId&#x60;), the whole cancellation setting — both policies and the non-refundable option — is the property&#39;s: it is written there and applies to **every room** of it (&#x60;appliedTo.property&#x60;). Only policies the property is eligible for are accepted — any other is a &#x60;422 invalid_params&#x60; with &#x60;valid_values&#x60;, and nothing is written.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param update_airbnb_listing_cancellation_request [UpdateAirbnbListingCancellationRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbListingCancellation200Response, Integer, Hash)>] UpdateAirbnbListingCancellation200Response data, response status code and response headers
    def update_airbnb_listing_cancellation_with_http_info(id, update_airbnb_listing_cancellation_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_cancellation ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_cancellation"
      end
      # verify the required parameter 'update_airbnb_listing_cancellation_request' is set
      if @api_client.config.client_side_validation && update_airbnb_listing_cancellation_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_listing_cancellation_request' when calling AirbnbApi.update_airbnb_listing_cancellation"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/cancellation'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_listing_cancellation_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbListingCancellation200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_cancellation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_cancellation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update an Airbnb description for one locale
    # Write one locale's copy to the live Airbnb listing.  Airbnb keeps a SEPARATE description per locale (`PUT /v2/listing_descriptions/{listingId}/{locale}`), which is why `locale` is part of the request and not a guess: a listing can carry twelve of them, and writing Italian copy into the English row is how a translation gets lost. Only the fields you send are written; Airbnb keeps the rest. `GET /v1/channels/airbnb/listings/{id}/settings?type=locales` lists the locales already synced for the listing.  `description` is not an accepted field: Airbnb composes the public description from the sections (`summary`, `space`, `access`, …) and ignores a directly-supplied one.  **A 200 does not by itself mean the change was applied.** Airbnb LOCKS a description field from API updates once the host edits it on Airbnb — the write returns 200, reports it as locked, and applies nothing for it. The response reports `blockedFields`: the fields YOU sent that Airbnb dropped. `blockedFields: []` is what a landed write looks like; a non-empty list is still a 200 (the other fields really were written) with a `message` naming what was not and a `fix`. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973. Reporting that as a clean success is the bug behind \"the description does not push to Airbnb\".  This writes to AIRBNB. To write Repull's own canonical copy — the content a later publish distributes — use `PUT /v1/listings/{id}/content` with `locale`.  Send `Idempotency-Key` to make a retry safe.  Returns `403 listing_inactive` when the listing is inactive.  **Grouped listings (Airbnb properties).** When Airbnb has grouped the listing into a property (`airbnbPropertyId` on `GET /v1/channels/airbnb/listings/{id}`), `neighborhood_overview` and `transit` belong to the property: Repull writes them there, so they apply to **every room** of it — the property keeps one copy, not one per `locale` — and writes `name`, `summary`, `space`, `access`, `interaction`, `notes` and `house_rules` to this listing in `locale`. `appliedTo` says which went where.
    # @param id [String] Repull listing id (numeric string).
    # @param airbnb_description_write_request [AirbnbDescriptionWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [AirbnbContentWriteResponse]
    def update_airbnb_listing_description(id, airbnb_description_write_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_description_with_http_info(id, airbnb_description_write_request, opts)
      data
    end

    # Update an Airbnb description for one locale
    # Write one locale&#39;s copy to the live Airbnb listing.  Airbnb keeps a SEPARATE description per locale (&#x60;PUT /v2/listing_descriptions/{listingId}/{locale}&#x60;), which is why &#x60;locale&#x60; is part of the request and not a guess: a listing can carry twelve of them, and writing Italian copy into the English row is how a translation gets lost. Only the fields you send are written; Airbnb keeps the rest. &#x60;GET /v1/channels/airbnb/listings/{id}/settings?type&#x3D;locales&#x60; lists the locales already synced for the listing.  &#x60;description&#x60; is not an accepted field: Airbnb composes the public description from the sections (&#x60;summary&#x60;, &#x60;space&#x60;, &#x60;access&#x60;, …) and ignores a directly-supplied one.  **A 200 does not by itself mean the change was applied.** Airbnb LOCKS a description field from API updates once the host edits it on Airbnb — the write returns 200, reports it as locked, and applies nothing for it. The response reports &#x60;blockedFields&#x60;: the fields YOU sent that Airbnb dropped. &#x60;blockedFields: []&#x60; is what a landed write looks like; a non-empty list is still a 200 (the other fields really were written) with a &#x60;message&#x60; naming what was not and a &#x60;fix&#x60;. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973. Reporting that as a clean success is the bug behind \&quot;the description does not push to Airbnb\&quot;.  This writes to AIRBNB. To write Repull&#39;s own canonical copy — the content a later publish distributes — use &#x60;PUT /v1/listings/{id}/content&#x60; with &#x60;locale&#x60;.  Send &#x60;Idempotency-Key&#x60; to make a retry safe.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive.  **Grouped listings (Airbnb properties).** When Airbnb has grouped the listing into a property (&#x60;airbnbPropertyId&#x60; on &#x60;GET /v1/channels/airbnb/listings/{id}&#x60;), &#x60;neighborhood_overview&#x60; and &#x60;transit&#x60; belong to the property: Repull writes them there, so they apply to **every room** of it — the property keeps one copy, not one per &#x60;locale&#x60; — and writes &#x60;name&#x60;, &#x60;summary&#x60;, &#x60;space&#x60;, &#x60;access&#x60;, &#x60;interaction&#x60;, &#x60;notes&#x60; and &#x60;house_rules&#x60; to this listing in &#x60;locale&#x60;. &#x60;appliedTo&#x60; says which went where.
    # @param id [String] Repull listing id (numeric string).
    # @param airbnb_description_write_request [AirbnbDescriptionWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(AirbnbContentWriteResponse, Integer, Hash)>] AirbnbContentWriteResponse data, response status code and response headers
    def update_airbnb_listing_description_with_http_info(id, airbnb_description_write_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_description ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_description"
      end
      # verify the required parameter 'airbnb_description_write_request' is set
      if @api_client.config.client_side_validation && airbnb_description_write_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_description_write_request' when calling AirbnbApi.update_airbnb_listing_description"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling AirbnbApi.update_airbnb_listing_description, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/descriptions'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_description_write_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbContentWriteResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_description",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_description\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update property type, quiet hours, check-in method, capacity, bedrooms, beds, bathrooms, house manual, directions, Wi-Fi or nickname
    # Change what kind of property the Airbnb listing is, how many guests it sleeps (`person_capacity`) and its `bedrooms`, `beds` and `bathrooms` (in halves: 1.5), when its quiet hours are, how the guest gets in (`check_in_option.instruction` is the arrival instructions), the house manual, directions to the property, the Wi-Fi network and password, or the listing nickname (`listing_nickname`: the internal name only the host sees in Airbnb, never shown to guests; 1-40 characters). Partial: only the fields you send are written. At least one required; an unknown field is refused by name rather than dropped.  This is the UPDATE path for fields that previously had none. `POST /v1/listings` accepts a `propertyType` when a listing is CREATED and nothing could change it afterwards, so a listing mis-typed at import stayed mis-typed; the check-in method was mirrored and never exposed at all.  **A 200 does not by itself mean the change was applied.** `property_type_category`, `property_type_group`, `check_in_option`, `house_manual`, `directions`, `wifi_network` and `wifi_password` are among the attributes Airbnb locks on some listings: the write returns 200, and Airbnb applies nothing for the locked ones. The response reports `blockedFields` — the fields YOU sent that Airbnb dropped — and `blockedFields: []` is what a landed write looks like. `GET …/details` reports the same list as `lockedFields` so you can check first.  Canonical property type (the value Repull keeps and republishes) is set with `PUT /v1/listings/{id}/content` under `details`; this endpoint writes straight to Airbnb.  Send `Idempotency-Key` to make a retry safe.  Every field Airbnb accepted is also saved to Repull’s copy, as Airbnb reads it back, so `GET …/details` returns it straight away: `listingNickname`, `personCapacity`, `bedrooms`, `beds`, `bathrooms`, `wifiNetwork`, `wifiPassword`, `houseManual` and the property and room type.  **Grouped listings (Airbnb properties).** When Airbnb has grouped the listing into a property (`airbnbPropertyId`), `house_manual` and `directions` belong to the property: Repull writes them there, so they apply to **every room** of it, and the other fields to this listing. `appliedTo` says which went where.
    # @param id [String] Repull listing id (numeric string).
    # @param airbnb_listing_details_write_request [AirbnbListingDetailsWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [AirbnbContentWriteResponse]
    def update_airbnb_listing_details(id, airbnb_listing_details_write_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_details_with_http_info(id, airbnb_listing_details_write_request, opts)
      data
    end

    # Update property type, quiet hours, check-in method, capacity, bedrooms, beds, bathrooms, house manual, directions, Wi-Fi or nickname
    # Change what kind of property the Airbnb listing is, how many guests it sleeps (&#x60;person_capacity&#x60;) and its &#x60;bedrooms&#x60;, &#x60;beds&#x60; and &#x60;bathrooms&#x60; (in halves: 1.5), when its quiet hours are, how the guest gets in (&#x60;check_in_option.instruction&#x60; is the arrival instructions), the house manual, directions to the property, the Wi-Fi network and password, or the listing nickname (&#x60;listing_nickname&#x60;: the internal name only the host sees in Airbnb, never shown to guests; 1-40 characters). Partial: only the fields you send are written. At least one required; an unknown field is refused by name rather than dropped.  This is the UPDATE path for fields that previously had none. &#x60;POST /v1/listings&#x60; accepts a &#x60;propertyType&#x60; when a listing is CREATED and nothing could change it afterwards, so a listing mis-typed at import stayed mis-typed; the check-in method was mirrored and never exposed at all.  **A 200 does not by itself mean the change was applied.** &#x60;property_type_category&#x60;, &#x60;property_type_group&#x60;, &#x60;check_in_option&#x60;, &#x60;house_manual&#x60;, &#x60;directions&#x60;, &#x60;wifi_network&#x60; and &#x60;wifi_password&#x60; are among the attributes Airbnb locks on some listings: the write returns 200, and Airbnb applies nothing for the locked ones. The response reports &#x60;blockedFields&#x60; — the fields YOU sent that Airbnb dropped — and &#x60;blockedFields: []&#x60; is what a landed write looks like. &#x60;GET …/details&#x60; reports the same list as &#x60;lockedFields&#x60; so you can check first.  Canonical property type (the value Repull keeps and republishes) is set with &#x60;PUT /v1/listings/{id}/content&#x60; under &#x60;details&#x60;; this endpoint writes straight to Airbnb.  Send &#x60;Idempotency-Key&#x60; to make a retry safe.  Every field Airbnb accepted is also saved to Repull’s copy, as Airbnb reads it back, so &#x60;GET …/details&#x60; returns it straight away: &#x60;listingNickname&#x60;, &#x60;personCapacity&#x60;, &#x60;bedrooms&#x60;, &#x60;beds&#x60;, &#x60;bathrooms&#x60;, &#x60;wifiNetwork&#x60;, &#x60;wifiPassword&#x60;, &#x60;houseManual&#x60; and the property and room type.  **Grouped listings (Airbnb properties).** When Airbnb has grouped the listing into a property (&#x60;airbnbPropertyId&#x60;), &#x60;house_manual&#x60; and &#x60;directions&#x60; belong to the property: Repull writes them there, so they apply to **every room** of it, and the other fields to this listing. &#x60;appliedTo&#x60; says which went where.
    # @param id [String] Repull listing id (numeric string).
    # @param airbnb_listing_details_write_request [AirbnbListingDetailsWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(AirbnbContentWriteResponse, Integer, Hash)>] AirbnbContentWriteResponse data, response status code and response headers
    def update_airbnb_listing_details_with_http_info(id, airbnb_listing_details_write_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_details ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_details"
      end
      # verify the required parameter 'airbnb_listing_details_write_request' is set
      if @api_client.config.client_side_validation && airbnb_listing_details_write_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_listing_details_write_request' when calling AirbnbApi.update_airbnb_listing_details"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling AirbnbApi.update_airbnb_listing_details, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/details'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_listing_details_write_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbContentWriteResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_details",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_details\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Airbnb fees
    # Set Airbnb fees by type: each fee you send replaces that type, the others are kept. The same write as `PUT …/pricing` `{ \"type\": \"fees\", \"fees\": […] }`; `amount: null` removes a fee. `fee_type` is Airbnb's (`PASS_THROUGH_CLEANING_FEE`, `PASS_THROUGH_PET_FEE`, `PASS_THROUGH_SHORT_TERM_CLEANING_FEE`, …).  The body uses Airbnb's snake_case names (`fee_type`, `amount_type`, `charge_type`, `charge_period`); the read returns the same fields camelCased. **Units:** Airbnb's units, unchanged by Repull: with `amountType` / `amount_type` `flat` the amount is in **micro-units of the listing currency** (amount × 1,000,000, so `180000000` is 180.00 in `listingCurrency`); with `percent` it is a whole percent (`10` = 10%). A 90.00 cleaning fee is `{ \"fee_type\": \"PASS_THROUGH_CLEANING_FEE\", \"amount\": 90000000, \"amount_type\": \"flat\" }`.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param update_airbnb_listing_fees_request [UpdateAirbnbListingFeesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbListingFees200Response]
    def update_airbnb_listing_fees(id, update_airbnb_listing_fees_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_fees_with_http_info(id, update_airbnb_listing_fees_request, opts)
      data
    end

    # Update Airbnb fees
    # Set Airbnb fees by type: each fee you send replaces that type, the others are kept. The same write as &#x60;PUT …/pricing&#x60; &#x60;{ \&quot;type\&quot;: \&quot;fees\&quot;, \&quot;fees\&quot;: […] }&#x60;; &#x60;amount: null&#x60; removes a fee. &#x60;fee_type&#x60; is Airbnb&#39;s (&#x60;PASS_THROUGH_CLEANING_FEE&#x60;, &#x60;PASS_THROUGH_PET_FEE&#x60;, &#x60;PASS_THROUGH_SHORT_TERM_CLEANING_FEE&#x60;, …).  The body uses Airbnb&#39;s snake_case names (&#x60;fee_type&#x60;, &#x60;amount_type&#x60;, &#x60;charge_type&#x60;, &#x60;charge_period&#x60;); the read returns the same fields camelCased. **Units:** Airbnb&#39;s units, unchanged by Repull: with &#x60;amountType&#x60; / &#x60;amount_type&#x60; &#x60;flat&#x60; the amount is in **micro-units of the listing currency** (amount × 1,000,000, so &#x60;180000000&#x60; is 180.00 in &#x60;listingCurrency&#x60;); with &#x60;percent&#x60; it is a whole percent (&#x60;10&#x60; &#x3D; 10%). A 90.00 cleaning fee is &#x60;{ \&quot;fee_type\&quot;: \&quot;PASS_THROUGH_CLEANING_FEE\&quot;, \&quot;amount\&quot;: 90000000, \&quot;amount_type\&quot;: \&quot;flat\&quot; }&#x60;.  Returns &#x60;404&#x60; when the listing has no Airbnb connection in this workspace, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param update_airbnb_listing_fees_request [UpdateAirbnbListingFeesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbListingFees200Response, Integer, Hash)>] UpdateAirbnbListingFees200Response data, response status code and response headers
    def update_airbnb_listing_fees_with_http_info(id, update_airbnb_listing_fees_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_fees ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_fees"
      end
      # verify the required parameter 'update_airbnb_listing_fees_request' is set
      if @api_client.config.client_side_validation && update_airbnb_listing_fees_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_listing_fees_request' when calling AirbnbApi.update_airbnb_listing_fees"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/fees'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_listing_fees_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbListingFees200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_fees",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_fees\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Answer Airbnb permit questions
    # Answer the regulatory permit questions for a listing — the licence or registration number a city requires to keep the listing up.  Read the questions first with `GET …/permits?source=live`. For each permit, pick one of its `flows[]` and send its `slug` as `flow_slug`; key every answer by the question's `answer_key`, and let the question's `type` decide the value field — `<type>_value`: `text_value`, `attestation_value`, `radio_value`, `dropdown_value`, `email_value`, `future_date_value`, `file_upload_value`, and so on. Answers are forwarded verbatim — nothing is defaulted or inferred, because a wrong licence number can take a listing down in a regulated city.  Send `Idempotency-Key`: a timeout here leaves you unable to tell \"never arrived\" from \"arrived, response lost\", and this is a compliance filing.  Airbnb refusing the answers (an unknown `answer_key`, a malformed licence number) is `422 airbnb_rejected` carrying Airbnb's own reason. An expired or revoked Airbnb connection is `403 connection_reauth_required`.  **Changing and removing answers.** Airbnb has no call that deletes or withdraws a submitted registration, so neither does Repull, and at least one permit is required. To change an answer Airbnb marks `answer_editable`, submit the flow again with the new answers — the latest submission replaces the previous one. When a submission fails with status `failed_recoverable`, fix it and submit again; `failed` cannot be resubmitted. Hosts can also manage this at airbnb.com/verify-listing/{listing_id}.
    # @param id [String] Repull listing id (numeric string).
    # @param airbnb_permits_write_request [AirbnbPermitsWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [UpdateAirbnbListingPermits200Response]
    def update_airbnb_listing_permits(id, airbnb_permits_write_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_permits_with_http_info(id, airbnb_permits_write_request, opts)
      data
    end

    # Answer Airbnb permit questions
    # Answer the regulatory permit questions for a listing — the licence or registration number a city requires to keep the listing up.  Read the questions first with &#x60;GET …/permits?source&#x3D;live&#x60;. For each permit, pick one of its &#x60;flows[]&#x60; and send its &#x60;slug&#x60; as &#x60;flow_slug&#x60;; key every answer by the question&#39;s &#x60;answer_key&#x60;, and let the question&#39;s &#x60;type&#x60; decide the value field — &#x60;&lt;type&gt;_value&#x60;: &#x60;text_value&#x60;, &#x60;attestation_value&#x60;, &#x60;radio_value&#x60;, &#x60;dropdown_value&#x60;, &#x60;email_value&#x60;, &#x60;future_date_value&#x60;, &#x60;file_upload_value&#x60;, and so on. Answers are forwarded verbatim — nothing is defaulted or inferred, because a wrong licence number can take a listing down in a regulated city.  Send &#x60;Idempotency-Key&#x60;: a timeout here leaves you unable to tell \&quot;never arrived\&quot; from \&quot;arrived, response lost\&quot;, and this is a compliance filing.  Airbnb refusing the answers (an unknown &#x60;answer_key&#x60;, a malformed licence number) is &#x60;422 airbnb_rejected&#x60; carrying Airbnb&#39;s own reason. An expired or revoked Airbnb connection is &#x60;403 connection_reauth_required&#x60;.  **Changing and removing answers.** Airbnb has no call that deletes or withdraws a submitted registration, so neither does Repull, and at least one permit is required. To change an answer Airbnb marks &#x60;answer_editable&#x60;, submit the flow again with the new answers — the latest submission replaces the previous one. When a submission fails with status &#x60;failed_recoverable&#x60;, fix it and submit again; &#x60;failed&#x60; cannot be resubmitted. Hosts can also manage this at airbnb.com/verify-listing/{listing_id}.
    # @param id [String] Repull listing id (numeric string).
    # @param airbnb_permits_write_request [AirbnbPermitsWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(UpdateAirbnbListingPermits200Response, Integer, Hash)>] UpdateAirbnbListingPermits200Response data, response status code and response headers
    def update_airbnb_listing_permits_with_http_info(id, airbnb_permits_write_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_permits ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_permits"
      end
      # verify the required parameter 'airbnb_permits_write_request' is set
      if @api_client.config.client_side_validation && airbnb_permits_write_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_permits_write_request' when calling AirbnbApi.update_airbnb_listing_permits"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling AirbnbApi.update_airbnb_listing_permits, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/permits'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_permits_write_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbListingPermits200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_permits",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_permits\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update an Airbnb photo
    # Change one photo's caption, its position in the tour, the room it is filed under, or its metadata. **Write-side** — calls Airbnb upstream.  Airbnb's photo endpoints are keyed by photo id alone, so the photo is proven to belong to the listing named in the path before anything is sent; a photo from another listing returns `404`, the same answer a photo that does not exist gets.  On success both stored copies are updated — the Airbnb mirror `GET /photos` serves AND the canonical photo tour behind `GET /v1/listings/{id}` — so a read straight after this write returns the new value instead of waiting for the next sync. `stored` says whether that succeeded; `false` means Airbnb accepted the change but our copy will only catch up at the next sync.  To move several photos at once use `PUT /photos/order`: it is one call instead of N, it validates the whole order before writing anything, and it reports exactly what landed if Airbnb refuses part-way.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param update_airbnb_listing_photo_request [UpdateAirbnbListingPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbListingPhoto200Response]
    def update_airbnb_listing_photo(id, update_airbnb_listing_photo_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_photo_with_http_info(id, update_airbnb_listing_photo_request, opts)
      data
    end

    # Update an Airbnb photo
    # Change one photo&#39;s caption, its position in the tour, the room it is filed under, or its metadata. **Write-side** — calls Airbnb upstream.  Airbnb&#39;s photo endpoints are keyed by photo id alone, so the photo is proven to belong to the listing named in the path before anything is sent; a photo from another listing returns &#x60;404&#x60;, the same answer a photo that does not exist gets.  On success both stored copies are updated — the Airbnb mirror &#x60;GET /photos&#x60; serves AND the canonical photo tour behind &#x60;GET /v1/listings/{id}&#x60; — so a read straight after this write returns the new value instead of waiting for the next sync. &#x60;stored&#x60; says whether that succeeded; &#x60;false&#x60; means Airbnb accepted the change but our copy will only catch up at the next sync.  To move several photos at once use &#x60;PUT /photos/order&#x60;: it is one call instead of N, it validates the whole order before writing anything, and it reports exactly what landed if Airbnb refuses part-way.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param update_airbnb_listing_photo_request [UpdateAirbnbListingPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbListingPhoto200Response, Integer, Hash)>] UpdateAirbnbListingPhoto200Response data, response status code and response headers
    def update_airbnb_listing_photo_with_http_info(id, update_airbnb_listing_photo_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_photo"
      end
      # verify the required parameter 'update_airbnb_listing_photo_request' is set
      if @api_client.config.client_side_validation && update_airbnb_listing_photo_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_listing_photo_request' when calling AirbnbApi.update_airbnb_listing_photo"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_listing_photo_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbListingPhoto200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Airbnb pricing
    # Push pricing changes to Airbnb. The `type` discriminator selects the sub-resource (model, standard settings, LOS, rate-plan, fees, currency, rule, or per-date `calendar`). `type: \"calendar\"` carries the full per-date restriction set — nightly price, min/max nights, closed-to-arrival, closed-to-departure, and stop-sell (`availability: \"unavailable\"`).   **`type: \"standard\"` changes only the fields you send.** `{\"type\":\"standard\",\"settings\":{\"guests_included\":2,\"price_per_extra_person\":10}}` sets those two and leaves every other setting as Airbnb holds it; there is no need to GET first. Airbnb's snake_case names and the camelCase names GET returns are both accepted, read-only fields (`host_fee_percent`, `guest_fee_percent`, `airbnb_collected_taxes`, ids, timestamps) are dropped, and a field equal to what GET returns is not re-sent. Lists inside it are sent whole: `default_pricing_rules` (early-bird `BOOKED_BEYOND_AT_LEAST_X_DAYS`, last-minute `BOOKED_WITHIN_AT_MOST_X_DAYS`, length of stay `STAYED_AT_LEAST_X_DAYS` with `threshold_one` 7 for weekly and 28 for monthly) and `pass_through_taxes` are what Airbnb keeps, so to change or delete one rule send the list with it changed or left out, and `[]` removes them all. The answer is Airbnb's, `{}` with 200 (`{\"updated\":false,\"unchanged\":true}` when nothing differed and nothing was sent); to see what Airbnb kept, `POST /v1/listings/{id}/pull/airbnb` and GET again. `type: \"fees\"` with `fees` merges by fee type (see the `fees` field); `type: \"rate-plan\"` replaces the whole rate-plan settings object.  **`type: \"calendar\"` is deprecated** — use `PUT /v1/availability/{id}` with `channels: [\"airbnb\"]` and `operations[]` (each with its own dates and values), which this type is now an alias of: same write, same answer. `availability: \"default\"` is still taken: the night is opened and the push applies the listing's own rules (booking window, advance notice). The settings types (`model`, `standard`, `los`, `rate-plan`, `fees`, `currency`, `rule`) are not deprecated.  `{id}` is the **Repull listing id** (from `GET /v1/properties` or `GET /v1/channels/airbnb/listings`), not the Airbnb listing id — Repull translates it before calling Airbnb.  The body is validated before anything reaches Airbnb: a malformed body is `422 invalid_params` naming the `field`. Calendar operations accept only the documented fields.  **Blocking dates:** Airbnb requires a `busy_subtype` whenever `availability` is `\"unavailable\"`. If an operation leaves it out, Repull sends `busy_subtype: \"BLOCKED_BY_HOST\"`; send `\"OUTSIDE_RESERVATION\"` for dates held by a booking made on another channel.  **Errors:** `403 listing_not_api_connected` — Airbnb was never told to sync this listing (its `syncCategory` is `none`); reconnect the Airbnb account with Full access (the import that follows switches every listing on) or use the `relist` action on `POST /v1/channels/airbnb/listings/{id}`; there is no setting for it in Airbnb. `403 connection_reauth_required` — Airbnb no longer accepts the connection at all (reconnect; retrying won't help). `403 listing_inactive` — the listing is inactive. `404 not_found` — no Airbnb-connected listing with this id in the workspace. `422 airbnb_rejected` — Airbnb refused the change; `message` carries its reason. `422 airbnb_pricing_model_required` — Airbnb has no pricing model set for the listing; set one with `PUT /v1/channels/airbnb/listings/{id}/pricing` `{\"type\":\"model\",\"modelType\":\"STANDARD\"}` and retry. On Full access a `type: \"calendar\"` write sets STANDARD itself when Airbnb reports no model and retries once; the response then carries `pricingModelSet: \"STANDARD\"` and a `warning`. `429 airbnb_rate_limited` — back off. `502 airbnb_error` — Airbnb outage or timeout; retry.  **Nights a reservation holds** (from any channel) are never opened, on Airbnb or in Repull's calendar: the rest of the operation (price, stay rules) is applied. Each such night is listed in `keptClosed` with the reservation, and `warning` is set. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).
    # @param id [String] 
    # @param airbnb_pricing_write_request [AirbnbPricingWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @return [AirbnbCalendarWriteResult]
    def update_airbnb_listing_pricing(id, airbnb_pricing_write_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_pricing_with_http_info(id, airbnb_pricing_write_request, opts)
      data
    end

    # Update Airbnb pricing
    # Push pricing changes to Airbnb. The &#x60;type&#x60; discriminator selects the sub-resource (model, standard settings, LOS, rate-plan, fees, currency, rule, or per-date &#x60;calendar&#x60;). &#x60;type: \&quot;calendar\&quot;&#x60; carries the full per-date restriction set — nightly price, min/max nights, closed-to-arrival, closed-to-departure, and stop-sell (&#x60;availability: \&quot;unavailable\&quot;&#x60;).   **&#x60;type: \&quot;standard\&quot;&#x60; changes only the fields you send.** &#x60;{\&quot;type\&quot;:\&quot;standard\&quot;,\&quot;settings\&quot;:{\&quot;guests_included\&quot;:2,\&quot;price_per_extra_person\&quot;:10}}&#x60; sets those two and leaves every other setting as Airbnb holds it; there is no need to GET first. Airbnb&#39;s snake_case names and the camelCase names GET returns are both accepted, read-only fields (&#x60;host_fee_percent&#x60;, &#x60;guest_fee_percent&#x60;, &#x60;airbnb_collected_taxes&#x60;, ids, timestamps) are dropped, and a field equal to what GET returns is not re-sent. Lists inside it are sent whole: &#x60;default_pricing_rules&#x60; (early-bird &#x60;BOOKED_BEYOND_AT_LEAST_X_DAYS&#x60;, last-minute &#x60;BOOKED_WITHIN_AT_MOST_X_DAYS&#x60;, length of stay &#x60;STAYED_AT_LEAST_X_DAYS&#x60; with &#x60;threshold_one&#x60; 7 for weekly and 28 for monthly) and &#x60;pass_through_taxes&#x60; are what Airbnb keeps, so to change or delete one rule send the list with it changed or left out, and &#x60;[]&#x60; removes them all. The answer is Airbnb&#39;s, &#x60;{}&#x60; with 200 (&#x60;{\&quot;updated\&quot;:false,\&quot;unchanged\&quot;:true}&#x60; when nothing differed and nothing was sent); to see what Airbnb kept, &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; and GET again. &#x60;type: \&quot;fees\&quot;&#x60; with &#x60;fees&#x60; merges by fee type (see the &#x60;fees&#x60; field); &#x60;type: \&quot;rate-plan\&quot;&#x60; replaces the whole rate-plan settings object.  **&#x60;type: \&quot;calendar\&quot;&#x60; is deprecated** — use &#x60;PUT /v1/availability/{id}&#x60; with &#x60;channels: [\&quot;airbnb\&quot;]&#x60; and &#x60;operations[]&#x60; (each with its own dates and values), which this type is now an alias of: same write, same answer. &#x60;availability: \&quot;default\&quot;&#x60; is still taken: the night is opened and the push applies the listing&#39;s own rules (booking window, advance notice). The settings types (&#x60;model&#x60;, &#x60;standard&#x60;, &#x60;los&#x60;, &#x60;rate-plan&#x60;, &#x60;fees&#x60;, &#x60;currency&#x60;, &#x60;rule&#x60;) are not deprecated.  &#x60;{id}&#x60; is the **Repull listing id** (from &#x60;GET /v1/properties&#x60; or &#x60;GET /v1/channels/airbnb/listings&#x60;), not the Airbnb listing id — Repull translates it before calling Airbnb.  The body is validated before anything reaches Airbnb: a malformed body is &#x60;422 invalid_params&#x60; naming the &#x60;field&#x60;. Calendar operations accept only the documented fields.  **Blocking dates:** Airbnb requires a &#x60;busy_subtype&#x60; whenever &#x60;availability&#x60; is &#x60;\&quot;unavailable\&quot;&#x60;. If an operation leaves it out, Repull sends &#x60;busy_subtype: \&quot;BLOCKED_BY_HOST\&quot;&#x60;; send &#x60;\&quot;OUTSIDE_RESERVATION\&quot;&#x60; for dates held by a booking made on another channel.  **Errors:** &#x60;403 listing_not_api_connected&#x60; — Airbnb was never told to sync this listing (its &#x60;syncCategory&#x60; is &#x60;none&#x60;); reconnect the Airbnb account with Full access (the import that follows switches every listing on) or use the &#x60;relist&#x60; action on &#x60;POST /v1/channels/airbnb/listings/{id}&#x60;; there is no setting for it in Airbnb. &#x60;403 connection_reauth_required&#x60; — Airbnb no longer accepts the connection at all (reconnect; retrying won&#39;t help). &#x60;403 listing_inactive&#x60; — the listing is inactive. &#x60;404 not_found&#x60; — no Airbnb-connected listing with this id in the workspace. &#x60;422 airbnb_rejected&#x60; — Airbnb refused the change; &#x60;message&#x60; carries its reason. &#x60;422 airbnb_pricing_model_required&#x60; — Airbnb has no pricing model set for the listing; set one with &#x60;PUT /v1/channels/airbnb/listings/{id}/pricing&#x60; &#x60;{\&quot;type\&quot;:\&quot;model\&quot;,\&quot;modelType\&quot;:\&quot;STANDARD\&quot;}&#x60; and retry. On Full access a &#x60;type: \&quot;calendar\&quot;&#x60; write sets STANDARD itself when Airbnb reports no model and retries once; the response then carries &#x60;pricingModelSet: \&quot;STANDARD\&quot;&#x60; and a &#x60;warning&#x60;. &#x60;429 airbnb_rate_limited&#x60; — back off. &#x60;502 airbnb_error&#x60; — Airbnb outage or timeout; retry.  **Nights a reservation holds** (from any channel) are never opened, on Airbnb or in Repull&#39;s calendar: the rest of the operation (price, stay rules) is applied. Each such night is listed in &#x60;keptClosed&#x60; with the reservation, and &#x60;warning&#x60; is set. To release a booked night, cancel the reservation: &#x60;POST /v1/reservations/{id}/cancel&#x60; (with &#x60;scope: \&quot;repull\&quot;&#x60; for a channel booking).
    # @param id [String] 
    # @param airbnb_pricing_write_request [AirbnbPricingWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbCalendarWriteResult, Integer, Hash)>] AirbnbCalendarWriteResult data, response status code and response headers
    def update_airbnb_listing_pricing_with_http_info(id, airbnb_pricing_write_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_pricing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_pricing"
      end
      # verify the required parameter 'airbnb_pricing_write_request' is set
      if @api_client.config.client_side_validation && airbnb_pricing_write_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_pricing_write_request' when calling AirbnbApi.update_airbnb_listing_pricing"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/pricing'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_pricing_write_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbCalendarWriteResult'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update an Airbnb room
    # Change a room's type, number, privacy or sleeping arrangement. **Write-side** — calls Airbnb upstream. Pass the Airbnb-side room id as `?roomId=` and send only the fields you want to change.  `beds` REPLACES the room's whole arrangement — that is Airbnb's semantics for the field — so send every bed the room has, not just the changed one.  Airbnb's room endpoints are keyed by room id alone, so the room is proven to belong to the listing named in the path before anything is sent; a room from another listing returns `404`, the same answer a room that does not exist gets.  On success both stored copies are rebuilt to match, so a read straight after this write returns the new arrangement. `stored` says whether that succeeded.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param room_id [String] Airbnb-side room id to update.
    # @param update_airbnb_listing_room_request [UpdateAirbnbListingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbListingRoom200Response]
    def update_airbnb_listing_room(id, room_id, update_airbnb_listing_room_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_room_with_http_info(id, room_id, update_airbnb_listing_room_request, opts)
      data
    end

    # Update an Airbnb room
    # Change a room&#39;s type, number, privacy or sleeping arrangement. **Write-side** — calls Airbnb upstream. Pass the Airbnb-side room id as &#x60;?roomId&#x3D;&#x60; and send only the fields you want to change.  &#x60;beds&#x60; REPLACES the room&#39;s whole arrangement — that is Airbnb&#39;s semantics for the field — so send every bed the room has, not just the changed one.  Airbnb&#39;s room endpoints are keyed by room id alone, so the room is proven to belong to the listing named in the path before anything is sent; a room from another listing returns &#x60;404&#x60;, the same answer a room that does not exist gets.  On success both stored copies are rebuilt to match, so a read straight after this write returns the new arrangement. &#x60;stored&#x60; says whether that succeeded.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] Repull listing id (numeric string).
    # @param room_id [String] Airbnb-side room id to update.
    # @param update_airbnb_listing_room_request [UpdateAirbnbListingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbListingRoom200Response, Integer, Hash)>] UpdateAirbnbListingRoom200Response data, response status code and response headers
    def update_airbnb_listing_room_with_http_info(id, room_id, update_airbnb_listing_room_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_room ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_room"
      end
      # verify the required parameter 'room_id' is set
      if @api_client.config.client_side_validation && room_id.nil?
        fail ArgumentError, "Missing the required parameter 'room_id' when calling AirbnbApi.update_airbnb_listing_room"
      end
      # verify the required parameter 'update_airbnb_listing_room_request' is set
      if @api_client.config.client_side_validation && update_airbnb_listing_room_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_listing_room_request' when calling AirbnbApi.update_airbnb_listing_room"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'roomId'] = room_id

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_listing_room_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbListingRoom200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_room",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_room\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update guest-safety disclosures
    # Declare or retract the guest-safety disclosures on the live Airbnb listing.  **This is a MERGE, not a replacement.** Airbnb keeps one value per disclosure type: a type you leave out keeps the value it has, and to retract one you send it with `value: false`. A full replacement would let a partial request silently un-declare a security camera — a guest-safety statement, not a preference.  Only the disclosures are sent upstream. The same Airbnb endpoint carries the cancellation policy and instant-book settings, and this endpoint never touches them.  Send `Idempotency-Key` to make a retry safe.  Airbnb refusing the change is `422 airbnb_rejected` with Airbnb's own reason; an expired or revoked connection is `403 connection_reauth_required`.
    # @param id [String] Repull listing id (numeric string).
    # @param airbnb_safety_disclosures_write_request [AirbnbSafetyDisclosuresWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [UpdateAirbnbListingSafetyDisclosures200Response]
    def update_airbnb_listing_safety_disclosures(id, airbnb_safety_disclosures_write_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_safety_disclosures_with_http_info(id, airbnb_safety_disclosures_write_request, opts)
      data
    end

    # Update guest-safety disclosures
    # Declare or retract the guest-safety disclosures on the live Airbnb listing.  **This is a MERGE, not a replacement.** Airbnb keeps one value per disclosure type: a type you leave out keeps the value it has, and to retract one you send it with &#x60;value: false&#x60;. A full replacement would let a partial request silently un-declare a security camera — a guest-safety statement, not a preference.  Only the disclosures are sent upstream. The same Airbnb endpoint carries the cancellation policy and instant-book settings, and this endpoint never touches them.  Send &#x60;Idempotency-Key&#x60; to make a retry safe.  Airbnb refusing the change is &#x60;422 airbnb_rejected&#x60; with Airbnb&#39;s own reason; an expired or revoked connection is &#x60;403 connection_reauth_required&#x60;.
    # @param id [String] Repull listing id (numeric string).
    # @param airbnb_safety_disclosures_write_request [AirbnbSafetyDisclosuresWriteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(UpdateAirbnbListingSafetyDisclosures200Response, Integer, Hash)>] UpdateAirbnbListingSafetyDisclosures200Response data, response status code and response headers
    def update_airbnb_listing_safety_disclosures_with_http_info(id, airbnb_safety_disclosures_write_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_safety_disclosures ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_safety_disclosures"
      end
      # verify the required parameter 'airbnb_safety_disclosures_write_request' is set
      if @api_client.config.client_side_validation && airbnb_safety_disclosures_write_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_safety_disclosures_write_request' when calling AirbnbApi.update_airbnb_listing_safety_disclosures"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling AirbnbApi.update_airbnb_listing_safety_disclosures, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/safety-disclosures'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_safety_disclosures_write_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbListingSafetyDisclosures200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_safety_disclosures",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_safety_disclosures\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Turn Airbnb Seamless Entry on or off, or set the backup instruction
    # Change Airbnb Seamless Entry for one listing. Send at least one of:  - `enabled`: `true` sends the lock setup and the backup entry instruction to Airbnb and reads it back (`status: synced`); `false` removes it on Airbnb (`status: disabled`). - `backupEntryInstruction`: how the guest gets in when the smart lock does not work. Airbnb requires one before Seamless Entry can be turned on. When Seamless Entry is on, the new instruction is sent to Airbnb right after.  When both are sent, the backup instruction is saved first. Answers the listing's Seamless Entry state, as `GET` does.  **Airbnb must enable it first.** Airbnb enables Seamless Entry per partner app and per host. Until it has, every change answers `409 seamless_entry_not_enabled` and `status` stays `not_enabled` or `disabled` — nothing is sent to Airbnb.  Errors: `404 seamless_entry_no_airbnb_link` (the listing is not connected to Airbnb), `409 seamless_entry_not_enabled` (Airbnb has not enabled Seamless Entry for this partner app and host yet), `409 seamless_entry_read_only_connection` (the Airbnb account is connected read-only), `422 seamless_entry_no_lock` (no smart lock is connected to the listing), `422 seamless_entry_backup_instruction_missing` (no backup entry instruction), `502 seamless_entry_airbnb_failed` (Airbnb did not accept the change; retry).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-seamless-entry
    # @param id [Integer] Listing ID
    # @param airbnb_seamless_entry_update_request [AirbnbSeamlessEntryUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [AirbnbSeamlessEntryResponse]
    def update_airbnb_listing_seamless_entry(id, airbnb_seamless_entry_update_request, opts = {})
      data, _status_code, _headers = update_airbnb_listing_seamless_entry_with_http_info(id, airbnb_seamless_entry_update_request, opts)
      data
    end

    # Turn Airbnb Seamless Entry on or off, or set the backup instruction
    # Change Airbnb Seamless Entry for one listing. Send at least one of:  - &#x60;enabled&#x60;: &#x60;true&#x60; sends the lock setup and the backup entry instruction to Airbnb and reads it back (&#x60;status: synced&#x60;); &#x60;false&#x60; removes it on Airbnb (&#x60;status: disabled&#x60;). - &#x60;backupEntryInstruction&#x60;: how the guest gets in when the smart lock does not work. Airbnb requires one before Seamless Entry can be turned on. When Seamless Entry is on, the new instruction is sent to Airbnb right after.  When both are sent, the backup instruction is saved first. Answers the listing&#39;s Seamless Entry state, as &#x60;GET&#x60; does.  **Airbnb must enable it first.** Airbnb enables Seamless Entry per partner app and per host. Until it has, every change answers &#x60;409 seamless_entry_not_enabled&#x60; and &#x60;status&#x60; stays &#x60;not_enabled&#x60; or &#x60;disabled&#x60; — nothing is sent to Airbnb.  Errors: &#x60;404 seamless_entry_no_airbnb_link&#x60; (the listing is not connected to Airbnb), &#x60;409 seamless_entry_not_enabled&#x60; (Airbnb has not enabled Seamless Entry for this partner app and host yet), &#x60;409 seamless_entry_read_only_connection&#x60; (the Airbnb account is connected read-only), &#x60;422 seamless_entry_no_lock&#x60; (no smart lock is connected to the listing), &#x60;422 seamless_entry_backup_instruction_missing&#x60; (no backup entry instruction), &#x60;502 seamless_entry_airbnb_failed&#x60; (Airbnb did not accept the change; retry).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-seamless-entry
    # @param id [Integer] Listing ID
    # @param airbnb_seamless_entry_update_request [AirbnbSeamlessEntryUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AirbnbSeamlessEntryResponse, Integer, Hash)>] AirbnbSeamlessEntryResponse data, response status code and response headers
    def update_airbnb_listing_seamless_entry_with_http_info(id, airbnb_seamless_entry_update_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_listing_seamless_entry ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_listing_seamless_entry"
      end
      # verify the required parameter 'airbnb_seamless_entry_update_request' is set
      if @api_client.config.client_side_validation && airbnb_seamless_entry_update_request.nil?
        fail ArgumentError, "Missing the required parameter 'airbnb_seamless_entry_update_request' when calling AirbnbApi.update_airbnb_listing_seamless_entry"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/seamless-entry'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(airbnb_seamless_entry_update_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AirbnbSeamlessEntryResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_listing_seamless_entry",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_listing_seamless_entry\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Edit / react to / mark an Airbnb message
    # Act on a single message in an Airbnb thread. **Write-side** — calls Airbnb upstream. The `action` discriminator selects the operation:  - `edit` — replace message text (requires `message`). - `unsend` — retract the message. - `read` — mark the message as read on Airbnb, as the host. Airbnb accepts it (it has been used in production); whether and when the guest sees it as read is up to Airbnb and is not confirmed yet. Your side's read state on each guest message is `hostReadAt` on `GET /v1/conversations/{id}/messages`. - `react` — add a reaction (requires `reaction`, e.g. `\"👍\"`). Airbnb decides which reactions it accepts: a refusal is `422 reaction_not_supported` naming the field, with Airbnb's reason. Removing a reaction is not available yet.  Reactions and read receipts from the guest's side arrive on each message (`reactions`, `readAt`) and as the `reservation.message.reaction` and `reservation.message.read` webhooks.  Requires a connected Airbnb host, else `404 no_connection`.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param thread_id [String] Airbnb thread id.
    # @param message_id [String] Airbnb message id within the thread.
    # @param update_airbnb_message_request [UpdateAirbnbMessageRequest] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def update_airbnb_message(thread_id, message_id, update_airbnb_message_request, opts = {})
      update_airbnb_message_with_http_info(thread_id, message_id, update_airbnb_message_request, opts)
      nil
    end

    # Edit / react to / mark an Airbnb message
    # Act on a single message in an Airbnb thread. **Write-side** — calls Airbnb upstream. The &#x60;action&#x60; discriminator selects the operation:  - &#x60;edit&#x60; — replace message text (requires &#x60;message&#x60;). - &#x60;unsend&#x60; — retract the message. - &#x60;read&#x60; — mark the message as read on Airbnb, as the host. Airbnb accepts it (it has been used in production); whether and when the guest sees it as read is up to Airbnb and is not confirmed yet. Your side&#39;s read state on each guest message is &#x60;hostReadAt&#x60; on &#x60;GET /v1/conversations/{id}/messages&#x60;. - &#x60;react&#x60; — add a reaction (requires &#x60;reaction&#x60;, e.g. &#x60;\&quot;👍\&quot;&#x60;). Airbnb decides which reactions it accepts: a refusal is &#x60;422 reaction_not_supported&#x60; naming the field, with Airbnb&#39;s reason. Removing a reaction is not available yet.  Reactions and read receipts from the guest&#39;s side arrive on each message (&#x60;reactions&#x60;, &#x60;readAt&#x60;) and as the &#x60;reservation.message.reaction&#x60; and &#x60;reservation.message.read&#x60; webhooks.  Requires a connected Airbnb host, else &#x60;404 no_connection&#x60;.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param thread_id [String] Airbnb thread id.
    # @param message_id [String] Airbnb message id within the thread.
    # @param update_airbnb_message_request [UpdateAirbnbMessageRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def update_airbnb_message_with_http_info(thread_id, message_id, update_airbnb_message_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_message ...'
      end
      # verify the required parameter 'thread_id' is set
      if @api_client.config.client_side_validation && thread_id.nil?
        fail ArgumentError, "Missing the required parameter 'thread_id' when calling AirbnbApi.update_airbnb_message"
      end
      # verify the required parameter 'message_id' is set
      if @api_client.config.client_side_validation && message_id.nil?
        fail ArgumentError, "Missing the required parameter 'message_id' when calling AirbnbApi.update_airbnb_message"
      end
      # verify the required parameter 'update_airbnb_message_request' is set
      if @api_client.config.client_side_validation && update_airbnb_message_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_message_request' when calling AirbnbApi.update_airbnb_message"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/messaging/{threadId}/messages/{messageId}'.sub('{threadId}', CGI.escape(thread_id.to_s)).sub('{messageId}', CGI.escape(message_id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_message_request)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_message",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_message\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update an Airbnb multi-unit property
    # Partial update: only the fields you send change, and every room of the property takes the change. Fields: `name`, `checkIn`, `checkOut`, `instantBook`, `cancellation` (the same shapes as `PUT /v1/channels/airbnb/listings/{id}/booking-settings`), `houseRules`, `location`, `descriptions` and `spaces` (the whole list as it should be). The response carries `appliedTo.property` and the property read back.  A cancellation policy the property may not use is `422 invalid_params` with `valid_values` (see `attributes.cancellation.eligibleShortStayPolicies`); nothing is written.  **Room amenities are refused** (`422 room_amenity_on_property`): Airbnb stores amenities sent to a property as the building's. Set a room's amenities on the listing.  **Instant Book:** a property with rooms connected through an API can stay on Instant Book even when you turn it off, unless the connection is allowed Request to Book by Airbnb. Repull reads it back and adds `instant_book_required_for_api_rooms` to `warnings` when Airbnb kept it on.  Needs a Full access Airbnb connection.
    # @param id [String] The Airbnb property id (&#x60;propertyId&#x60; from &#x60;create-property&#x60;), or the hotel id &#x60;airbnb:&lt;propertyId&gt;&#x60; from &#x60;GET /v1/hotels&#x60;.
    # @param update_airbnb_property_request [UpdateAirbnbPropertyRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAirbnbProperty200Response]
    def update_airbnb_property(id, update_airbnb_property_request, opts = {})
      data, _status_code, _headers = update_airbnb_property_with_http_info(id, update_airbnb_property_request, opts)
      data
    end

    # Update an Airbnb multi-unit property
    # Partial update: only the fields you send change, and every room of the property takes the change. Fields: &#x60;name&#x60;, &#x60;checkIn&#x60;, &#x60;checkOut&#x60;, &#x60;instantBook&#x60;, &#x60;cancellation&#x60; (the same shapes as &#x60;PUT /v1/channels/airbnb/listings/{id}/booking-settings&#x60;), &#x60;houseRules&#x60;, &#x60;location&#x60;, &#x60;descriptions&#x60; and &#x60;spaces&#x60; (the whole list as it should be). The response carries &#x60;appliedTo.property&#x60; and the property read back.  A cancellation policy the property may not use is &#x60;422 invalid_params&#x60; with &#x60;valid_values&#x60; (see &#x60;attributes.cancellation.eligibleShortStayPolicies&#x60;); nothing is written.  **Room amenities are refused** (&#x60;422 room_amenity_on_property&#x60;): Airbnb stores amenities sent to a property as the building&#39;s. Set a room&#39;s amenities on the listing.  **Instant Book:** a property with rooms connected through an API can stay on Instant Book even when you turn it off, unless the connection is allowed Request to Book by Airbnb. Repull reads it back and adds &#x60;instant_book_required_for_api_rooms&#x60; to &#x60;warnings&#x60; when Airbnb kept it on.  Needs a Full access Airbnb connection.
    # @param id [String] The Airbnb property id (&#x60;propertyId&#x60; from &#x60;create-property&#x60;), or the hotel id &#x60;airbnb:&lt;propertyId&gt;&#x60; from &#x60;GET /v1/hotels&#x60;.
    # @param update_airbnb_property_request [UpdateAirbnbPropertyRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAirbnbProperty200Response, Integer, Hash)>] UpdateAirbnbProperty200Response data, response status code and response headers
    def update_airbnb_property_with_http_info(id, update_airbnb_property_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_property ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_property"
      end
      pattern = Regexp.new(/^(airbnb:)?\d+$/)
      if @api_client.config.client_side_validation && id !~ pattern
        fail ArgumentError, "invalid value for 'id' when calling AirbnbApi.update_airbnb_property, must conform to the pattern #{pattern}."
      end

      # verify the required parameter 'update_airbnb_property_request' is set
      if @api_client.config.client_side_validation && update_airbnb_property_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_property_request' when calling AirbnbApi.update_airbnb_property"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/properties/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_property_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAirbnbProperty200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_property",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_property\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update an Airbnb property photo
    # The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (`/v1/channels/airbnb/listings/{id}/photos`), and a room needs its own photos even when the property has a full set.  Change one photo's `caption`, `collection` or `position` (1 = first; position 1 of `overview` is the cover). Returns every photo afterwards. Needs Full access.
    # @param id [String] The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;.
    # @param update_airbnb_property_photo_request [UpdateAirbnbPropertyPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @return [AddAirbnbPropertyPhotos201Response]
    def update_airbnb_property_photo(id, update_airbnb_property_photo_request, opts = {})
      data, _status_code, _headers = update_airbnb_property_photo_with_http_info(id, update_airbnb_property_photo_request, opts)
      data
    end

    # Update an Airbnb property photo
    # The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (&#x60;/v1/channels/airbnb/listings/{id}/photos&#x60;), and a room needs its own photos even when the property has a full set.  Change one photo&#39;s &#x60;caption&#x60;, &#x60;collection&#x60; or &#x60;position&#x60; (1 &#x3D; first; position 1 of &#x60;overview&#x60; is the cover). Returns every photo afterwards. Needs Full access.
    # @param id [String] The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;.
    # @param update_airbnb_property_photo_request [UpdateAirbnbPropertyPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(AddAirbnbPropertyPhotos201Response, Integer, Hash)>] AddAirbnbPropertyPhotos201Response data, response status code and response headers
    def update_airbnb_property_photo_with_http_info(id, update_airbnb_property_photo_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.update_airbnb_property_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.update_airbnb_property_photo"
      end
      pattern = Regexp.new(/^(airbnb:)?\d+$/)
      if @api_client.config.client_side_validation && id !~ pattern
        fail ArgumentError, "invalid value for 'id' when calling AirbnbApi.update_airbnb_property_photo, must conform to the pattern #{pattern}."
      end

      # verify the required parameter 'update_airbnb_property_photo_request' is set
      if @api_client.config.client_side_validation && update_airbnb_property_photo_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_airbnb_property_photo_request' when calling AirbnbApi.update_airbnb_property_photo"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/properties/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_airbnb_property_photo_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AddAirbnbPropertyPhotos201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.update_airbnb_property_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#update_airbnb_property_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Upload Airbnb listing contract file
    # Upload the rental agreement for one language. Repull downloads the PDF from `fileUrl` (public `https://`, 10 MB max, PDF only — read from the file itself), uploads it to Airbnb and answers `202` with `state: \"in_review\"`: Airbnb checks every file (about a minute) before guests see it. Repull follows the check and sends `listing.contract.status_changed` with `active`, `failed` or `check_timed_out`.  - **The listing's first file needs `reasons`.** Without them the request is refused before anything is sent to Airbnb. - **Another language** adds a file; reasons are optional (when sent, they replace the contract's reasons). - **The same language again** replaces the file: the current one stays live until the new one passes the check (`replacesActiveFile: true`). - The file must be a blank template: no guest names or other personal information.  Needs Full access. Send an `Idempotency-Key` to retry safely.  Guide: https://repull.dev/docs/channels/airbnb/contracts.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param locale [String] The language of the file: &#x60;en&#x60;, &#x60;fr&#x60;, &#x60;de&#x60;, &#x60;pt-BR&#x60;… One file per language; guests see the one in their language.
    # @param upload_airbnb_listing_contract_request [UploadAirbnbListingContractRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UploadAirbnbListingContract202Response]
    def upload_airbnb_listing_contract(id, locale, upload_airbnb_listing_contract_request, opts = {})
      data, _status_code, _headers = upload_airbnb_listing_contract_with_http_info(id, locale, upload_airbnb_listing_contract_request, opts)
      data
    end

    # Upload Airbnb listing contract file
    # Upload the rental agreement for one language. Repull downloads the PDF from &#x60;fileUrl&#x60; (public &#x60;https://&#x60;, 10 MB max, PDF only — read from the file itself), uploads it to Airbnb and answers &#x60;202&#x60; with &#x60;state: \&quot;in_review\&quot;&#x60;: Airbnb checks every file (about a minute) before guests see it. Repull follows the check and sends &#x60;listing.contract.status_changed&#x60; with &#x60;active&#x60;, &#x60;failed&#x60; or &#x60;check_timed_out&#x60;.  - **The listing&#39;s first file needs &#x60;reasons&#x60;.** Without them the request is refused before anything is sent to Airbnb. - **Another language** adds a file; reasons are optional (when sent, they replace the contract&#39;s reasons). - **The same language again** replaces the file: the current one stays live until the new one passes the check (&#x60;replacesActiveFile: true&#x60;). - The file must be a blank template: no guest names or other personal information.  Needs Full access. Send an &#x60;Idempotency-Key&#x60; to retry safely.  Guide: https://repull.dev/docs/channels/airbnb/contracts.
    # @param id [String] Repull listing id (numeric string), not the Airbnb listing id.
    # @param locale [String] The language of the file: &#x60;en&#x60;, &#x60;fr&#x60;, &#x60;de&#x60;, &#x60;pt-BR&#x60;… One file per language; guests see the one in their language.
    # @param upload_airbnb_listing_contract_request [UploadAirbnbListingContractRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UploadAirbnbListingContract202Response, Integer, Hash)>] UploadAirbnbListingContract202Response data, response status code and response headers
    def upload_airbnb_listing_contract_with_http_info(id, locale, upload_airbnb_listing_contract_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.upload_airbnb_listing_contract ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.upload_airbnb_listing_contract"
      end
      # verify the required parameter 'locale' is set
      if @api_client.config.client_side_validation && locale.nil?
        fail ArgumentError, "Missing the required parameter 'locale' when calling AirbnbApi.upload_airbnb_listing_contract"
      end
      # verify the required parameter 'upload_airbnb_listing_contract_request' is set
      if @api_client.config.client_side_validation && upload_airbnb_listing_contract_request.nil?
        fail ArgumentError, "Missing the required parameter 'upload_airbnb_listing_contract_request' when calling AirbnbApi.upload_airbnb_listing_contract"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/contracts/{locale}'.sub('{id}', CGI.escape(id.to_s)).sub('{locale}', CGI.escape(locale.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(upload_airbnb_listing_contract_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UploadAirbnbListingContract202Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.upload_airbnb_listing_contract",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#upload_airbnb_listing_contract\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Upload photos to Airbnb
    # Upload one or more photos to an Airbnb listing.  `image` is base64 image DATA, not a url — a `data:image/jpeg;base64,…` prefix is accepted and stripped, and the decoded image must be under 25 MB. (This operation previously documented public image urls that Airbnb would fetch. It never did: a url arrived at Airbnb as a ~60-byte image.)  The answer is `201` with one entry per uploaded photo, in the order sent, each carrying the new photo's `id` — the `photo_id` that `PATCH /photos`, `PUT /photos/order`, `PUT /photos/cover` and `DELETE /photos` take, and the `photoAirbnbId` that `GET /photos` shows. `room_id` (`roomId` from `GET /rooms`) files the photo under that room on upload; the answer shows it as `roomId`. `existing: true` means Airbnb already had this exact image on the listing, so no copy was made and `id` is that photo's. When a requested `sort_order` could not be set, the photo is still uploaded and its entry carries `sortOrderError` with Airbnb's reason. The uploaded photos appear in `GET /photos` after the next sync; caption, order and room can be changed straight away with `PATCH /photos`, `PUT /photos/order` and `PUT /photos/cover` using the returned `id`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param upload_airbnb_listing_photos_request [UploadAirbnbListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<UploadAirbnbListingPhotos201ResponseInner>]
    def upload_airbnb_listing_photos(id, upload_airbnb_listing_photos_request, opts = {})
      data, _status_code, _headers = upload_airbnb_listing_photos_with_http_info(id, upload_airbnb_listing_photos_request, opts)
      data
    end

    # Upload photos to Airbnb
    # Upload one or more photos to an Airbnb listing.  &#x60;image&#x60; is base64 image DATA, not a url — a &#x60;data:image/jpeg;base64,…&#x60; prefix is accepted and stripped, and the decoded image must be under 25 MB. (This operation previously documented public image urls that Airbnb would fetch. It never did: a url arrived at Airbnb as a ~60-byte image.)  The answer is &#x60;201&#x60; with one entry per uploaded photo, in the order sent, each carrying the new photo&#39;s &#x60;id&#x60; — the &#x60;photo_id&#x60; that &#x60;PATCH /photos&#x60;, &#x60;PUT /photos/order&#x60;, &#x60;PUT /photos/cover&#x60; and &#x60;DELETE /photos&#x60; take, and the &#x60;photoAirbnbId&#x60; that &#x60;GET /photos&#x60; shows. &#x60;room_id&#x60; (&#x60;roomId&#x60; from &#x60;GET /rooms&#x60;) files the photo under that room on upload; the answer shows it as &#x60;roomId&#x60;. &#x60;existing: true&#x60; means Airbnb already had this exact image on the listing, so no copy was made and &#x60;id&#x60; is that photo&#39;s. When a requested &#x60;sort_order&#x60; could not be set, the photo is still uploaded and its entry carries &#x60;sortOrderError&#x60; with Airbnb&#39;s reason. The uploaded photos appear in &#x60;GET /photos&#x60; after the next sync; caption, order and room can be changed straight away with &#x60;PATCH /photos&#x60;, &#x60;PUT /photos/order&#x60; and &#x60;PUT /photos/cover&#x60; using the returned &#x60;id&#x60;.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [String] 
    # @param upload_airbnb_listing_photos_request [UploadAirbnbListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(Array<UploadAirbnbListingPhotos201ResponseInner>, Integer, Hash)>] Array<UploadAirbnbListingPhotos201ResponseInner> data, response status code and response headers
    def upload_airbnb_listing_photos_with_http_info(id, upload_airbnb_listing_photos_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.upload_airbnb_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AirbnbApi.upload_airbnb_listing_photos"
      end
      # verify the required parameter 'upload_airbnb_listing_photos_request' is set
      if @api_client.config.client_side_validation && upload_airbnb_listing_photos_request.nil?
        fail ArgumentError, "Missing the required parameter 'upload_airbnb_listing_photos_request' when calling AirbnbApi.upload_airbnb_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(upload_airbnb_listing_photos_request)

      # return_type
      return_type = opts[:debug_return_type] || 'Array<UploadAirbnbListingPhotos201ResponseInner>'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.upload_airbnb_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#upload_airbnb_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Withdraw Airbnb special offer
    # Withdraw a special offer the guest has not booked. **Write-side** — calls Airbnb upstream. Pass the Airbnb offer id as `?offerId=`. The Repull-id equivalent is `DELETE /v1/conversations/{id}/special-offers/{offerId}`.
    # @param offer_id [String] Airbnb special-offer id (the &#x60;id&#x60; Airbnb returned when the offer was created).
    # @param [Hash] opts the optional parameters
    # @return [GetAirbnbOffer200Response]
    def withdraw_airbnb_offer(offer_id, opts = {})
      data, _status_code, _headers = withdraw_airbnb_offer_with_http_info(offer_id, opts)
      data
    end

    # Withdraw Airbnb special offer
    # Withdraw a special offer the guest has not booked. **Write-side** — calls Airbnb upstream. Pass the Airbnb offer id as &#x60;?offerId&#x3D;&#x60;. The Repull-id equivalent is &#x60;DELETE /v1/conversations/{id}/special-offers/{offerId}&#x60;.
    # @param offer_id [String] Airbnb special-offer id (the &#x60;id&#x60; Airbnb returned when the offer was created).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetAirbnbOffer200Response, Integer, Hash)>] GetAirbnbOffer200Response data, response status code and response headers
    def withdraw_airbnb_offer_with_http_info(offer_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AirbnbApi.withdraw_airbnb_offer ...'
      end
      # verify the required parameter 'offer_id' is set
      if @api_client.config.client_side_validation && offer_id.nil?
        fail ArgumentError, "Missing the required parameter 'offer_id' when calling AirbnbApi.withdraw_airbnb_offer"
      end
      # resource path
      local_var_path = '/v1/channels/airbnb/offers'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'offerId'] = offer_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAirbnbOffer200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AirbnbApi.withdraw_airbnb_offer",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AirbnbApi#withdraw_airbnb_offer\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
