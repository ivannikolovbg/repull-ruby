=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class ExpediaApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Act on an Expedia booking
    # `action`: accept / decline (booking requests), cancel (`reason`: guestRequested | propertyClosure), confirm (`confirmation_code`: the property's own number) — these change the booking at once and Expedia notifies the guest, so they take no `preview` — and no_show, mark_cancelled, refund (`amount`, `reason`), charge (`amount`), cancel_payment / resend_payment_request (`payment_id`), vr_cancel (`refund_level`), which Partner Central allows from check-in day and previews with `preview: true`.
    # @param code [String] The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number.
    # @param act_on_expedia_reservation_request [ActOnExpediaReservationRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def act_on_expedia_reservation(code, act_on_expedia_reservation_request, opts = {})
      data, _status_code, _headers = act_on_expedia_reservation_with_http_info(code, act_on_expedia_reservation_request, opts)
      data
    end

    # Act on an Expedia booking
    # &#x60;action&#x60;: accept / decline (booking requests), cancel (&#x60;reason&#x60;: guestRequested | propertyClosure), confirm (&#x60;confirmation_code&#x60;: the property&#39;s own number) — these change the booking at once and Expedia notifies the guest, so they take no &#x60;preview&#x60; — and no_show, mark_cancelled, refund (&#x60;amount&#x60;, &#x60;reason&#x60;), charge (&#x60;amount&#x60;), cancel_payment / resend_payment_request (&#x60;payment_id&#x60;), vr_cancel (&#x60;refund_level&#x60;), which Partner Central allows from check-in day and previews with &#x60;preview: true&#x60;.
    # @param code [String] The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number.
    # @param act_on_expedia_reservation_request [ActOnExpediaReservationRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def act_on_expedia_reservation_with_http_info(code, act_on_expedia_reservation_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.act_on_expedia_reservation ...'
      end
      # verify the required parameter 'code' is set
      if @api_client.config.client_side_validation && code.nil?
        fail ArgumentError, "Missing the required parameter 'code' when calling ExpediaApi.act_on_expedia_reservation"
      end
      # verify the required parameter 'act_on_expedia_reservation_request' is set
      if @api_client.config.client_side_validation && act_on_expedia_reservation_request.nil?
        fail ArgumentError, "Missing the required parameter 'act_on_expedia_reservation_request' when calling ExpediaApi.act_on_expedia_reservation"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/reservations/{code}'.sub('{code}', CGI.escape(code.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(act_on_expedia_reservation_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.act_on_expedia_reservation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#act_on_expedia_reservation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Add photos
    # Uploads photos from https URLs. By default they are put on this listing's room type; `room_type: false` adds them to the property only. Expedia writes captions itself on processing — set one afterwards with PATCH. The answer lists each photo Partner Central created under `added` with its `id` — the `photo_id` PATCH, DELETE, `…/photos/order` and `…/photos/cover` take — and the photos it did not take under `failed`. A `202` (Partner Central still working) carries the job: its result at `GET /v1/channels/expedia/jobs/{jobId}` has the same `added` and `failed`.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param add_expedia_listing_photos_request [AddExpediaListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [AddExpediaListingPhotos201Response]
    def add_expedia_listing_photos(id, add_expedia_listing_photos_request, opts = {})
      data, _status_code, _headers = add_expedia_listing_photos_with_http_info(id, add_expedia_listing_photos_request, opts)
      data
    end

    # Add photos
    # Uploads photos from https URLs. By default they are put on this listing&#39;s room type; &#x60;room_type: false&#x60; adds them to the property only. Expedia writes captions itself on processing — set one afterwards with PATCH. The answer lists each photo Partner Central created under &#x60;added&#x60; with its &#x60;id&#x60; — the &#x60;photo_id&#x60; PATCH, DELETE, &#x60;…/photos/order&#x60; and &#x60;…/photos/cover&#x60; take — and the photos it did not take under &#x60;failed&#x60;. A &#x60;202&#x60; (Partner Central still working) carries the job: its result at &#x60;GET /v1/channels/expedia/jobs/{jobId}&#x60; has the same &#x60;added&#x60; and &#x60;failed&#x60;.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param add_expedia_listing_photos_request [AddExpediaListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(AddExpediaListingPhotos201Response, Integer, Hash)>] AddExpediaListingPhotos201Response data, response status code and response headers
    def add_expedia_listing_photos_with_http_info(id, add_expedia_listing_photos_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.add_expedia_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.add_expedia_listing_photos"
      end
      # verify the required parameter 'add_expedia_listing_photos_request' is set
      if @api_client.config.client_side_validation && add_expedia_listing_photos_request.nil?
        fail ArgumentError, "Missing the required parameter 'add_expedia_listing_photos_request' when calling ExpediaApi.add_expedia_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(add_expedia_listing_photos_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AddExpediaListingPhotos201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.add_expedia_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#add_expedia_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Add the property video
    # Uploads the video at `url` (MP4/MOV/WEBM/AVI, < 5 GB). Expedia reviews it (up to 10 days).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param add_expedia_listing_video_request [AddExpediaListingVideoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def add_expedia_listing_video(id, add_expedia_listing_video_request, opts = {})
      data, _status_code, _headers = add_expedia_listing_video_with_http_info(id, add_expedia_listing_video_request, opts)
      data
    end

    # Add the property video
    # Uploads the video at &#x60;url&#x60; (MP4/MOV/WEBM/AVI, &lt; 5 GB). Expedia reviews it (up to 10 days).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param add_expedia_listing_video_request [AddExpediaListingVideoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def add_expedia_listing_video_with_http_info(id, add_expedia_listing_video_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.add_expedia_listing_video ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.add_expedia_listing_video"
      end
      # verify the required parameter 'add_expedia_listing_video_request' is set
      if @api_client.config.client_side_validation && add_expedia_listing_video_request.nil?
        fail ArgumentError, "Missing the required parameter 'add_expedia_listing_video_request' when calling ExpediaApi.add_expedia_listing_video"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/videos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(add_expedia_listing_video_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.add_expedia_listing_video",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#add_expedia_listing_video\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Add photos to an Expedia property
    # Add photos by public URL, to the property or to one room type. Async: returns a `jobId`.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param add_expedia_photos_request [AddExpediaPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ExpediaJobAccepted]
    def add_expedia_photos(property_id, add_expedia_photos_request, opts = {})
      data, _status_code, _headers = add_expedia_photos_with_http_info(property_id, add_expedia_photos_request, opts)
      data
    end

    # Add photos to an Expedia property
    # Add photos by public URL, to the property or to one room type. Async: returns a &#x60;jobId&#x60;.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param add_expedia_photos_request [AddExpediaPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ExpediaJobAccepted, Integer, Hash)>] ExpediaJobAccepted data, response status code and response headers
    def add_expedia_photos_with_http_info(property_id, add_expedia_photos_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.add_expedia_photos ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling ExpediaApi.add_expedia_photos"
      end
      pattern = Regexp.new(/^[0-9]+$/)
      if @api_client.config.client_side_validation && property_id !~ pattern
        fail ArgumentError, "invalid value for 'property_id' when calling ExpediaApi.add_expedia_photos, must conform to the pattern #{pattern}."
      end

      # verify the required parameter 'add_expedia_photos_request' is set
      if @api_client.config.client_side_validation && add_expedia_photos_request.nil?
        fail ArgumentError, "Missing the required parameter 'add_expedia_photos_request' when calling ExpediaApi.add_expedia_photos"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/properties/{propertyId}/photos'.sub('{propertyId}', CGI.escape(property_id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(add_expedia_photos_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ExpediaJobAccepted'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.add_expedia_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#add_expedia_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Bulk rates & restrictions
    # **Deprecated** — use `PUT /v1/availability/{id} with `operations[]` (each with its own dates, price, minNights, maxNights, available, closedToArrival, closedToDeparture)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates-bulk). It is removed only once no one calls it.  Rates, min/max stay, closed, closed to arrival / departure straight onto rate plans over date ranges (default: this room type's plans), read back from Partner Central's calendar. While sync is on, the next push of the same nights from the listing calendar overwrites these.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param bulk_update_expedia_listing_rates_request [BulkUpdateExpediaListingRatesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def bulk_update_expedia_listing_rates(id, bulk_update_expedia_listing_rates_request, opts = {})
      data, _status_code, _headers = bulk_update_expedia_listing_rates_with_http_info(id, bulk_update_expedia_listing_rates_request, opts)
      data
    end

    # Bulk rates &amp; restrictions
    # **Deprecated** — use &#x60;PUT /v1/availability/{id} with &#x60;operations[]&#x60; (each with its own dates, price, minNights, maxNights, available, closedToArrival, closedToDeparture)&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates-bulk). It is removed only once no one calls it.  Rates, min/max stay, closed, closed to arrival / departure straight onto rate plans over date ranges (default: this room type&#39;s plans), read back from Partner Central&#39;s calendar. While sync is on, the next push of the same nights from the listing calendar overwrites these.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param bulk_update_expedia_listing_rates_request [BulkUpdateExpediaListingRatesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def bulk_update_expedia_listing_rates_with_http_info(id, bulk_update_expedia_listing_rates_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.bulk_update_expedia_listing_rates ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.bulk_update_expedia_listing_rates"
      end
      # verify the required parameter 'bulk_update_expedia_listing_rates_request' is set
      if @api_client.config.client_side_validation && bulk_update_expedia_listing_rates_request.nil?
        fail ArgumentError, "Missing the required parameter 'bulk_update_expedia_listing_rates_request' when calling ExpediaApi.bulk_update_expedia_listing_rates"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rates/bulk'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(bulk_update_expedia_listing_rates_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.bulk_update_expedia_listing_rates",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#bulk_update_expedia_listing_rates\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Change an Expedia booking's dates
    # Same number of nights: Expedia moves the stay (it rebooks under a new number, which the reservation follows) at once — no preview. A shorter range inside the stay: Expedia's \"remove nights\" with a refund (`reason` required; `preview: true` for the review step; allowed from check-in day). Guests and price are not changeable by the host on Expedia.
    # @param create_expedia_alteration_request [CreateExpediaAlterationRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def create_expedia_alteration(create_expedia_alteration_request, opts = {})
      data, _status_code, _headers = create_expedia_alteration_with_http_info(create_expedia_alteration_request, opts)
      data
    end

    # Change an Expedia booking&#39;s dates
    # Same number of nights: Expedia moves the stay (it rebooks under a new number, which the reservation follows) at once — no preview. A shorter range inside the stay: Expedia&#39;s \&quot;remove nights\&quot; with a refund (&#x60;reason&#x60; required; &#x60;preview: true&#x60; for the review step; allowed from check-in day). Guests and price are not changeable by the host on Expedia.
    # @param create_expedia_alteration_request [CreateExpediaAlterationRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def create_expedia_alteration_with_http_info(create_expedia_alteration_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.create_expedia_alteration ...'
      end
      # verify the required parameter 'create_expedia_alteration_request' is set
      if @api_client.config.client_side_validation && create_expedia_alteration_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_expedia_alteration_request' when calling ExpediaApi.create_expedia_alteration"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/alterations'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_expedia_alteration_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.create_expedia_alteration",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#create_expedia_alteration\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create a cancellation policy
    # A new policy applied to rate plans (default: this room type's). Partner Central keeps a policy only while a rate plan uses it; there is no delete.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param create_expedia_listing_cancellation_policy_request [CreateExpediaListingCancellationPolicyRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def create_expedia_listing_cancellation_policy(id, create_expedia_listing_cancellation_policy_request, opts = {})
      data, _status_code, _headers = create_expedia_listing_cancellation_policy_with_http_info(id, create_expedia_listing_cancellation_policy_request, opts)
      data
    end

    # Create a cancellation policy
    # A new policy applied to rate plans (default: this room type&#39;s). Partner Central keeps a policy only while a rate plan uses it; there is no delete.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param create_expedia_listing_cancellation_policy_request [CreateExpediaListingCancellationPolicyRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def create_expedia_listing_cancellation_policy_with_http_info(id, create_expedia_listing_cancellation_policy_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.create_expedia_listing_cancellation_policy ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.create_expedia_listing_cancellation_policy"
      end
      # verify the required parameter 'create_expedia_listing_cancellation_policy_request' is set
      if @api_client.config.client_side_validation && create_expedia_listing_cancellation_policy_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_expedia_listing_cancellation_policy_request' when calling ExpediaApi.create_expedia_listing_cancellation_policy"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/cancellation'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_expedia_listing_cancellation_policy_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.create_expedia_listing_cancellation_policy",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#create_expedia_listing_cancellation_policy\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Close the property temporarily
    # Closes the WHOLE property for `start`–`end`: it shows closed, the calendar is blocked, and Partner Central emails every guest with a stay in those dates (not reversible). Requires `confirm: true`.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param create_expedia_listing_closure_request [CreateExpediaListingClosureRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def create_expedia_listing_closure(id, create_expedia_listing_closure_request, opts = {})
      data, _status_code, _headers = create_expedia_listing_closure_with_http_info(id, create_expedia_listing_closure_request, opts)
      data
    end

    # Close the property temporarily
    # Closes the WHOLE property for &#x60;start&#x60;–&#x60;end&#x60;: it shows closed, the calendar is blocked, and Partner Central emails every guest with a stay in those dates (not reversible). Requires &#x60;confirm: true&#x60;.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param create_expedia_listing_closure_request [CreateExpediaListingClosureRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def create_expedia_listing_closure_with_http_info(id, create_expedia_listing_closure_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.create_expedia_listing_closure ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.create_expedia_listing_closure"
      end
      # verify the required parameter 'create_expedia_listing_closure_request' is set
      if @api_client.config.client_side_validation && create_expedia_listing_closure_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_expedia_listing_closure_request' when calling ExpediaApi.create_expedia_listing_closure"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/closures'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_expedia_listing_closure_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.create_expedia_listing_closure",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#create_expedia_listing_closure\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create a rate plan
    # **Deprecated** — use `POST /v1/listings/{id}/rate-plans`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  A new rate plan on the room type: Partner Central makes the standalone plan and its linked package plan (10% package discount by default). Names may not contain \"_\".
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param create_expedia_listing_rate_plan_request [CreateExpediaListingRatePlanRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def create_expedia_listing_rate_plan(id, create_expedia_listing_rate_plan_request, opts = {})
      data, _status_code, _headers = create_expedia_listing_rate_plan_with_http_info(id, create_expedia_listing_rate_plan_request, opts)
      data
    end

    # Create a rate plan
    # **Deprecated** — use &#x60;POST /v1/listings/{id}/rate-plans&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  A new rate plan on the room type: Partner Central makes the standalone plan and its linked package plan (10% package discount by default). Names may not contain \&quot;_\&quot;.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param create_expedia_listing_rate_plan_request [CreateExpediaListingRatePlanRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def create_expedia_listing_rate_plan_with_http_info(id, create_expedia_listing_rate_plan_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.create_expedia_listing_rate_plan ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.create_expedia_listing_rate_plan"
      end
      # verify the required parameter 'create_expedia_listing_rate_plan_request' is set
      if @api_client.config.client_side_validation && create_expedia_listing_rate_plan_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_expedia_listing_rate_plan_request' when calling ExpediaApi.create_expedia_listing_rate_plan"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rates'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_expedia_listing_rate_plan_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.create_expedia_listing_rate_plan",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#create_expedia_listing_rate_plan\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create an Expedia property
    # Creates the property in Expedia Partner Central and submits it for Expedia's review (usually 2–3 business days): address, room types with their unit counts and base rates, photos, policies, taxes, compliance and the contract, in one call.  Expedia Partner Central lists properties with **2 or more units** — a single home is listed through Vrbo. Each unit later maps to one of your listings (`POST /v1/connections/{id}/mappings`), and rates & availability then follow those listings' calendars.  Async: returns a `jobId`; the job's `result.propertyId` is the new property. Inventory stays closed until you turn on sync, so nothing sells before it is mapped.
    # @param expedia_create_property_request [ExpediaCreatePropertyRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ExpediaJobAccepted]
    def create_expedia_property(expedia_create_property_request, opts = {})
      data, _status_code, _headers = create_expedia_property_with_http_info(expedia_create_property_request, opts)
      data
    end

    # Create an Expedia property
    # Creates the property in Expedia Partner Central and submits it for Expedia&#39;s review (usually 2–3 business days): address, room types with their unit counts and base rates, photos, policies, taxes, compliance and the contract, in one call.  Expedia Partner Central lists properties with **2 or more units** — a single home is listed through Vrbo. Each unit later maps to one of your listings (&#x60;POST /v1/connections/{id}/mappings&#x60;), and rates &amp; availability then follow those listings&#39; calendars.  Async: returns a &#x60;jobId&#x60;; the job&#39;s &#x60;result.propertyId&#x60; is the new property. Inventory stays closed until you turn on sync, so nothing sells before it is mapped.
    # @param expedia_create_property_request [ExpediaCreatePropertyRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ExpediaJobAccepted, Integer, Hash)>] ExpediaJobAccepted data, response status code and response headers
    def create_expedia_property_with_http_info(expedia_create_property_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.create_expedia_property ...'
      end
      # verify the required parameter 'expedia_create_property_request' is set
      if @api_client.config.client_side_validation && expedia_create_property_request.nil?
        fail ArgumentError, "Missing the required parameter 'expedia_create_property_request' when calling ExpediaApi.create_expedia_property"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/properties'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(expedia_create_property_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ExpediaJobAccepted'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.create_expedia_property",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#create_expedia_property\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete photos
    # Removes photos from the gallery (Partner Central keeps them restorable).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param delete_expedia_listing_photos_request [DeleteExpediaListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def delete_expedia_listing_photos(id, delete_expedia_listing_photos_request, opts = {})
      data, _status_code, _headers = delete_expedia_listing_photos_with_http_info(id, delete_expedia_listing_photos_request, opts)
      data
    end

    # Delete photos
    # Removes photos from the gallery (Partner Central keeps them restorable).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param delete_expedia_listing_photos_request [DeleteExpediaListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def delete_expedia_listing_photos_with_http_info(id, delete_expedia_listing_photos_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.delete_expedia_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.delete_expedia_listing_photos"
      end
      # verify the required parameter 'delete_expedia_listing_photos_request' is set
      if @api_client.config.client_side_validation && delete_expedia_listing_photos_request.nil?
        fail ArgumentError, "Missing the required parameter 'delete_expedia_listing_photos_request' when calling ExpediaApi.delete_expedia_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(delete_expedia_listing_photos_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.delete_expedia_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#delete_expedia_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete a rate plan
    # Deletes the plan on Expedia. The linked package plan Partner Central creates with a standard plan (`packageRatePlanId` in the create answer) is a plan of its own and stays until it is deleted too (seen live Dec 1).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param rate_plan_id [String] Expedia rate plan id (GET …/rates).
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def delete_expedia_listing_rate_plan(id, rate_plan_id, opts = {})
      data, _status_code, _headers = delete_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, opts)
      data
    end

    # Delete a rate plan
    # Deletes the plan on Expedia. The linked package plan Partner Central creates with a standard plan (&#x60;packageRatePlanId&#x60; in the create answer) is a plan of its own and stays until it is deleted too (seen live Dec 1).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param rate_plan_id [String] Expedia rate plan id (GET …/rates).
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def delete_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.delete_expedia_listing_rate_plan ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.delete_expedia_listing_rate_plan"
      end
      # verify the required parameter 'rate_plan_id' is set
      if @api_client.config.client_side_validation && rate_plan_id.nil?
        fail ArgumentError, "Missing the required parameter 'rate_plan_id' when calling ExpediaApi.delete_expedia_listing_rate_plan"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rates/{ratePlanId}'.sub('{id}', CGI.escape(id.to_s)).sub('{ratePlanId}', CGI.escape(rate_plan_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.delete_expedia_listing_rate_plan",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#delete_expedia_listing_rate_plan\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete the room type on Expedia
    # Deletes the room type — and its rate plans — on Expedia, for EVERY unit mapped to it. Requires `confirm: true`. To stop selling only this listing use POST /v1/listings/{id}/offline.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param delete_expedia_listing_room_request [DeleteExpediaListingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def delete_expedia_listing_room(id, delete_expedia_listing_room_request, opts = {})
      data, _status_code, _headers = delete_expedia_listing_room_with_http_info(id, delete_expedia_listing_room_request, opts)
      data
    end

    # Delete the room type on Expedia
    # Deletes the room type — and its rate plans — on Expedia, for EVERY unit mapped to it. Requires &#x60;confirm: true&#x60;. To stop selling only this listing use POST /v1/listings/{id}/offline.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param delete_expedia_listing_room_request [DeleteExpediaListingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def delete_expedia_listing_room_with_http_info(id, delete_expedia_listing_room_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.delete_expedia_listing_room ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.delete_expedia_listing_room"
      end
      # verify the required parameter 'delete_expedia_listing_room_request' is set
      if @api_client.config.client_side_validation && delete_expedia_listing_room_request.nil?
        fail ArgumentError, "Missing the required parameter 'delete_expedia_listing_room_request' when calling ExpediaApi.delete_expedia_listing_room"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(delete_expedia_listing_room_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.delete_expedia_listing_room",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#delete_expedia_listing_room\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete the property video
    # Deletes the video.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param delete_expedia_listing_video_request [DeleteExpediaListingVideoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def delete_expedia_listing_video(id, delete_expedia_listing_video_request, opts = {})
      data, _status_code, _headers = delete_expedia_listing_video_with_http_info(id, delete_expedia_listing_video_request, opts)
      data
    end

    # Delete the property video
    # Deletes the video.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param delete_expedia_listing_video_request [DeleteExpediaListingVideoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def delete_expedia_listing_video_with_http_info(id, delete_expedia_listing_video_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.delete_expedia_listing_video ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.delete_expedia_listing_video"
      end
      # verify the required parameter 'delete_expedia_listing_video_request' is set
      if @api_client.config.client_side_validation && delete_expedia_listing_video_request.nil?
        fail ArgumentError, "Missing the required parameter 'delete_expedia_listing_video_request' when calling ExpediaApi.delete_expedia_listing_video"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/videos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(delete_expedia_listing_video_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.delete_expedia_listing_video",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#delete_expedia_listing_video\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get the Expedia connection state
    # Whether the workspace's Expedia Partner Central logins are still signed in — the Expedia counterpart of `GET /v1/channels/vrbo/connection`, with the same `status` values: `connected` (every login), `reconnect_required` (some), `disconnected` (none), `never_connected` (no Expedia login). `fixUrl` is set whenever a login needs to be reconnected.  Per login: its `accountId` (the `connectionId` the Expedia routes take), sign-in state and last error, its properties and how many sync rates & availability, the listings mapped as units, and when it last synced.
    # @param [Hash] opts the optional parameters
    # @return [GetExpediaConnection200Response]
    def get_expedia_connection(opts = {})
      data, _status_code, _headers = get_expedia_connection_with_http_info(opts)
      data
    end

    # Get the Expedia connection state
    # Whether the workspace&#39;s Expedia Partner Central logins are still signed in — the Expedia counterpart of &#x60;GET /v1/channels/vrbo/connection&#x60;, with the same &#x60;status&#x60; values: &#x60;connected&#x60; (every login), &#x60;reconnect_required&#x60; (some), &#x60;disconnected&#x60; (none), &#x60;never_connected&#x60; (no Expedia login). &#x60;fixUrl&#x60; is set whenever a login needs to be reconnected.  Per login: its &#x60;accountId&#x60; (the &#x60;connectionId&#x60; the Expedia routes take), sign-in state and last error, its properties and how many sync rates &amp; availability, the listings mapped as units, and when it last synced.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetExpediaConnection200Response, Integer, Hash)>] GetExpediaConnection200Response data, response status code and response headers
    def get_expedia_connection_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_connection ...'
      end
      # resource path
      local_var_path = '/v1/channels/expedia/connection'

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
      return_type = opts[:debug_return_type] || 'GetExpediaConnection200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_connection",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_connection\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get an Expedia job
    # The outcome of an Expedia job. `status` is `running` until Partner Central has answered, then `succeeded` with `result`, or `failed` with `error`. Kept for 24 hours.
    # @param job_id [String] 
    # @param [Hash] opts the optional parameters
    # @return [ExpediaJob]
    def get_expedia_job(job_id, opts = {})
      data, _status_code, _headers = get_expedia_job_with_http_info(job_id, opts)
      data
    end

    # Get an Expedia job
    # The outcome of an Expedia job. &#x60;status&#x60; is &#x60;running&#x60; until Partner Central has answered, then &#x60;succeeded&#x60; with &#x60;result&#x60;, or &#x60;failed&#x60; with &#x60;error&#x60;. Kept for 24 hours.
    # @param job_id [String] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ExpediaJob, Integer, Hash)>] ExpediaJob data, response status code and response headers
    def get_expedia_job_with_http_info(job_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_job ...'
      end
      # verify the required parameter 'job_id' is set
      if @api_client.config.client_side_validation && job_id.nil?
        fail ArgumentError, "Missing the required parameter 'job_id' when calling ExpediaApi.get_expedia_job"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/jobs/{jobId}'.sub('{jobId}', CGI.escape(job_id.to_s))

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
      return_type = opts[:debug_return_type] || 'ExpediaJob'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_job",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_job\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the amenities
    # `property`: every answered amenity per module (moduleId → amenities). `room`: this room type's room amenities.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_amenities(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_amenities_with_http_info(id, opts)
      data
    end

    # Read the amenities
    # &#x60;property&#x60;: every answered amenity per module (moduleId → amenities). &#x60;room&#x60;: this room type&#39;s room amenities.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_amenities_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_amenities ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_amenities"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/amenities'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_amenities",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_amenities\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get the listing's Expedia availability
    # **Deprecated** — use `GET /v1/availability/{id}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-availability). It is removed only once no one calls it.  The listing's nights as they are sold on Expedia. Expedia sells a room type, not a listing: each night its units are the mapped listings that are free, its rate the rate-source listing's price (or the lowest free unit's). So this listing's calendar is its Expedia inventory. `coverage.missingDates` lists nights with no calendar row; a `warning` says when sync is off for the property.
    # @param id [Integer] Repull listing id (mapped as a unit of an Expedia room type).
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date First night (default today).
    # @option opts [Date] :end_date Last night (default 30 nights from &#x60;start_date&#x60;; at most 366 nights).
    # @return [GetExpediaListingAvailability200Response]
    def get_expedia_listing_availability(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_availability_with_http_info(id, opts)
      data
    end

    # Get the listing&#39;s Expedia availability
    # **Deprecated** — use &#x60;GET /v1/availability/{id}&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-availability). It is removed only once no one calls it.  The listing&#39;s nights as they are sold on Expedia. Expedia sells a room type, not a listing: each night its units are the mapped listings that are free, its rate the rate-source listing&#39;s price (or the lowest free unit&#39;s). So this listing&#39;s calendar is its Expedia inventory. &#x60;coverage.missingDates&#x60; lists nights with no calendar row; a &#x60;warning&#x60; says when sync is off for the property.
    # @param id [Integer] Repull listing id (mapped as a unit of an Expedia room type).
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date First night (default today).
    # @option opts [Date] :end_date Last night (default 30 nights from &#x60;start_date&#x60;; at most 366 nights).
    # @return [Array<(GetExpediaListingAvailability200Response, Integer, Hash)>] GetExpediaListingAvailability200Response data, response status code and response headers
    def get_expedia_listing_availability_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_availability ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_availability"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/availability'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'start_date'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'end_date'] = opts[:'end_date'] if !opts[:'end_date'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAvailability200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the booking settings
    # Check-in/out times and options, the cancellation and same-day booking cutoff times, and the minimum check-in age.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_booking_settings(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_booking_settings_with_http_info(id, opts)
      data
    end

    # Read the booking settings
    # Check-in/out times and options, the cancellation and same-day booking cutoff times, and the minimum check-in age.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_booking_settings_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_booking_settings ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_booking_settings"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/booking-settings'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_booking_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_booking_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the check-in / check-out guide
    # Check-in/out settings and the check-out instructions guests see.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_checkin_guide(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_checkin_guide_with_http_info(id, opts)
      data
    end

    # Read the check-in / check-out guide
    # Check-in/out settings and the check-out instructions guests see.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_checkin_guide_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_checkin_guide ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_checkin_guide"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/checkin-guide'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_checkin_guide",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_checkin_guide\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the check-out instructions
    # The check-out tasks (checked or not) and free-text instructions guests see. Written with PUT …/checkin-guide `checkOut`.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_checkout_guide(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_checkout_guide_with_http_info(id, opts)
      data
    end

    # Read the check-out instructions
    # The check-out tasks (checked or not) and free-text instructions guests see. Written with PUT …/checkin-guide &#x60;checkOut&#x60;.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_checkout_guide_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_checkout_guide ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_checkout_guide"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/checkout-guide'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_checkout_guide",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_checkout_guide\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the closures
    # The property's temporary closure and renovations.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_closures(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_closures_with_http_info(id, opts)
      data
    end

    # Read the closures
    # The property&#39;s temporary closure and renovations.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_closures_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_closures ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_closures"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/closures'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_closures",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_closures\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the connectivity settings
    # Which channel manager Partner Central has connected (if any), whether automatic rate match is offered, and Rate Auto-Renewal (`rateAutoRenewal`): whether Expedia extends the property's rates and availability forward by itself. A part Partner Central could not read comes back as `{error}`.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingConnectivity200Response]
    def get_expedia_listing_connectivity(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_connectivity_with_http_info(id, opts)
      data
    end

    # Read the connectivity settings
    # Which channel manager Partner Central has connected (if any), whether automatic rate match is offered, and Rate Auto-Renewal (&#x60;rateAutoRenewal&#x60;): whether Expedia extends the property&#39;s rates and availability forward by itself. A part Partner Central could not read comes back as &#x60;{error}&#x60;.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingConnectivity200Response, Integer, Hash)>] GetExpediaListingConnectivity200Response data, response status code and response headers
    def get_expedia_listing_connectivity_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_connectivity ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_connectivity"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/connectivity'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingConnectivity200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_connectivity",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_connectivity\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read every content section of the Expedia property
    # Photos, labels, video, amenities (property and rooms), room types (with rate plans, edit form and name options), fees & policies, guest & occupancy fees, check-out instructions, check-in/out, regulatory, points of interest, closures and the content score — one Partner Central read. A section Partner Central could not read comes back as `{error}`.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_content(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_content_with_http_info(id, opts)
      data
    end

    # Read every content section of the Expedia property
    # Photos, labels, video, amenities (property and rooms), room types (with rate plans, edit form and name options), fees &amp; policies, guest &amp; occupancy fees, check-out instructions, check-in/out, regulatory, points of interest, closures and the content score — one Partner Central read. A section Partner Central could not read comes back as &#x60;{error}&#x60;.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_content_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_content ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_content"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/content'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_content",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_content\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Descriptions (not editable on Expedia)
    # Always `422 not_editable_on_expedia`: Expedia writes the property description itself; Partner Central has no description field.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_descriptions(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_descriptions_with_http_info(id, opts)
      data
    end

    # Descriptions (not editable on Expedia)
    # Always &#x60;422 not_editable_on_expedia&#x60;: Expedia writes the property description itself; Partner Central has no description field.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_descriptions_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_descriptions ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_descriptions"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/descriptions'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_descriptions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_descriptions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the property details
    # Name, status, business model and currency of the property, and the listing's room type.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_details(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_details_with_http_info(id, opts)
      data
    end

    # Read the property details
    # Name, status, business model and currency of the property, and the listing&#39;s room type.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_details_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_details ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_details"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/details'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_details",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_details\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the fees
    # Mandatory and optional fees (fee modules), deposits, guest & occupancy fees, and taxes (read only — Partner Central changes taxes through support).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_fees(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_fees_with_http_info(id, opts)
      data
    end

    # Read the fees
    # Mandatory and optional fees (fee modules), deposits, guest &amp; occupancy fees, and taxes (read only — Partner Central changes taxes through support).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_fees_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_fees ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_fees"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/fees'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_fees",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_fees\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the house rules
    # Expedia's equivalent of house rules: \"other policies\" (smoking, events, …), age restrictions and groups catered to, health & safety. Free-text house rules do not exist on Expedia.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_house_rules(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_house_rules_with_http_info(id, opts)
      data
    end

    # Read the house rules
    # Expedia&#39;s equivalent of house rules: \&quot;other policies\&quot; (smoking, events, …), age restrictions and groups catered to, health &amp; safety. Free-text house rules do not exist on Expedia.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_house_rules_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_house_rules ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_house_rules"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/house-rules'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_house_rules",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_house_rules\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the property location
    # Where the property is, as Repull holds it. Partner Central does not let a live property edit its address.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_location(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_location_with_http_info(id, opts)
      data
    end

    # Read the property location
    # Where the property is, as Repull holds it. Partner Central does not let a live property edit its address.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_location_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_location ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_location"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/location'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_location",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_location\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the payment terms
    # The payment methods the property accepts and its deposits.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_payment_terms(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_payment_terms_with_http_info(id, opts)
      data
    end

    # Read the payment terms
    # The payment methods the property accepts and its deposits.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_payment_terms_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_payment_terms ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_payment_terms"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/payment-terms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_payment_terms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_payment_terms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the registration / permits
    # The property's regulatory form (registration numbers per room type, host declarations) as Partner Central holds it.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_permits(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_permits_with_http_info(id, opts)
      data
    end

    # Read the registration / permits
    # The property&#39;s regulatory form (registration numbers per room type, host declarations) as Partner Central holds it.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_permits_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_permits ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_permits"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/permits'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_permits",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_permits\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the points of interest
    # The points of interest shown with the property (up to 10).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_points_of_interest(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_points_of_interest_with_http_info(id, opts)
      data
    end

    # Read the points of interest
    # The points of interest shown with the property (up to 10).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_points_of_interest_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_points_of_interest ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_points_of_interest"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/points-of-interest'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_points_of_interest",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_points_of_interest\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get the listing's Expedia prices
    # The listing's nights as they are sold on Expedia. Expedia sells a room type, not a listing: each night its units are the mapped listings that are free, its rate the rate-source listing's price (or the lowest free unit's). So this listing's calendar is its Expedia inventory, priced as the Expedia push prices it. `coverage.missingDates` lists nights with no calendar row; a `warning` says when sync is off for the property.
    # @param id [Integer] Repull listing id (mapped as a unit of an Expedia room type).
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date First night (default today).
    # @option opts [Date] :end_date Last night (default 30 nights from &#x60;start_date&#x60;; at most 366 nights).
    # @return [GetExpediaListingPricing200Response]
    def get_expedia_listing_pricing(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_pricing_with_http_info(id, opts)
      data
    end

    # Get the listing&#39;s Expedia prices
    # The listing&#39;s nights as they are sold on Expedia. Expedia sells a room type, not a listing: each night its units are the mapped listings that are free, its rate the rate-source listing&#39;s price (or the lowest free unit&#39;s). So this listing&#39;s calendar is its Expedia inventory, priced as the Expedia push prices it. &#x60;coverage.missingDates&#x60; lists nights with no calendar row; a &#x60;warning&#x60; says when sync is off for the property.
    # @param id [Integer] Repull listing id (mapped as a unit of an Expedia room type).
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date First night (default today).
    # @option opts [Date] :end_date Last night (default 30 nights from &#x60;start_date&#x60;; at most 366 nights).
    # @return [Array<(GetExpediaListingPricing200Response, Integer, Hash)>] GetExpediaListingPricing200Response data, response status code and response headers
    def get_expedia_listing_pricing_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_pricing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_pricing"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/pricing'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'start_date'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'end_date'] = opts[:'end_date'] if !opts[:'end_date'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingPricing200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the content score
    # Partner Central's content score (out of 100), next steps and subscores.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_quality(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_quality_with_http_info(id, opts)
      data
    end

    # Read the content score
    # Partner Central&#39;s content score (out of 100), next steps and subscores.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_quality_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_quality ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_quality"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/quality'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_quality",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_quality\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read rate insights
    # Per date: your rate, the compset's, market demand.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :adults 
    # @option opts [Integer] :length_of_stay 
    # @option opts [String] :country_code 
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_rate_insights(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_rate_insights_with_http_info(id, opts)
      data
    end

    # Read rate insights
    # Per date: your rate, the compset&#39;s, market demand.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :adults 
    # @option opts [Integer] :length_of_stay 
    # @option opts [String] :country_code 
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_rate_insights_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_rate_insights ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_rate_insights"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rate-insights'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'adults'] = opts[:'adults'] if !opts[:'adults'].nil?
      query_params[:'lengthOfStay'] = opts[:'length_of_stay'] if !opts[:'length_of_stay'].nil?
      query_params[:'countryCode'] = opts[:'country_code'] if !opts[:'country_code'].nil?
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_rate_insights",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_rate_insights\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read a rate plan
    # **Deprecated** — use `GET /v1/listings/{id}/rate-plans/expedia:{ratePlanId}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  The plan's settings: cancellation policy, occupancy, restrictions, value-adds.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param rate_plan_id [String] Expedia rate plan id (GET …/rates).
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_rate_plan(id, rate_plan_id, opts = {})
      data, _status_code, _headers = get_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, opts)
      data
    end

    # Read a rate plan
    # **Deprecated** — use &#x60;GET /v1/listings/{id}/rate-plans/expedia:{ratePlanId}&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  The plan&#39;s settings: cancellation policy, occupancy, restrictions, value-adds.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param rate_plan_id [String] Expedia rate plan id (GET …/rates).
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_rate_plan ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_rate_plan"
      end
      # verify the required parameter 'rate_plan_id' is set
      if @api_client.config.client_side_validation && rate_plan_id.nil?
        fail ArgumentError, "Missing the required parameter 'rate_plan_id' when calling ExpediaApi.get_expedia_listing_rate_plan"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rates/{ratePlanId}'.sub('{id}', CGI.escape(id.to_s)).sub('{ratePlanId}', CGI.escape(rate_plan_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_rate_plan",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_rate_plan\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the room type
    # This listing's room type: its rate plans, its edit form (occupancy, smoking, spaces with beds), the room-name picklist (`nameOptions`) and the listings mapped as its units.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_listing_room(id, opts = {})
      data, _status_code, _headers = get_expedia_listing_room_with_http_info(id, opts)
      data
    end

    # Read the room type
    # This listing&#39;s room type: its rate plans, its edit form (occupancy, smoking, spaces with beds), the room-name picklist (&#x60;nameOptions&#x60;) and the listings mapped as its units.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_listing_room_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_listing_room ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.get_expedia_listing_room"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_listing_room",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_listing_room\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get an Expedia property
    # The property with its room types, rate plans, unit counts and the listings mapped to each room type.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param [Hash] opts the optional parameters
    # @return [GetExpediaProperty200Response]
    def get_expedia_property(property_id, opts = {})
      data, _status_code, _headers = get_expedia_property_with_http_info(property_id, opts)
      data
    end

    # Get an Expedia property
    # The property with its room types, rate plans, unit counts and the listings mapped to each room type.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetExpediaProperty200Response, Integer, Hash)>] GetExpediaProperty200Response data, response status code and response headers
    def get_expedia_property_with_http_info(property_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_property ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling ExpediaApi.get_expedia_property"
      end
      pattern = Regexp.new(/^[0-9]+$/)
      if @api_client.config.client_side_validation && property_id !~ pattern
        fail ArgumentError, "invalid value for 'property_id' when calling ExpediaApi.get_expedia_property, must conform to the pattern #{pattern}."
      end

      # resource path
      local_var_path = '/v1/channels/expedia/properties/{propertyId}'.sub('{propertyId}', CGI.escape(property_id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetExpediaProperty200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_property",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_property\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read an Expedia booking
    # Re-reads the booking in Partner Central (guests, rate plan, amounts — guest total, Expedia's share, payout, taxes — payment lines, virtual card window, arrival time, requests, what Partner Central allows next) and applies it to the reservation. `?options=<action>`: Partner Central's pre-read for no_show, mark_cancelled, remove_nights, refund, charge, cancel_payment or resend_payment_request (original amount, reasons, refund limit) or why it refuses now.
    # @param code [String] The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :options 
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_reservation(code, opts = {})
      data, _status_code, _headers = get_expedia_reservation_with_http_info(code, opts)
      data
    end

    # Read an Expedia booking
    # Re-reads the booking in Partner Central (guests, rate plan, amounts — guest total, Expedia&#39;s share, payout, taxes — payment lines, virtual card window, arrival time, requests, what Partner Central allows next) and applies it to the reservation. &#x60;?options&#x3D;&lt;action&gt;&#x60;: Partner Central&#39;s pre-read for no_show, mark_cancelled, remove_nights, refund, charge, cancel_payment or resend_payment_request (original amount, reasons, refund limit) or why it refuses now.
    # @param code [String] The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :options 
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_reservation_with_http_info(code, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_reservation ...'
      end
      # verify the required parameter 'code' is set
      if @api_client.config.client_side_validation && code.nil?
        fail ArgumentError, "Missing the required parameter 'code' when calling ExpediaApi.get_expedia_reservation"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/reservations/{code}'.sub('{code}', CGI.escape(code.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'options'] = opts[:'options'] if !opts[:'options'].nil?
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_reservation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_reservation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the arrival instructions
    # The booking's access instructions. Expedia-model (hotel) bookings answer `supported: false`: Partner Central has them only for vacation-rental bookings.
    # @param code [String] The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def get_expedia_reservation_access_instructions(code, opts = {})
      data, _status_code, _headers = get_expedia_reservation_access_instructions_with_http_info(code, opts)
      data
    end

    # Read the arrival instructions
    # The booking&#39;s access instructions. Expedia-model (hotel) bookings answer &#x60;supported: false&#x60;: Partner Central has them only for vacation-rental bookings.
    # @param code [String] The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def get_expedia_reservation_access_instructions_with_http_info(code, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.get_expedia_reservation_access_instructions ...'
      end
      # verify the required parameter 'code' is set
      if @api_client.config.client_side_validation && code.nil?
        fail ArgumentError, "Missing the required parameter 'code' when calling ExpediaApi.get_expedia_reservation_access_instructions"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/reservations/{code}/access-instructions'.sub('{code}', CGI.escape(code.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.get_expedia_reservation_access_instructions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#get_expedia_reservation_access_instructions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List the cancellation policies
    # Every cancellation policy of the property (window, penalty, default flag, active or not) and the rate plans that use each.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def list_expedia_listing_cancellation_policies(id, opts = {})
      data, _status_code, _headers = list_expedia_listing_cancellation_policies_with_http_info(id, opts)
      data
    end

    # List the cancellation policies
    # Every cancellation policy of the property (window, penalty, default flag, active or not) and the rate plans that use each.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def list_expedia_listing_cancellation_policies_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.list_expedia_listing_cancellation_policies ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.list_expedia_listing_cancellation_policies"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/cancellation'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.list_expedia_listing_cancellation_policies",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#list_expedia_listing_cancellation_policies\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List the Expedia photos
    # The property's gallery: each photo with its label, caption (Expedia's alt text), cover flag, rank and the rooms it is on; `onRoomType` marks the ones on this listing's room type. `labels` are the label ids a photo can take.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [ListExpediaListingPhotos200Response]
    def list_expedia_listing_photos(id, opts = {})
      data, _status_code, _headers = list_expedia_listing_photos_with_http_info(id, opts)
      data
    end

    # List the Expedia photos
    # The property&#39;s gallery: each photo with its label, caption (Expedia&#39;s alt text), cover flag, rank and the rooms it is on; &#x60;onRoomType&#x60; marks the ones on this listing&#39;s room type. &#x60;labels&#x60; are the label ids a photo can take.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(ListExpediaListingPhotos200Response, Integer, Hash)>] ListExpediaListingPhotos200Response data, response status code and response headers
    def list_expedia_listing_photos_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.list_expedia_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.list_expedia_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListExpediaListingPhotos200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.list_expedia_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#list_expedia_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List the rate plans
    # **Deprecated** — use `GET /v1/listings/{id}/rate-plans?channel=expedia`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  The rate plans of this listing's room type (`?withForms=true`: each plan's settings).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :with_forms 
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def list_expedia_listing_rate_plans(id, opts = {})
      data, _status_code, _headers = list_expedia_listing_rate_plans_with_http_info(id, opts)
      data
    end

    # List the rate plans
    # **Deprecated** — use &#x60;GET /v1/listings/{id}/rate-plans?channel&#x3D;expedia&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  The rate plans of this listing&#39;s room type (&#x60;?withForms&#x3D;true&#x60;: each plan&#39;s settings).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :with_forms 
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def list_expedia_listing_rate_plans_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.list_expedia_listing_rate_plans ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.list_expedia_listing_rate_plans"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rates'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'withForms'] = opts[:'with_forms'] if !opts[:'with_forms'].nil?
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.list_expedia_listing_rate_plans",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#list_expedia_listing_rate_plans\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read the property video
    # The property's one video and its review status.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def list_expedia_listing_videos(id, opts = {})
      data, _status_code, _headers = list_expedia_listing_videos_with_http_info(id, opts)
      data
    end

    # Read the property video
    # The property&#39;s one video and its review status.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def list_expedia_listing_videos_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.list_expedia_listing_videos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.list_expedia_listing_videos"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/videos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.list_expedia_listing_videos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#list_expedia_listing_videos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Expedia properties
    # The workspace's Expedia properties, across every connected Partner Central login, each with its units: `units` (the total) and `roomTypes` (each room type with its units, the same counts `GET /v1/channels/expedia/properties/{propertyId}` gives). A room type's units are Partner Central's count for it, or, when Partner Central gives none, the listings mapped as its units. Read from what Repull holds, with no Partner Central call.
    # @param [Hash] opts the optional parameters
    # @return [Array<ExpediaPropertyListItem>]
    def list_expedia_properties(opts = {})
      data, _status_code, _headers = list_expedia_properties_with_http_info(opts)
      data
    end

    # List Expedia properties
    # The workspace&#39;s Expedia properties, across every connected Partner Central login, each with its units: &#x60;units&#x60; (the total) and &#x60;roomTypes&#x60; (each room type with its units, the same counts &#x60;GET /v1/channels/expedia/properties/{propertyId}&#x60; gives). A room type&#39;s units are Partner Central&#39;s count for it, or, when Partner Central gives none, the listings mapped as its units. Read from what Repull holds, with no Partner Central call.
    # @param [Hash] opts the optional parameters
    # @return [Array<(Array<ExpediaPropertyListItem>, Integer, Hash)>] Array<ExpediaPropertyListItem> data, response status code and response headers
    def list_expedia_properties_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.list_expedia_properties ...'
      end
      # resource path
      local_var_path = '/v1/channels/expedia/properties'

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
      return_type = opts[:debug_return_type] || 'Array<ExpediaPropertyListItem>'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.list_expedia_properties",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#list_expedia_properties\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Payments from Expedia
    # **Deprecated** — use `GET /v1/transactions?platform=expedia (read again with POST /v1/transactions/refresh)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-transactions). It is removed only once no one calls it.  Payments, invoices and statements from Partner Central's accounting pages (default: the last 12 months), read live. Pass `propertyId` when the workspace has several Expedia properties. They are Expedia's own documents and cannot be redacted, so the call answers `403 listing_inactive` while the property sells a listing that is inactive in Repull — activate it to read them.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id 
    # @option opts [Date] :start_date 
    # @option opts [Date] :end_date 
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [GetExpediaListingAmenities200Response]
    def list_expedia_transactions(opts = {})
      data, _status_code, _headers = list_expedia_transactions_with_http_info(opts)
      data
    end

    # Payments from Expedia
    # **Deprecated** — use &#x60;GET /v1/transactions?platform&#x3D;expedia (read again with POST /v1/transactions/refresh)&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-transactions). It is removed only once no one calls it.  Payments, invoices and statements from Partner Central&#39;s accounting pages (default: the last 12 months), read live. Pass &#x60;propertyId&#x60; when the workspace has several Expedia properties. They are Expedia&#39;s own documents and cannot be redacted, so the call answers &#x60;403 listing_inactive&#x60; while the property sells a listing that is inactive in Repull — activate it to read them.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id 
    # @option opts [Date] :start_date 
    # @option opts [Date] :end_date 
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(GetExpediaListingAmenities200Response, Integer, Hash)>] GetExpediaListingAmenities200Response data, response status code and response headers
    def list_expedia_transactions_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.list_expedia_transactions ...'
      end
      # resource path
      local_var_path = '/v1/channels/expedia/transactions'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'propertyId'] = opts[:'property_id'] if !opts[:'property_id'].nil?
      query_params[:'start_date'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'end_date'] = opts[:'end_date'] if !opts[:'end_date'].nil?
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaListingAmenities200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.list_expedia_transactions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#list_expedia_transactions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Turn Rate Auto-Renewal off or on (PATCH)
    # The same as PUT: `rateAutoRenewal` is the one connectivity setting Repull writes.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_connectivity_request [UpdateExpediaListingConnectivityRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [UpdateExpediaListingConnectivity200Response]
    def patch_expedia_listing_connectivity(id, update_expedia_listing_connectivity_request, opts = {})
      data, _status_code, _headers = patch_expedia_listing_connectivity_with_http_info(id, update_expedia_listing_connectivity_request, opts)
      data
    end

    # Turn Rate Auto-Renewal off or on (PATCH)
    # The same as PUT: &#x60;rateAutoRenewal&#x60; is the one connectivity setting Repull writes.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_connectivity_request [UpdateExpediaListingConnectivityRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(UpdateExpediaListingConnectivity200Response, Integer, Hash)>] UpdateExpediaListingConnectivity200Response data, response status code and response headers
    def patch_expedia_listing_connectivity_with_http_info(id, update_expedia_listing_connectivity_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.patch_expedia_listing_connectivity ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.patch_expedia_listing_connectivity"
      end
      # verify the required parameter 'update_expedia_listing_connectivity_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_connectivity_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_connectivity_request' when calling ExpediaApi.patch_expedia_listing_connectivity"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/connectivity'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_connectivity_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateExpediaListingConnectivity200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.patch_expedia_listing_connectivity",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#patch_expedia_listing_connectivity\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Re-read an Expedia property
    # Re-read the property, its room types and rate plans from Partner Central — after editing it in Partner Central directly. Async: returns a `jobId`.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param [Hash] opts the optional parameters
    # @return [ExpediaJobAccepted]
    def refresh_expedia_property(property_id, opts = {})
      data, _status_code, _headers = refresh_expedia_property_with_http_info(property_id, opts)
      data
    end

    # Re-read an Expedia property
    # Re-read the property, its room types and rate plans from Partner Central — after editing it in Partner Central directly. Async: returns a &#x60;jobId&#x60;.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param [Hash] opts the optional parameters
    # @return [Array<(ExpediaJobAccepted, Integer, Hash)>] ExpediaJobAccepted data, response status code and response headers
    def refresh_expedia_property_with_http_info(property_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.refresh_expedia_property ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling ExpediaApi.refresh_expedia_property"
      end
      pattern = Regexp.new(/^[0-9]+$/)
      if @api_client.config.client_side_validation && property_id !~ pattern
        fail ArgumentError, "invalid value for 'property_id' when calling ExpediaApi.refresh_expedia_property, must conform to the pattern #{pattern}."
      end

      # resource path
      local_var_path = '/v1/channels/expedia/properties/{propertyId}/refresh'.sub('{propertyId}', CGI.escape(property_id.to_s))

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
      return_type = opts[:debug_return_type] || 'ExpediaJobAccepted'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.refresh_expedia_property",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#refresh_expedia_property\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Remove the temporary closure
    # Reopens the property.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def remove_expedia_listing_closure(id, opts = {})
      data, _status_code, _headers = remove_expedia_listing_closure_with_http_info(id, opts)
      data
    end

    # Remove the temporary closure
    # Reopens the property.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def remove_expedia_listing_closure_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.remove_expedia_listing_closure ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.remove_expedia_listing_closure"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/closures'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.remove_expedia_listing_closure",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#remove_expedia_listing_closure\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Reorder the photos
    # Ranks the photos 1..n in this order. Partner Central stores the rank; for a live property Expedia may still order photos itself.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param reorder_expedia_listing_photos_request [ReorderExpediaListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def reorder_expedia_listing_photos(id, reorder_expedia_listing_photos_request, opts = {})
      data, _status_code, _headers = reorder_expedia_listing_photos_with_http_info(id, reorder_expedia_listing_photos_request, opts)
      data
    end

    # Reorder the photos
    # Ranks the photos 1..n in this order. Partner Central stores the rank; for a live property Expedia may still order photos itself.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param reorder_expedia_listing_photos_request [ReorderExpediaListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def reorder_expedia_listing_photos_with_http_info(id, reorder_expedia_listing_photos_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.reorder_expedia_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.reorder_expedia_listing_photos"
      end
      # verify the required parameter 'reorder_expedia_listing_photos_request' is set
      if @api_client.config.client_side_validation && reorder_expedia_listing_photos_request.nil?
        fail ArgumentError, "Missing the required parameter 'reorder_expedia_listing_photos_request' when calling ExpediaApi.reorder_expedia_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/photos/order'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(reorder_expedia_listing_photos_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.reorder_expedia_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#reorder_expedia_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Request a name or phone change
    # Opens a case with Expedia support for the property name (`kind: name`) or phone (`kind: phone`); Expedia answers by email.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param request_expedia_listing_details_change_request [RequestExpediaListingDetailsChangeRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration202Response]
    def request_expedia_listing_details_change(id, request_expedia_listing_details_change_request, opts = {})
      data, _status_code, _headers = request_expedia_listing_details_change_with_http_info(id, request_expedia_listing_details_change_request, opts)
      data
    end

    # Request a name or phone change
    # Opens a case with Expedia support for the property name (&#x60;kind: name&#x60;) or phone (&#x60;kind: phone&#x60;); Expedia answers by email.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param request_expedia_listing_details_change_request [RequestExpediaListingDetailsChangeRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration202Response, Integer, Hash)>] CreateExpediaAlteration202Response data, response status code and response headers
    def request_expedia_listing_details_change_with_http_info(id, request_expedia_listing_details_change_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.request_expedia_listing_details_change ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.request_expedia_listing_details_change"
      end
      # verify the required parameter 'request_expedia_listing_details_change_request' is set
      if @api_client.config.client_side_validation && request_expedia_listing_details_change_request.nil?
        fail ArgumentError, "Missing the required parameter 'request_expedia_listing_details_change_request' when calling ExpediaApi.request_expedia_listing_details_change"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/details'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(request_expedia_listing_details_change_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration202Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.request_expedia_listing_details_change",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#request_expedia_listing_details_change\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Request an address change
    # Opens a case with Expedia support (\"Request changes to basic property information\"); Expedia answers by email. `description`: what should change.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param request_expedia_listing_location_change_request [RequestExpediaListingLocationChangeRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration202Response]
    def request_expedia_listing_location_change(id, request_expedia_listing_location_change_request, opts = {})
      data, _status_code, _headers = request_expedia_listing_location_change_with_http_info(id, request_expedia_listing_location_change_request, opts)
      data
    end

    # Request an address change
    # Opens a case with Expedia support (\&quot;Request changes to basic property information\&quot;); Expedia answers by email. &#x60;description&#x60;: what should change.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param request_expedia_listing_location_change_request [RequestExpediaListingLocationChangeRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration202Response, Integer, Hash)>] CreateExpediaAlteration202Response data, response status code and response headers
    def request_expedia_listing_location_change_with_http_info(id, request_expedia_listing_location_change_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.request_expedia_listing_location_change ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.request_expedia_listing_location_change"
      end
      # verify the required parameter 'request_expedia_listing_location_change_request' is set
      if @api_client.config.client_side_validation && request_expedia_listing_location_change_request.nil?
        fail ArgumentError, "Missing the required parameter 'request_expedia_listing_location_change_request' when calling ExpediaApi.request_expedia_listing_location_change"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/location'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(request_expedia_listing_location_change_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration202Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.request_expedia_listing_location_change",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#request_expedia_listing_location_change\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Ask a guest for a review
    # Sends `message` with Expedia's review request to the guest of the stay.
    # @param id [Integer] Repull review id (GET /v1/reviews?platform&#x3D;expedia).
    # @param request_expedia_review_request [RequestExpediaReviewRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def request_expedia_review(id, request_expedia_review_request, opts = {})
      data, _status_code, _headers = request_expedia_review_with_http_info(id, request_expedia_review_request, opts)
      data
    end

    # Ask a guest for a review
    # Sends &#x60;message&#x60; with Expedia&#39;s review request to the guest of the stay.
    # @param id [Integer] Repull review id (GET /v1/reviews?platform&#x3D;expedia).
    # @param request_expedia_review_request [RequestExpediaReviewRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def request_expedia_review_with_http_info(id, request_expedia_review_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.request_expedia_review ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.request_expedia_review"
      end
      # verify the required parameter 'request_expedia_review_request' is set
      if @api_client.config.client_side_validation && request_expedia_review_request.nil?
        fail ArgumentError, "Missing the required parameter 'request_expedia_review_request' when calling ExpediaApi.request_expedia_review"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/reviews/{id}/request-review'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(request_expedia_review_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.request_expedia_review",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#request_expedia_review\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create or update an Expedia room type
    # Create a room type (or update one, with `roomType.roomTypeId`): layout, unit count, occupancy, base rate and amenities. Async: returns a `jobId`.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param save_expedia_room_type_request [SaveExpediaRoomTypeRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ExpediaJobAccepted]
    def save_expedia_room_type(property_id, save_expedia_room_type_request, opts = {})
      data, _status_code, _headers = save_expedia_room_type_with_http_info(property_id, save_expedia_room_type_request, opts)
      data
    end

    # Create or update an Expedia room type
    # Create a room type (or update one, with &#x60;roomType.roomTypeId&#x60;): layout, unit count, occupancy, base rate and amenities. Async: returns a &#x60;jobId&#x60;.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param save_expedia_room_type_request [SaveExpediaRoomTypeRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ExpediaJobAccepted, Integer, Hash)>] ExpediaJobAccepted data, response status code and response headers
    def save_expedia_room_type_with_http_info(property_id, save_expedia_room_type_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.save_expedia_room_type ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling ExpediaApi.save_expedia_room_type"
      end
      pattern = Regexp.new(/^[0-9]+$/)
      if @api_client.config.client_side_validation && property_id !~ pattern
        fail ArgumentError, "invalid value for 'property_id' when calling ExpediaApi.save_expedia_room_type, must conform to the pattern #{pattern}."
      end

      # verify the required parameter 'save_expedia_room_type_request' is set
      if @api_client.config.client_side_validation && save_expedia_room_type_request.nil?
        fail ArgumentError, "Missing the required parameter 'save_expedia_room_type_request' when calling ExpediaApi.save_expedia_room_type"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/properties/{propertyId}/room-types'.sub('{propertyId}', CGI.escape(property_id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(save_expedia_room_type_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ExpediaJobAccepted'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.save_expedia_room_type",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#save_expedia_room_type\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the cover photo
    # Partner Central's \"preferred primary photo\" of the property.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param set_expedia_listing_cover_photo_request [SetExpediaListingCoverPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def set_expedia_listing_cover_photo(id, set_expedia_listing_cover_photo_request, opts = {})
      data, _status_code, _headers = set_expedia_listing_cover_photo_with_http_info(id, set_expedia_listing_cover_photo_request, opts)
      data
    end

    # Set the cover photo
    # Partner Central&#39;s \&quot;preferred primary photo\&quot; of the property.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param set_expedia_listing_cover_photo_request [SetExpediaListingCoverPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def set_expedia_listing_cover_photo_with_http_info(id, set_expedia_listing_cover_photo_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.set_expedia_listing_cover_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.set_expedia_listing_cover_photo"
      end
      # verify the required parameter 'set_expedia_listing_cover_photo_request' is set
      if @api_client.config.client_side_validation && set_expedia_listing_cover_photo_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_expedia_listing_cover_photo_request' when calling ExpediaApi.set_expedia_listing_cover_photo"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/photos/cover'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_expedia_listing_cover_photo_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.set_expedia_listing_cover_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#set_expedia_listing_cover_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Activate or deactivate a rate plan
    # **Deprecated** — use `PATCH /v1/listings/{id}/rate-plans/expedia:{ratePlanId} with `active``, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  `active: false` deactivates, `true` reactivates. A linked package plan follows its parent.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param rate_plan_id [String] Expedia rate plan id (GET …/rates).
    # @param set_expedia_listing_rate_plan_status_request [SetExpediaListingRatePlanStatusRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def set_expedia_listing_rate_plan_status(id, rate_plan_id, set_expedia_listing_rate_plan_status_request, opts = {})
      data, _status_code, _headers = set_expedia_listing_rate_plan_status_with_http_info(id, rate_plan_id, set_expedia_listing_rate_plan_status_request, opts)
      data
    end

    # Activate or deactivate a rate plan
    # **Deprecated** — use &#x60;PATCH /v1/listings/{id}/rate-plans/expedia:{ratePlanId} with &#x60;active&#x60;&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  &#x60;active: false&#x60; deactivates, &#x60;true&#x60; reactivates. A linked package plan follows its parent.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param rate_plan_id [String] Expedia rate plan id (GET …/rates).
    # @param set_expedia_listing_rate_plan_status_request [SetExpediaListingRatePlanStatusRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def set_expedia_listing_rate_plan_status_with_http_info(id, rate_plan_id, set_expedia_listing_rate_plan_status_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.set_expedia_listing_rate_plan_status ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.set_expedia_listing_rate_plan_status"
      end
      # verify the required parameter 'rate_plan_id' is set
      if @api_client.config.client_side_validation && rate_plan_id.nil?
        fail ArgumentError, "Missing the required parameter 'rate_plan_id' when calling ExpediaApi.set_expedia_listing_rate_plan_status"
      end
      # verify the required parameter 'set_expedia_listing_rate_plan_status_request' is set
      if @api_client.config.client_side_validation && set_expedia_listing_rate_plan_status_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_expedia_listing_rate_plan_status_request' when calling ExpediaApi.set_expedia_listing_rate_plan_status"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rates/{ratePlanId}/status'.sub('{id}', CGI.escape(id.to_s)).sub('{ratePlanId}', CGI.escape(rate_plan_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_expedia_listing_rate_plan_status_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.set_expedia_listing_rate_plan_status",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#set_expedia_listing_rate_plan_status\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Close the property's room types
    # Closes the room types (default: all) in Partner Central for two years (or `start`–`end`) — Partner Central's open/close rooms. Rates, restrictions and units are left alone; POST …/online reopens them.
    # @param property_id [String] 
    # @param set_expedia_property_offline_request [SetExpediaPropertyOfflineRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def set_expedia_property_offline(property_id, set_expedia_property_offline_request, opts = {})
      data, _status_code, _headers = set_expedia_property_offline_with_http_info(property_id, set_expedia_property_offline_request, opts)
      data
    end

    # Close the property&#39;s room types
    # Closes the room types (default: all) in Partner Central for two years (or &#x60;start&#x60;–&#x60;end&#x60;) — Partner Central&#39;s open/close rooms. Rates, restrictions and units are left alone; POST …/online reopens them.
    # @param property_id [String] 
    # @param set_expedia_property_offline_request [SetExpediaPropertyOfflineRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def set_expedia_property_offline_with_http_info(property_id, set_expedia_property_offline_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.set_expedia_property_offline ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling ExpediaApi.set_expedia_property_offline"
      end
      # verify the required parameter 'set_expedia_property_offline_request' is set
      if @api_client.config.client_side_validation && set_expedia_property_offline_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_expedia_property_offline_request' when calling ExpediaApi.set_expedia_property_offline"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/properties/{propertyId}/offline'.sub('{propertyId}', CGI.escape(property_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_expedia_property_offline_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.set_expedia_property_offline",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#set_expedia_property_offline\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Reopen the property's room types
    # Reopens the room types (default: all) closed with POST …/offline.
    # @param property_id [String] 
    # @param set_expedia_property_offline_request [SetExpediaPropertyOfflineRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def set_expedia_property_online(property_id, set_expedia_property_offline_request, opts = {})
      data, _status_code, _headers = set_expedia_property_online_with_http_info(property_id, set_expedia_property_offline_request, opts)
      data
    end

    # Reopen the property&#39;s room types
    # Reopens the room types (default: all) closed with POST …/offline.
    # @param property_id [String] 
    # @param set_expedia_property_offline_request [SetExpediaPropertyOfflineRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def set_expedia_property_online_with_http_info(property_id, set_expedia_property_offline_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.set_expedia_property_online ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling ExpediaApi.set_expedia_property_online"
      end
      # verify the required parameter 'set_expedia_property_offline_request' is set
      if @api_client.config.client_side_validation && set_expedia_property_offline_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_expedia_property_offline_request' when calling ExpediaApi.set_expedia_property_online"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/properties/{propertyId}/online'.sub('{propertyId}', CGI.escape(property_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_expedia_property_offline_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.set_expedia_property_online",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#set_expedia_property_online\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the arrival instructions
    # Sets and reads back the booking's access instructions (`supported: false` on Expedia-model bookings).
    # @param code [String] The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number.
    # @param set_expedia_reservation_access_instructions_request [SetExpediaReservationAccessInstructionsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def set_expedia_reservation_access_instructions(code, set_expedia_reservation_access_instructions_request, opts = {})
      data, _status_code, _headers = set_expedia_reservation_access_instructions_with_http_info(code, set_expedia_reservation_access_instructions_request, opts)
      data
    end

    # Set the arrival instructions
    # Sets and reads back the booking&#39;s access instructions (&#x60;supported: false&#x60; on Expedia-model bookings).
    # @param code [String] The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number.
    # @param set_expedia_reservation_access_instructions_request [SetExpediaReservationAccessInstructionsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def set_expedia_reservation_access_instructions_with_http_info(code, set_expedia_reservation_access_instructions_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.set_expedia_reservation_access_instructions ...'
      end
      # verify the required parameter 'code' is set
      if @api_client.config.client_side_validation && code.nil?
        fail ArgumentError, "Missing the required parameter 'code' when calling ExpediaApi.set_expedia_reservation_access_instructions"
      end
      # verify the required parameter 'set_expedia_reservation_access_instructions_request' is set
      if @api_client.config.client_side_validation && set_expedia_reservation_access_instructions_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_expedia_reservation_access_instructions_request' when calling ExpediaApi.set_expedia_reservation_access_instructions"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/reservations/{code}/access-instructions'.sub('{code}', CGI.escape(code.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_expedia_reservation_access_instructions_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.set_expedia_reservation_access_instructions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#set_expedia_reservation_access_instructions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Turn Expedia rates & availability sync on or off
    # On: the mapped listings' calendars (500 days) are pushed to Expedia, then kept in step as they change. Units for sale each night = mapped listings free that night; the rate is the room type's rate-source listing's price, or the lowest free unit's. Bookings come back as reservations on the unit they were assigned to.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param set_expedia_sync_request [SetExpediaSyncRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SetExpediaSync200Response]
    def set_expedia_sync(property_id, set_expedia_sync_request, opts = {})
      data, _status_code, _headers = set_expedia_sync_with_http_info(property_id, set_expedia_sync_request, opts)
      data
    end

    # Turn Expedia rates &amp; availability sync on or off
    # On: the mapped listings&#39; calendars (500 days) are pushed to Expedia, then kept in step as they change. Units for sale each night &#x3D; mapped listings free that night; the rate is the room type&#39;s rate-source listing&#39;s price, or the lowest free unit&#39;s. Bookings come back as reservations on the unit they were assigned to.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param set_expedia_sync_request [SetExpediaSyncRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SetExpediaSync200Response, Integer, Hash)>] SetExpediaSync200Response data, response status code and response headers
    def set_expedia_sync_with_http_info(property_id, set_expedia_sync_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.set_expedia_sync ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling ExpediaApi.set_expedia_sync"
      end
      pattern = Regexp.new(/^[0-9]+$/)
      if @api_client.config.client_side_validation && property_id !~ pattern
        fail ArgumentError, "invalid value for 'property_id' when calling ExpediaApi.set_expedia_sync, must conform to the pattern #{pattern}."
      end

      # verify the required parameter 'set_expedia_sync_request' is set
      if @api_client.config.client_side_validation && set_expedia_sync_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_expedia_sync_request' when calling ExpediaApi.set_expedia_sync"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/properties/{propertyId}/sync'.sub('{propertyId}', CGI.escape(property_id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_expedia_sync_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SetExpediaSync200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.set_expedia_sync",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#set_expedia_sync\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update an amenity module
    # Writes one amenity module (`moduleId`, e.g. `internet`, `parking`, `pets`) for the property, or (`scope: room`) only for this listing's room type. Each amenity: `amenityId`, `value`, and `exist: false` for Partner Central's \"no\". The read-back of the module is returned.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_amenities_request [UpdateExpediaListingAmenitiesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_amenities(id, update_expedia_listing_amenities_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_amenities_with_http_info(id, update_expedia_listing_amenities_request, opts)
      data
    end

    # Update an amenity module
    # Writes one amenity module (&#x60;moduleId&#x60;, e.g. &#x60;internet&#x60;, &#x60;parking&#x60;, &#x60;pets&#x60;) for the property, or (&#x60;scope: room&#x60;) only for this listing&#39;s room type. Each amenity: &#x60;amenityId&#x60;, &#x60;value&#x60;, and &#x60;exist: false&#x60; for Partner Central&#39;s \&quot;no\&quot;. The read-back of the module is returned.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_amenities_request [UpdateExpediaListingAmenitiesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_amenities_with_http_info(id, update_expedia_listing_amenities_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_amenities ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_amenities"
      end
      # verify the required parameter 'update_expedia_listing_amenities_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_amenities_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_amenities_request' when calling ExpediaApi.update_expedia_listing_amenities"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/amenities'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_amenities_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_amenities",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_amenities\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the listing's Expedia availability
    # **Deprecated** — use `PUT /v1/availability/{id}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-availability). It is removed only once no one calls it.  An alias of `PUT /v1/availability/{propertyId}` (the same write and answer, plus `expedia`), which also takes `operations[]` with different values per night. `channels` can only be `[\"expedia\"]` here (any other is `422 invalid_params` on `channels`); without it the write goes to every channel the listing is on. Writes the listing's calendar for `dates` and marks its Expedia room type's nights for the next rates & availability push, which recomputes the room type from all its units. The calendar is the listing's own: every channel the listing is on gets the change. The `expedia` entry in `synced.channels` is `queued`.
    # @param id [Integer] Repull listing id (mapped as a unit of an Expedia room type).
    # @param update_expedia_listing_availability_request [UpdateExpediaListingAvailabilityRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateExpediaListingAvailability200Response]
    def update_expedia_listing_availability(id, update_expedia_listing_availability_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_availability_with_http_info(id, update_expedia_listing_availability_request, opts)
      data
    end

    # Set the listing&#39;s Expedia availability
    # **Deprecated** — use &#x60;PUT /v1/availability/{id}&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-availability). It is removed only once no one calls it.  An alias of &#x60;PUT /v1/availability/{propertyId}&#x60; (the same write and answer, plus &#x60;expedia&#x60;), which also takes &#x60;operations[]&#x60; with different values per night. &#x60;channels&#x60; can only be &#x60;[\&quot;expedia\&quot;]&#x60; here (any other is &#x60;422 invalid_params&#x60; on &#x60;channels&#x60;); without it the write goes to every channel the listing is on. Writes the listing&#39;s calendar for &#x60;dates&#x60; and marks its Expedia room type&#39;s nights for the next rates &amp; availability push, which recomputes the room type from all its units. The calendar is the listing&#39;s own: every channel the listing is on gets the change. The &#x60;expedia&#x60; entry in &#x60;synced.channels&#x60; is &#x60;queued&#x60;.
    # @param id [Integer] Repull listing id (mapped as a unit of an Expedia room type).
    # @param update_expedia_listing_availability_request [UpdateExpediaListingAvailabilityRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateExpediaListingAvailability200Response, Integer, Hash)>] UpdateExpediaListingAvailability200Response data, response status code and response headers
    def update_expedia_listing_availability_with_http_info(id, update_expedia_listing_availability_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_availability ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_availability"
      end
      # verify the required parameter 'update_expedia_listing_availability_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_availability_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_availability_request' when calling ExpediaApi.update_expedia_listing_availability"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/availability'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_availability_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateExpediaListingAvailability200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update the booking settings
    # Check-in window / check-out time (`checkInOut`) and cutoff times (`cutoffTimes`). The same-day booking cut-off (`cutoffTimes.bookingCutoffTime` / `bookingCutoffDay`) is a deprecated alias of `sameDayCutoff` on `PATCH /v1/listings/{id}/settings`: same Partner Central write.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_booking_settings_request [UpdateExpediaListingBookingSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_booking_settings(id, update_expedia_listing_booking_settings_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_booking_settings_with_http_info(id, update_expedia_listing_booking_settings_request, opts)
      data
    end

    # Update the booking settings
    # Check-in window / check-out time (&#x60;checkInOut&#x60;) and cutoff times (&#x60;cutoffTimes&#x60;). The same-day booking cut-off (&#x60;cutoffTimes.bookingCutoffTime&#x60; / &#x60;bookingCutoffDay&#x60;) is a deprecated alias of &#x60;sameDayCutoff&#x60; on &#x60;PATCH /v1/listings/{id}/settings&#x60;: same Partner Central write.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_booking_settings_request [UpdateExpediaListingBookingSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_booking_settings_with_http_info(id, update_expedia_listing_booking_settings_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_booking_settings ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_booking_settings"
      end
      # verify the required parameter 'update_expedia_listing_booking_settings_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_booking_settings_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_booking_settings_request' when calling ExpediaApi.update_expedia_listing_booking_settings"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/booking-settings'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_booking_settings_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_booking_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_booking_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update a cancellation policy
    # Without `policyId`: the property's default policy — `window` 24, 48 or 72 (hours) or `nonrefundable`. With `policyId`: that policy's `name`, `window` (24h, 7d, 7d-14d, 14d-30d, nonrefundable, …) and `penalty` (first_night, two_nights, 50%, full, …). Partner Central offers each property its own set of windows.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_cancellation_policy_request [UpdateExpediaListingCancellationPolicyRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_cancellation_policy(id, update_expedia_listing_cancellation_policy_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_cancellation_policy_with_http_info(id, update_expedia_listing_cancellation_policy_request, opts)
      data
    end

    # Update a cancellation policy
    # Without &#x60;policyId&#x60;: the property&#39;s default policy — &#x60;window&#x60; 24, 48 or 72 (hours) or &#x60;nonrefundable&#x60;. With &#x60;policyId&#x60;: that policy&#39;s &#x60;name&#x60;, &#x60;window&#x60; (24h, 7d, 7d-14d, 14d-30d, nonrefundable, …) and &#x60;penalty&#x60; (first_night, two_nights, 50%, full, …). Partner Central offers each property its own set of windows.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_cancellation_policy_request [UpdateExpediaListingCancellationPolicyRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_cancellation_policy_with_http_info(id, update_expedia_listing_cancellation_policy_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_cancellation_policy ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_cancellation_policy"
      end
      # verify the required parameter 'update_expedia_listing_cancellation_policy_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_cancellation_policy_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_cancellation_policy_request' when calling ExpediaApi.update_expedia_listing_cancellation_policy"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/cancellation'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_cancellation_policy_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_cancellation_policy",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_cancellation_policy\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update the check-in / check-out guide
    # `checkInOut` (times, self check-in) and `checkOut`: the check-out tasks (`tasks`: ids from GET …/checkout-guide → true/false) and up to 3 free-text `instructions` (200 characters each; `[]` clears them). Shown publicly.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_checkin_guide_request [UpdateExpediaListingCheckinGuideRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_checkin_guide(id, update_expedia_listing_checkin_guide_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_checkin_guide_with_http_info(id, update_expedia_listing_checkin_guide_request, opts)
      data
    end

    # Update the check-in / check-out guide
    # &#x60;checkInOut&#x60; (times, self check-in) and &#x60;checkOut&#x60;: the check-out tasks (&#x60;tasks&#x60;: ids from GET …/checkout-guide → true/false) and up to 3 free-text &#x60;instructions&#x60; (200 characters each; &#x60;[]&#x60; clears them). Shown publicly.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_checkin_guide_request [UpdateExpediaListingCheckinGuideRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_checkin_guide_with_http_info(id, update_expedia_listing_checkin_guide_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_checkin_guide ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_checkin_guide"
      end
      # verify the required parameter 'update_expedia_listing_checkin_guide_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_checkin_guide_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_checkin_guide_request' when calling ExpediaApi.update_expedia_listing_checkin_guide"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/checkin-guide'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_checkin_guide_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_checkin_guide",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_checkin_guide\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Turn Rate Auto-Renewal off or on
    # Partner Central's Rates and inventory → Auto renewal for the listing's Expedia property: `rateAutoRenewal: false` stops Expedia extending the rates and availability by itself (what you want while Repull pushes the calendar), `true` turns it back on. Read back from Partner Central before answering; already at that value → `changed: false` and nothing is sent. Works whether or not Repull manages the property's rates. The channel manager connection and automatic rate match are read only.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_connectivity_request [UpdateExpediaListingConnectivityRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [UpdateExpediaListingConnectivity200Response]
    def update_expedia_listing_connectivity(id, update_expedia_listing_connectivity_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_connectivity_with_http_info(id, update_expedia_listing_connectivity_request, opts)
      data
    end

    # Turn Rate Auto-Renewal off or on
    # Partner Central&#39;s Rates and inventory → Auto renewal for the listing&#39;s Expedia property: &#x60;rateAutoRenewal: false&#x60; stops Expedia extending the rates and availability by itself (what you want while Repull pushes the calendar), &#x60;true&#x60; turns it back on. Read back from Partner Central before answering; already at that value → &#x60;changed: false&#x60; and nothing is sent. Works whether or not Repull manages the property&#39;s rates. The channel manager connection and automatic rate match are read only.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_connectivity_request [UpdateExpediaListingConnectivityRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(UpdateExpediaListingConnectivity200Response, Integer, Hash)>] UpdateExpediaListingConnectivity200Response data, response status code and response headers
    def update_expedia_listing_connectivity_with_http_info(id, update_expedia_listing_connectivity_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_connectivity ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_connectivity"
      end
      # verify the required parameter 'update_expedia_listing_connectivity_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_connectivity_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_connectivity_request' when calling ExpediaApi.update_expedia_listing_connectivity"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/connectivity'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_connectivity_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateExpediaListingConnectivity200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_connectivity",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_connectivity\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Descriptions (not editable on Expedia)
    # Always `422 not_editable_on_expedia`, with what to change instead.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_descriptions(id, opts = {})
      data, _status_code, _headers = update_expedia_listing_descriptions_with_http_info(id, opts)
      data
    end

    # Descriptions (not editable on Expedia)
    # Always &#x60;422 not_editable_on_expedia&#x60;, with what to change instead.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param [Hash] opts the optional parameters
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_descriptions_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_descriptions ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_descriptions"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/descriptions'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_descriptions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_descriptions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update a fee
    # A fee module (`moduleId`: mandatoryFeesFacilitiesAndServices, mandatoryFeesResortFee, parking, internet, breakfast, pets, …, with `amenities`), or a guest & occupancy fee (`guestFee`, with `FeeSetID` to update one). Partner Central has no delete for a guest fee: one on no rate plan is inactive.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_fees_request [UpdateExpediaListingFeesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_fees(id, update_expedia_listing_fees_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_fees_with_http_info(id, update_expedia_listing_fees_request, opts)
      data
    end

    # Update a fee
    # A fee module (&#x60;moduleId&#x60;: mandatoryFeesFacilitiesAndServices, mandatoryFeesResortFee, parking, internet, breakfast, pets, …, with &#x60;amenities&#x60;), or a guest &amp; occupancy fee (&#x60;guestFee&#x60;, with &#x60;FeeSetID&#x60; to update one). Partner Central has no delete for a guest fee: one on no rate plan is inactive.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_fees_request [UpdateExpediaListingFeesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_fees_with_http_info(id, update_expedia_listing_fees_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_fees ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_fees"
      end
      # verify the required parameter 'update_expedia_listing_fees_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_fees_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_fees_request' when calling ExpediaApi.update_expedia_listing_fees"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/fees'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_fees_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_fees",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_fees\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update the house rules
    # Writes the \"other policies\" module (`otherPolicies`) and / or the age policies & groups module (`ageAndGroups`), as amenity entries.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_house_rules_request [UpdateExpediaListingHouseRulesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_house_rules(id, update_expedia_listing_house_rules_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_house_rules_with_http_info(id, update_expedia_listing_house_rules_request, opts)
      data
    end

    # Update the house rules
    # Writes the \&quot;other policies\&quot; module (&#x60;otherPolicies&#x60;) and / or the age policies &amp; groups module (&#x60;ageAndGroups&#x60;), as amenity entries.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_house_rules_request [UpdateExpediaListingHouseRulesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_house_rules_with_http_info(id, update_expedia_listing_house_rules_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_house_rules ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_house_rules"
      end
      # verify the required parameter 'update_expedia_listing_house_rules_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_house_rules_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_house_rules_request' when calling ExpediaApi.update_expedia_listing_house_rules"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/house-rules'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_house_rules_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_house_rules",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_house_rules\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update the payment methods
    # The cards the property takes at the property (visa, mastercard, americanExpress, discover, jcb, dinersClub, carteBlanche, unionPay, debit) and cash.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_payment_terms_request [UpdateExpediaListingPaymentTermsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_payment_terms(id, update_expedia_listing_payment_terms_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_payment_terms_with_http_info(id, update_expedia_listing_payment_terms_request, opts)
      data
    end

    # Update the payment methods
    # The cards the property takes at the property (visa, mastercard, americanExpress, discover, jcb, dinersClub, carteBlanche, unionPay, debit) and cash.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_payment_terms_request [UpdateExpediaListingPaymentTermsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_payment_terms_with_http_info(id, update_expedia_listing_payment_terms_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_payment_terms ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_payment_terms"
      end
      # verify the required parameter 'update_expedia_listing_payment_terms_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_payment_terms_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_payment_terms_request' when calling ExpediaApi.update_expedia_listing_payment_terms"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/payment-terms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_payment_terms_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_payment_terms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_payment_terms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update the registration / permits
    # Saves Partner Central's regulatory settings (`settings`: the fields of GET …/permits with their values).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_permits_request [UpdateExpediaListingPermitsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_permits(id, update_expedia_listing_permits_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_permits_with_http_info(id, update_expedia_listing_permits_request, opts)
      data
    end

    # Update the registration / permits
    # Saves Partner Central&#39;s regulatory settings (&#x60;settings&#x60;: the fields of GET …/permits with their values).
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_permits_request [UpdateExpediaListingPermitsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_permits_with_http_info(id, update_expedia_listing_permits_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_permits ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_permits"
      end
      # verify the required parameter 'update_expedia_listing_permits_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_permits_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_permits_request' when calling ExpediaApi.update_expedia_listing_permits"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/permits'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_permits_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_permits",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_permits\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update a photo
    # Caption (alt text), label (`labels` id; null clears), the room types the photo is on (`room_type_ids`; [] takes it off every room) and `room_cover: true` — the photo becomes the cover of this listing's room type (`rooms[].roomCover` in GET), and is put on the room type if it is not on it yet.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_photo_request [UpdateExpediaListingPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_photo(id, update_expedia_listing_photo_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_photo_with_http_info(id, update_expedia_listing_photo_request, opts)
      data
    end

    # Update a photo
    # Caption (alt text), label (&#x60;labels&#x60; id; null clears), the room types the photo is on (&#x60;room_type_ids&#x60;; [] takes it off every room) and &#x60;room_cover: true&#x60; — the photo becomes the cover of this listing&#39;s room type (&#x60;rooms[].roomCover&#x60; in GET), and is put on the room type if it is not on it yet.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_photo_request [UpdateExpediaListingPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_photo_with_http_info(id, update_expedia_listing_photo_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_photo"
      end
      # verify the required parameter 'update_expedia_listing_photo_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_photo_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_photo_request' when calling ExpediaApi.update_expedia_listing_photo"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_photo_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the points of interest
    # The ids to show (Expedia place ids; up to 10). Ones left out are removed.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_points_of_interest_request [UpdateExpediaListingPointsOfInterestRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_points_of_interest(id, update_expedia_listing_points_of_interest_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_points_of_interest_with_http_info(id, update_expedia_listing_points_of_interest_request, opts)
      data
    end

    # Set the points of interest
    # The ids to show (Expedia place ids; up to 10). Ones left out are removed.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_points_of_interest_request [UpdateExpediaListingPointsOfInterestRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_points_of_interest_with_http_info(id, update_expedia_listing_points_of_interest_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_points_of_interest ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_points_of_interest"
      end
      # verify the required parameter 'update_expedia_listing_points_of_interest_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_points_of_interest_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_points_of_interest_request' when calling ExpediaApi.update_expedia_listing_points_of_interest"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/points-of-interest'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_points_of_interest_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_points_of_interest",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_points_of_interest\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the listing's Expedia prices
    # **Deprecated** — use `PUT /v1/availability/{id}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-availability). It is removed only once no one calls it.  An alias of `PUT /v1/availability/{propertyId}` (the same write and answer, plus `expedia`), which also takes `operations[]` with different values per night. `channels` can only be `[\"expedia\"]` here (any other is `422 invalid_params` on `channels`); without it the write goes to every channel the listing is on. Writes the listing's calendar for `dates` and marks its Expedia room type's nights for the next rates & availability push, which recomputes the room type from all its units. The calendar is the listing's own: every channel the listing is on gets the change. The `expedia` entry in `synced.channels` is `queued`. Open or close nights with `PUT /v1/channels/expedia/listings/{id}/availability`.
    # @param id [Integer] Repull listing id (mapped as a unit of an Expedia room type).
    # @param update_expedia_listing_pricing_request [UpdateExpediaListingPricingRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateExpediaListingAvailability200Response]
    def update_expedia_listing_pricing(id, update_expedia_listing_pricing_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_pricing_with_http_info(id, update_expedia_listing_pricing_request, opts)
      data
    end

    # Set the listing&#39;s Expedia prices
    # **Deprecated** — use &#x60;PUT /v1/availability/{id}&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-availability). It is removed only once no one calls it.  An alias of &#x60;PUT /v1/availability/{propertyId}&#x60; (the same write and answer, plus &#x60;expedia&#x60;), which also takes &#x60;operations[]&#x60; with different values per night. &#x60;channels&#x60; can only be &#x60;[\&quot;expedia\&quot;]&#x60; here (any other is &#x60;422 invalid_params&#x60; on &#x60;channels&#x60;); without it the write goes to every channel the listing is on. Writes the listing&#39;s calendar for &#x60;dates&#x60; and marks its Expedia room type&#39;s nights for the next rates &amp; availability push, which recomputes the room type from all its units. The calendar is the listing&#39;s own: every channel the listing is on gets the change. The &#x60;expedia&#x60; entry in &#x60;synced.channels&#x60; is &#x60;queued&#x60;. Open or close nights with &#x60;PUT /v1/channels/expedia/listings/{id}/availability&#x60;.
    # @param id [Integer] Repull listing id (mapped as a unit of an Expedia room type).
    # @param update_expedia_listing_pricing_request [UpdateExpediaListingPricingRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateExpediaListingAvailability200Response, Integer, Hash)>] UpdateExpediaListingAvailability200Response data, response status code and response headers
    def update_expedia_listing_pricing_with_http_info(id, update_expedia_listing_pricing_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_pricing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_pricing"
      end
      # verify the required parameter 'update_expedia_listing_pricing_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_pricing_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_pricing_request' when calling ExpediaApi.update_expedia_listing_pricing"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/pricing'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_pricing_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateExpediaListingAvailability200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update a rate plan
    # **Deprecated** — use `PATCH /v1/listings/{id}/rate-plans/expedia:{ratePlanId}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  Keys left out keep their value; null clears a restriction. The read-back and any field Partner Central did not take (`mismatches`) are returned.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param rate_plan_id [String] Expedia rate plan id (GET …/rates).
    # @param update_expedia_listing_rate_plan_request [UpdateExpediaListingRatePlanRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_rate_plan(id, rate_plan_id, update_expedia_listing_rate_plan_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, update_expedia_listing_rate_plan_request, opts)
      data
    end

    # Update a rate plan
    # **Deprecated** — use &#x60;PATCH /v1/listings/{id}/rate-plans/expedia:{ratePlanId}&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  Keys left out keep their value; null clears a restriction. The read-back and any field Partner Central did not take (&#x60;mismatches&#x60;) are returned.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param rate_plan_id [String] Expedia rate plan id (GET …/rates).
    # @param update_expedia_listing_rate_plan_request [UpdateExpediaListingRatePlanRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, update_expedia_listing_rate_plan_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_rate_plan ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_rate_plan"
      end
      # verify the required parameter 'rate_plan_id' is set
      if @api_client.config.client_side_validation && rate_plan_id.nil?
        fail ArgumentError, "Missing the required parameter 'rate_plan_id' when calling ExpediaApi.update_expedia_listing_rate_plan"
      end
      # verify the required parameter 'update_expedia_listing_rate_plan_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_rate_plan_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_rate_plan_request' when calling ExpediaApi.update_expedia_listing_rate_plan"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rates/{ratePlanId}'.sub('{id}', CGI.escape(id.to_s)).sub('{ratePlanId}', CGI.escape(rate_plan_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_rate_plan_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_rate_plan",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_rate_plan\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update the room type
    # Occupancy, smoking policy and spaces (bedrooms, beds), and the room name from Expedia's picklist (`name`: room type + up to 2 features — Expedia has no free-text room name). The unit count is never changed.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_room_request [UpdateExpediaListingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [CreateExpediaAlteration201Response]
    def update_expedia_listing_room(id, update_expedia_listing_room_request, opts = {})
      data, _status_code, _headers = update_expedia_listing_room_with_http_info(id, update_expedia_listing_room_request, opts)
      data
    end

    # Update the room type
    # Occupancy, smoking policy and spaces (bedrooms, beds), and the room name from Expedia&#39;s picklist (&#x60;name&#x60;: room type + up to 2 features — Expedia has no free-text room name). The unit count is never changed.
    # @param id [Integer] Repull listing id, mapped as a unit of an Expedia room type.
    # @param update_expedia_listing_room_request [UpdateExpediaListingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue the Partner Central job and answer 202 at once.
    # @return [Array<(CreateExpediaAlteration201Response, Integer, Hash)>] CreateExpediaAlteration201Response data, response status code and response headers
    def update_expedia_listing_room_with_http_info(id, update_expedia_listing_room_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_listing_room ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ExpediaApi.update_expedia_listing_room"
      end
      # verify the required parameter 'update_expedia_listing_room_request' is set
      if @api_client.config.client_side_validation && update_expedia_listing_room_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_expedia_listing_room_request' when calling ExpediaApi.update_expedia_listing_room"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/listings/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_expedia_listing_room_request)

      # return_type
      return_type = opts[:debug_return_type] || 'CreateExpediaAlteration201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_listing_room",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_listing_room\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Expedia property policies
    # Edit the property's policies and compliance in Partner Central. Send only what changes. Async: returns a `jobId`.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param expedia_property_update [ExpediaPropertyUpdate] 
    # @param [Hash] opts the optional parameters
    # @return [ExpediaJobAccepted]
    def update_expedia_property(property_id, expedia_property_update, opts = {})
      data, _status_code, _headers = update_expedia_property_with_http_info(property_id, expedia_property_update, opts)
      data
    end

    # Update Expedia property policies
    # Edit the property&#39;s policies and compliance in Partner Central. Send only what changes. Async: returns a &#x60;jobId&#x60;.
    # @param property_id [String] Expedia property ID (Partner Central).
    # @param expedia_property_update [ExpediaPropertyUpdate] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ExpediaJobAccepted, Integer, Hash)>] ExpediaJobAccepted data, response status code and response headers
    def update_expedia_property_with_http_info(property_id, expedia_property_update, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ExpediaApi.update_expedia_property ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling ExpediaApi.update_expedia_property"
      end
      pattern = Regexp.new(/^[0-9]+$/)
      if @api_client.config.client_side_validation && property_id !~ pattern
        fail ArgumentError, "invalid value for 'property_id' when calling ExpediaApi.update_expedia_property, must conform to the pattern #{pattern}."
      end

      # verify the required parameter 'expedia_property_update' is set
      if @api_client.config.client_side_validation && expedia_property_update.nil?
        fail ArgumentError, "Missing the required parameter 'expedia_property_update' when calling ExpediaApi.update_expedia_property"
      end
      # resource path
      local_var_path = '/v1/channels/expedia/properties/{propertyId}'.sub('{propertyId}', CGI.escape(property_id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(expedia_property_update)

      # return_type
      return_type = opts[:debug_return_type] || 'ExpediaJobAccepted'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ExpediaApi.update_expedia_property",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ExpediaApi#update_expedia_property\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
