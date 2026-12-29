=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class BookingComApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Acknowledge Booking.com reservations
    # Acknowledge one or more reservations so Booking.com removes them from the `new` queue. The body carries `reservation_ids` (non-empty array). Acknowledge only after you have durably persisted each reservation.  Only reservations that belong to this workspace can be acknowledged. If any id in `reservation_ids` is not one of this workspace's Booking.com reservations (`confirmationCode` on `GET /v1/reservations?platform=booking`), nothing is acknowledged and the response is `404 not_found` naming those ids in `reservation_ids`.
    # @param acknowledge_booking_reservations_request [AcknowledgeBookingReservationsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def acknowledge_booking_reservations(acknowledge_booking_reservations_request, opts = {})
      acknowledge_booking_reservations_with_http_info(acknowledge_booking_reservations_request, opts)
      nil
    end

    # Acknowledge Booking.com reservations
    # Acknowledge one or more reservations so Booking.com removes them from the &#x60;new&#x60; queue. The body carries &#x60;reservation_ids&#x60; (non-empty array). Acknowledge only after you have durably persisted each reservation.  Only reservations that belong to this workspace can be acknowledged. If any id in &#x60;reservation_ids&#x60; is not one of this workspace&#39;s Booking.com reservations (&#x60;confirmationCode&#x60; on &#x60;GET /v1/reservations?platform&#x3D;booking&#x60;), nothing is acknowledged and the response is &#x60;404 not_found&#x60; naming those ids in &#x60;reservation_ids&#x60;.
    # @param acknowledge_booking_reservations_request [AcknowledgeBookingReservationsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def acknowledge_booking_reservations_with_http_info(acknowledge_booking_reservations_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.acknowledge_booking_reservations ...'
      end
      # verify the required parameter 'acknowledge_booking_reservations_request' is set
      if @api_client.config.client_side_validation && acknowledge_booking_reservations_request.nil?
        fail ArgumentError, "Missing the required parameter 'acknowledge_booking_reservations_request' when calling BookingComApi.acknowledge_booking_reservations"
      end
      # resource path
      local_var_path = '/v1/channels/booking/reservations'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(acknowledge_booking_reservations_request)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.acknowledge_booking_reservations",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#acknowledge_booking_reservations\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Add photos to Booking.com
    # Add 1–20 photos from hosted http(s) image URLs (JPEG or PNG) Booking.com downloads, each with optional `tag_ids`. Booking.com processes them in the background (seconds to minutes); they then appear in `GET …/photos`. Put one in this listing's room gallery with `PATCH …/photos` `{ photo_id, room_gallery: true }`, make it the main photo with `PUT …/photos/cover`, move it with `PUT …/photos/order`.  Booking.com photos have no caption and Booking.com takes no image data: `caption` and `image` are refused with `422` naming the field.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param add_booking_listing_photos_request [AddBookingListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [AddBookingListingPhotos201Response]
    def add_booking_listing_photos(id, add_booking_listing_photos_request, opts = {})
      data, _status_code, _headers = add_booking_listing_photos_with_http_info(id, add_booking_listing_photos_request, opts)
      data
    end

    # Add photos to Booking.com
    # Add 1–20 photos from hosted http(s) image URLs (JPEG or PNG) Booking.com downloads, each with optional &#x60;tag_ids&#x60;. Booking.com processes them in the background (seconds to minutes); they then appear in &#x60;GET …/photos&#x60;. Put one in this listing&#39;s room gallery with &#x60;PATCH …/photos&#x60; &#x60;{ photo_id, room_gallery: true }&#x60;, make it the main photo with &#x60;PUT …/photos/cover&#x60;, move it with &#x60;PUT …/photos/order&#x60;.  Booking.com photos have no caption and Booking.com takes no image data: &#x60;caption&#x60; and &#x60;image&#x60; are refused with &#x60;422&#x60; naming the field.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param add_booking_listing_photos_request [AddBookingListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(AddBookingListingPhotos201Response, Integer, Hash)>] AddBookingListingPhotos201Response data, response status code and response headers
    def add_booking_listing_photos_with_http_info(id, add_booking_listing_photos_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.add_booking_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.add_booking_listing_photos"
      end
      # verify the required parameter 'add_booking_listing_photos_request' is set
      if @api_client.config.client_side_validation && add_booking_listing_photos_request.nil?
        fail ArgumentError, "Missing the required parameter 'add_booking_listing_photos_request' when calling BookingComApi.add_booking_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(add_booking_listing_photos_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AddBookingListingPhotos201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.add_booking_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#add_booking_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Take a property off sale / put it back, or open / close it (unlist/relist/open/close)
    # Stop this listing's Booking.com property being sold, or start it again. `id` is a **Repull listing id**, not a Booking.com hotel id, as on the GET.  **Booking.com has no unlist, so this is an availability write.** Airbnb has a real deactivate; Booking.com does not. `unlist` closes the mapped room across the whole forward window, so the property stops selling. `relist` is not its mirror image: it re-syncs the true calendar, so dates that are genuinely blocked (a reservation, an owner stay) stay blocked and only the closure `unlist` wrote lifts. Re-opening everything would sell dates that are not for sale.  **Which property gets closed.** A listing can be mapped to more than one Booking.com property — the same unit re-listed under a new property keeps its old mapping, and workspaces routinely sit on five or six. With exactly one, send nothing. With several, name one with `hotelId` (or `?hotel_id=`); omit it and the request is refused with **`409 ambiguous_booking_mapping`** listing the candidates, and nothing is written. That refusal matters more here than on a publish: writing content into the wrong property is recoverable, closing the wrong property's availability takes real inventory off sale while the property you meant keeps selling. Naming a property this listing is not mapped to is a `404` that names the ones it is.  **This does not change the listing in Repull.** `active` — what Repull bills and serves — is untouched by both actions and is deliberately not echoed in the response, so the two ideas can never be read as one field. To take a listing off the market on every channel at once, use `POST /v1/listings/{id}/offline`.  **Opening and closing the property on Booking.com.** `open` runs Booking.com's readiness check and, only if it passes, opens the property. On a property that is not ready it changes nothing and answers **`422 booking_rejected`** with Booking.com's own reasons in `blockers` (for example \"Room 1554900501 does not have kitchen or kitchenette\"), so it is safe to ask. It opens a property Booking.com has in a build stage (`XML: Being built`, `XML: Ready to open`) or closed; an open property answers `changed: false`. `close` closes the property on Booking.com, with an optional `reason` (default `PROPERTY_NOT_AVAILABLE`). An inactive listing cannot be opened (`403 listing_inactive`), and neither can a property another inactive listing shares.  **When Repull opens a property by itself.** Repull opens a Booking.com property automatically only while every listing mapped to it is active. Keep a listing that is not ready inactive and its property is never opened; activate it and Repull opens the property, provided Booking.com's own readiness check passes. Activate with `POST /v1/listings/status` (or `PATCH /v1/listings/{id}`); its response has a `bookingProperties` entry per property saying whether it opened. Deactivating never closes a property that is already open — use `close` for that.  Any other action returns a structured `422` naming the ones that are supported. To push content use `POST /v1/listings/{id}/publish/booking`; to map rooms use `POST /v1/connect/booking/map-rooms`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param booking_property_action_request [BookingPropertyActionRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;; the body wins when both are sent.
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [BookingPropertyActionResponse]
    def booking_property_action(id, booking_property_action_request, opts = {})
      data, _status_code, _headers = booking_property_action_with_http_info(id, booking_property_action_request, opts)
      data
    end

    # Take a property off sale / put it back, or open / close it (unlist/relist/open/close)
    # Stop this listing&#39;s Booking.com property being sold, or start it again. &#x60;id&#x60; is a **Repull listing id**, not a Booking.com hotel id, as on the GET.  **Booking.com has no unlist, so this is an availability write.** Airbnb has a real deactivate; Booking.com does not. &#x60;unlist&#x60; closes the mapped room across the whole forward window, so the property stops selling. &#x60;relist&#x60; is not its mirror image: it re-syncs the true calendar, so dates that are genuinely blocked (a reservation, an owner stay) stay blocked and only the closure &#x60;unlist&#x60; wrote lifts. Re-opening everything would sell dates that are not for sale.  **Which property gets closed.** A listing can be mapped to more than one Booking.com property — the same unit re-listed under a new property keeps its old mapping, and workspaces routinely sit on five or six. With exactly one, send nothing. With several, name one with &#x60;hotelId&#x60; (or &#x60;?hotel_id&#x3D;&#x60;); omit it and the request is refused with **&#x60;409 ambiguous_booking_mapping&#x60;** listing the candidates, and nothing is written. That refusal matters more here than on a publish: writing content into the wrong property is recoverable, closing the wrong property&#39;s availability takes real inventory off sale while the property you meant keeps selling. Naming a property this listing is not mapped to is a &#x60;404&#x60; that names the ones it is.  **This does not change the listing in Repull.** &#x60;active&#x60; — what Repull bills and serves — is untouched by both actions and is deliberately not echoed in the response, so the two ideas can never be read as one field. To take a listing off the market on every channel at once, use &#x60;POST /v1/listings/{id}/offline&#x60;.  **Opening and closing the property on Booking.com.** &#x60;open&#x60; runs Booking.com&#39;s readiness check and, only if it passes, opens the property. On a property that is not ready it changes nothing and answers **&#x60;422 booking_rejected&#x60;** with Booking.com&#39;s own reasons in &#x60;blockers&#x60; (for example \&quot;Room 1554900501 does not have kitchen or kitchenette\&quot;), so it is safe to ask. It opens a property Booking.com has in a build stage (&#x60;XML: Being built&#x60;, &#x60;XML: Ready to open&#x60;) or closed; an open property answers &#x60;changed: false&#x60;. &#x60;close&#x60; closes the property on Booking.com, with an optional &#x60;reason&#x60; (default &#x60;PROPERTY_NOT_AVAILABLE&#x60;). An inactive listing cannot be opened (&#x60;403 listing_inactive&#x60;), and neither can a property another inactive listing shares.  **When Repull opens a property by itself.** Repull opens a Booking.com property automatically only while every listing mapped to it is active. Keep a listing that is not ready inactive and its property is never opened; activate it and Repull opens the property, provided Booking.com&#39;s own readiness check passes. Activate with &#x60;POST /v1/listings/status&#x60; (or &#x60;PATCH /v1/listings/{id}&#x60;); its response has a &#x60;bookingProperties&#x60; entry per property saying whether it opened. Deactivating never closes a property that is already open — use &#x60;close&#x60; for that.  Any other action returns a structured &#x60;422&#x60; naming the ones that are supported. To push content use &#x60;POST /v1/listings/{id}/publish/booking&#x60;; to map rooms use &#x60;POST /v1/connect/booking/map-rooms&#x60;.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param booking_property_action_request [BookingPropertyActionRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;; the body wins when both are sent.
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(BookingPropertyActionResponse, Integer, Hash)>] BookingPropertyActionResponse data, response status code and response headers
    def booking_property_action_with_http_info(id, booking_property_action_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.booking_property_action ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.booking_property_action"
      end
      # verify the required parameter 'booking_property_action_request' is set
      if @api_client.config.client_side_validation && booking_property_action_request.nil?
        fail ArgumentError, "Missing the required parameter 'booking_property_action_request' when calling BookingComApi.booking_property_action"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling BookingComApi.booking_property_action, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(booking_property_action_request)

      # return_type
      return_type = opts[:debug_return_type] || 'BookingPropertyActionResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.booking_property_action",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#booking_property_action\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Booking.com property setup actions
    # **Official Booking.com connection only (raw Booking.com data).** Every action uses Booking.com's own property management API, so it works only for properties on the official Booking.com connection. An action on a `property_id` connected through the Booking.com Extranet login answers `422 not_available_on_extranet`.  Action-router for putting a property onto Booking.com — including building one from nothing. Select the step with `action`.  ## Opening a property  - `create-property` — create a NEW Booking.com property for a Repull listing (`listing_id`). Creates the property, its first room with the listing's beds, a rate plan and the room-rate product that makes the room sellable (under the listing's cancellation policy), sets the contact and invoice details and the facilities, seeds availability and rates, syncs the calendar, then runs Booking.com's readiness check and reports what still blocks opening in `warnings`. Send `contact` (`name`, `email`, `phone` in international form); without it the workspace owner is used, and a workspace with no usable contact is refused before anything is created. The listing's cleaning fee and pet fee are copied to the property as Booking.com charges (a pet fee only when the listing allows pets); send `copy_fees: false` to create it without them and set its charges yourself with `PUT /v1/channels/booking/charges` — later publishes then leave its charges alone. Returns 201.    **Full setup in one call.** `create-property` also takes `name`, `property_category`, `occupancy` (max guests / adults / children, bedrooms, beds, bathrooms and the bathroom layout), `rooms` (rooms and beds), `advance_booking` (`min_hours`, `max_days`), `pricing_type` (+ `max_occupancy` for `rlo`) and `accepted_payment_types`. Everything is checked before anything is created. Occupancy, rooms and the advance booking window are saved on the listing first, so the room is built from them and every later publish keeps them. Booking.com takes these in separate calls, so the answer lists each one in `steps` (`listing_content`, `property`, `contacts`, `invoice_details`, `accepted_payment_types`, `room`, `bathrooms`, `rate_plan`, `room_rate`, `pricing_type`, `calendar`, `advance_booking`, `open`) with `ok` and Booking.com's reason when it refused. A step that fails after the property exists does not undo it: it is listed with `ok: false` and in `warnings`, and can be retried on its own (`PATCH …/rooms/{roomId}`, `PATCH …/rate-plans/{ratePlanId}`, `POST /v1/channels/booking/content`, `PUT /v1/listings/{id}/content` + publish). Payments by Booking.com cannot be switched off through any Booking.com API — only in the Extranet or by your Booking.com account manager. - `add-room` — add another room type (and its sellable product) to a property (`listing_id`, `property_id`). Returns 201. - `add-unit` — raise the number of identical units on an existing room (`listing_id`, `property_id`, `room_id`). - `advance` — run Booking.com's readiness check for a property (`property_id`) and, when it passes, open it. Returns `checked`, `opened`, `sellable` and `blockers` — Booking.com's own reasons it cannot open yet.  ## Account and policy steps  - `create-legal-entity` — register a legal entity directly (returns 201). Not normally needed: see the legal-entity rules below. Repull records that this workspace created it. - `check-legal-status` — the status of one of this workspace's own legal entities (`leid`): one it created through Repull (`create-legal-entity`, or the one `create-property` registered), or one its Booking.com properties already run under. Returns `{ action, legalEntityId, legalEntity }`, `legalEntity` being Booking.com's legal details for it. Any other id answers `404 not_found`, the same as an unknown id: a legal entity's details are readable for any id on the connectivity-provider credentials every workspace shares, so Repull shows them only to the workspace that owns the entity. - `check-readiness` — whether a property is ready to open (`property_id`): `ready` and `blockers`, without trying to open it. - `open-property` — open the property for sale (`property_id`). Refused with `422 booking_rejected` naming the blockers when it is not ready. - `set-contacts` — set property contacts (`property_id`, `contacts` in Booking.com's Contacts API shape; at most one carries the `general` profile). - `set-policies` — add a cancellation policy (`property_id`, `policyCode`, optional `prepaymentRequired`). House rules, pets, children and the damage deposit are `POST /v1/channels/booking/content` with `type: \"settings\"`.  ## Three things about Booking.com that cost real money  **A newly created property is NOT sellable.** Booking.com opens it only when its readiness check passes, and the check names what is missing — a main photo still processing, no availability, a licence the region requires. The response always reports `status: \"being_built\"` and `sellable: false`, never a guess, with the reasons in `warnings`. Resolve them, then `advance`.  **A room with no ACTIVE rate plan is invisible.** Booking only renders rooms that have at least one active product linkage (room × rate plan). A room can be created successfully, return a `roomId`, and never appear on the property page. If `rateId` comes back `null` from `create-property` or `add-room`, that is exactly what happened: create a rate plan with `POST /v1/listings/{id}/rate-plans` (or reactivate one with `PATCH /v1/listings/{id}/rate-plans/{ratePlanId}` `{\"active\": true}`), then add the room again. More rate plans (non-refundable, breakfast, a derived discount) are created the same way.  **Room names are Booking.com's.** Travellers see one of Booking.com's standard names (\"Two-Bedroom Apartment\"), chosen from the listing's bedrooms. The listing's own name is kept as the operator-side reference, never shown to guests.  ## The legal entity is resolved, not asked for  A property is created against the legal entity Booking.com contracts with, invoices and pays. You do not normally send one:  1. If this workspace already creates properties under a legal entity, that one is reused. A second is never registered. 2. If it has none and the request carries `legal_entity` (`company_name`, `legal_contact_name`, `legal_contact_email`), one is registered and used. Booking.com emails the legal contact a contract; creation only succeeds once it is signed. 3. If it has none and no `legal_entity`, the request is refused with `422 legal_entity_required` naming the fields — a contracted company is never invented.  `legal_entity_id` overrides all of that. An id that already carries another workspace's properties is refused with `403 legal_entity_not_yours` before anything is created.  ## What you do not control  Properties are created against Booking's **production** target only. A test-target property cannot be sold through and there is no route back from one, so `target` is not a parameter — sending it changes nothing.  The property category comes from `property_category`, else the listing's existing Booking.com property, else the listing's property type (Apartment when it has none; Holiday home, Villa or Chalet when it says so). The initial room count is 1. Latitude and longitude come from the listing and are adjusted slightly to clear Booking.com's duplicate detection — send the property's true position on the listing and do not pre-adjust it yourself.  The property name comes from `name`, else the listing's guest title. Check-in/check-out times, capacity and price come from the listing; the currency is `currency`, else the listing's (see Currencies across channels: https://repull.dev/docs/currencies). Its postal code is taken from the listing's own `postalCode`; when the listing has none, it falls back to a connected Airbnb listing. A listing with neither is created without a postal code, so set `postalCode` on the listing first.  ## Guards  Every action that takes a `property_id` requires a property connected to this workspace; any other id returns `404 not_found`. Every action that takes a `listing_id` requires a listing in this workspace; any other id returns `404 not_found`.  `create-property` refuses a listing with no coordinates (`422 missing_coordinates`) before anything is created — creating a Booking.com property cannot be undone.  `create-property` is subject to the same published-listing gate as the dashboard: no plan, or the plan's listing limit reached, returns `403 billing_error` with `used` and `limit`, and nothing is created.  Returns `403 listing_inactive` when the listing — or any listing mapped to the Booking.com property — is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  If a property is created and a later step fails, the response is `422 booking_create_partial` carrying `property_id`. The property EXISTS. Do not retry `create-property`, which would open a second one — continue with `add-room` and `advance`.
    # @param booking_setup_request [BookingSetupRequest] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def booking_setup(booking_setup_request, opts = {})
      booking_setup_with_http_info(booking_setup_request, opts)
      nil
    end

    # Booking.com property setup actions
    # **Official Booking.com connection only (raw Booking.com data).** Every action uses Booking.com&#39;s own property management API, so it works only for properties on the official Booking.com connection. An action on a &#x60;property_id&#x60; connected through the Booking.com Extranet login answers &#x60;422 not_available_on_extranet&#x60;.  Action-router for putting a property onto Booking.com — including building one from nothing. Select the step with &#x60;action&#x60;.  ## Opening a property  - &#x60;create-property&#x60; — create a NEW Booking.com property for a Repull listing (&#x60;listing_id&#x60;). Creates the property, its first room with the listing&#39;s beds, a rate plan and the room-rate product that makes the room sellable (under the listing&#39;s cancellation policy), sets the contact and invoice details and the facilities, seeds availability and rates, syncs the calendar, then runs Booking.com&#39;s readiness check and reports what still blocks opening in &#x60;warnings&#x60;. Send &#x60;contact&#x60; (&#x60;name&#x60;, &#x60;email&#x60;, &#x60;phone&#x60; in international form); without it the workspace owner is used, and a workspace with no usable contact is refused before anything is created. The listing&#39;s cleaning fee and pet fee are copied to the property as Booking.com charges (a pet fee only when the listing allows pets); send &#x60;copy_fees: false&#x60; to create it without them and set its charges yourself with &#x60;PUT /v1/channels/booking/charges&#x60; — later publishes then leave its charges alone. Returns 201.    **Full setup in one call.** &#x60;create-property&#x60; also takes &#x60;name&#x60;, &#x60;property_category&#x60;, &#x60;occupancy&#x60; (max guests / adults / children, bedrooms, beds, bathrooms and the bathroom layout), &#x60;rooms&#x60; (rooms and beds), &#x60;advance_booking&#x60; (&#x60;min_hours&#x60;, &#x60;max_days&#x60;), &#x60;pricing_type&#x60; (+ &#x60;max_occupancy&#x60; for &#x60;rlo&#x60;) and &#x60;accepted_payment_types&#x60;. Everything is checked before anything is created. Occupancy, rooms and the advance booking window are saved on the listing first, so the room is built from them and every later publish keeps them. Booking.com takes these in separate calls, so the answer lists each one in &#x60;steps&#x60; (&#x60;listing_content&#x60;, &#x60;property&#x60;, &#x60;contacts&#x60;, &#x60;invoice_details&#x60;, &#x60;accepted_payment_types&#x60;, &#x60;room&#x60;, &#x60;bathrooms&#x60;, &#x60;rate_plan&#x60;, &#x60;room_rate&#x60;, &#x60;pricing_type&#x60;, &#x60;calendar&#x60;, &#x60;advance_booking&#x60;, &#x60;open&#x60;) with &#x60;ok&#x60; and Booking.com&#39;s reason when it refused. A step that fails after the property exists does not undo it: it is listed with &#x60;ok: false&#x60; and in &#x60;warnings&#x60;, and can be retried on its own (&#x60;PATCH …/rooms/{roomId}&#x60;, &#x60;PATCH …/rate-plans/{ratePlanId}&#x60;, &#x60;POST /v1/channels/booking/content&#x60;, &#x60;PUT /v1/listings/{id}/content&#x60; + publish). Payments by Booking.com cannot be switched off through any Booking.com API — only in the Extranet or by your Booking.com account manager. - &#x60;add-room&#x60; — add another room type (and its sellable product) to a property (&#x60;listing_id&#x60;, &#x60;property_id&#x60;). Returns 201. - &#x60;add-unit&#x60; — raise the number of identical units on an existing room (&#x60;listing_id&#x60;, &#x60;property_id&#x60;, &#x60;room_id&#x60;). - &#x60;advance&#x60; — run Booking.com&#39;s readiness check for a property (&#x60;property_id&#x60;) and, when it passes, open it. Returns &#x60;checked&#x60;, &#x60;opened&#x60;, &#x60;sellable&#x60; and &#x60;blockers&#x60; — Booking.com&#39;s own reasons it cannot open yet.  ## Account and policy steps  - &#x60;create-legal-entity&#x60; — register a legal entity directly (returns 201). Not normally needed: see the legal-entity rules below. Repull records that this workspace created it. - &#x60;check-legal-status&#x60; — the status of one of this workspace&#39;s own legal entities (&#x60;leid&#x60;): one it created through Repull (&#x60;create-legal-entity&#x60;, or the one &#x60;create-property&#x60; registered), or one its Booking.com properties already run under. Returns &#x60;{ action, legalEntityId, legalEntity }&#x60;, &#x60;legalEntity&#x60; being Booking.com&#39;s legal details for it. Any other id answers &#x60;404 not_found&#x60;, the same as an unknown id: a legal entity&#39;s details are readable for any id on the connectivity-provider credentials every workspace shares, so Repull shows them only to the workspace that owns the entity. - &#x60;check-readiness&#x60; — whether a property is ready to open (&#x60;property_id&#x60;): &#x60;ready&#x60; and &#x60;blockers&#x60;, without trying to open it. - &#x60;open-property&#x60; — open the property for sale (&#x60;property_id&#x60;). Refused with &#x60;422 booking_rejected&#x60; naming the blockers when it is not ready. - &#x60;set-contacts&#x60; — set property contacts (&#x60;property_id&#x60;, &#x60;contacts&#x60; in Booking.com&#39;s Contacts API shape; at most one carries the &#x60;general&#x60; profile). - &#x60;set-policies&#x60; — add a cancellation policy (&#x60;property_id&#x60;, &#x60;policyCode&#x60;, optional &#x60;prepaymentRequired&#x60;). House rules, pets, children and the damage deposit are &#x60;POST /v1/channels/booking/content&#x60; with &#x60;type: \&quot;settings\&quot;&#x60;.  ## Three things about Booking.com that cost real money  **A newly created property is NOT sellable.** Booking.com opens it only when its readiness check passes, and the check names what is missing — a main photo still processing, no availability, a licence the region requires. The response always reports &#x60;status: \&quot;being_built\&quot;&#x60; and &#x60;sellable: false&#x60;, never a guess, with the reasons in &#x60;warnings&#x60;. Resolve them, then &#x60;advance&#x60;.  **A room with no ACTIVE rate plan is invisible.** Booking only renders rooms that have at least one active product linkage (room × rate plan). A room can be created successfully, return a &#x60;roomId&#x60;, and never appear on the property page. If &#x60;rateId&#x60; comes back &#x60;null&#x60; from &#x60;create-property&#x60; or &#x60;add-room&#x60;, that is exactly what happened: create a rate plan with &#x60;POST /v1/listings/{id}/rate-plans&#x60; (or reactivate one with &#x60;PATCH /v1/listings/{id}/rate-plans/{ratePlanId}&#x60; &#x60;{\&quot;active\&quot;: true}&#x60;), then add the room again. More rate plans (non-refundable, breakfast, a derived discount) are created the same way.  **Room names are Booking.com&#39;s.** Travellers see one of Booking.com&#39;s standard names (\&quot;Two-Bedroom Apartment\&quot;), chosen from the listing&#39;s bedrooms. The listing&#39;s own name is kept as the operator-side reference, never shown to guests.  ## The legal entity is resolved, not asked for  A property is created against the legal entity Booking.com contracts with, invoices and pays. You do not normally send one:  1. If this workspace already creates properties under a legal entity, that one is reused. A second is never registered. 2. If it has none and the request carries &#x60;legal_entity&#x60; (&#x60;company_name&#x60;, &#x60;legal_contact_name&#x60;, &#x60;legal_contact_email&#x60;), one is registered and used. Booking.com emails the legal contact a contract; creation only succeeds once it is signed. 3. If it has none and no &#x60;legal_entity&#x60;, the request is refused with &#x60;422 legal_entity_required&#x60; naming the fields — a contracted company is never invented.  &#x60;legal_entity_id&#x60; overrides all of that. An id that already carries another workspace&#39;s properties is refused with &#x60;403 legal_entity_not_yours&#x60; before anything is created.  ## What you do not control  Properties are created against Booking&#39;s **production** target only. A test-target property cannot be sold through and there is no route back from one, so &#x60;target&#x60; is not a parameter — sending it changes nothing.  The property category comes from &#x60;property_category&#x60;, else the listing&#39;s existing Booking.com property, else the listing&#39;s property type (Apartment when it has none; Holiday home, Villa or Chalet when it says so). The initial room count is 1. Latitude and longitude come from the listing and are adjusted slightly to clear Booking.com&#39;s duplicate detection — send the property&#39;s true position on the listing and do not pre-adjust it yourself.  The property name comes from &#x60;name&#x60;, else the listing&#39;s guest title. Check-in/check-out times, capacity and price come from the listing; the currency is &#x60;currency&#x60;, else the listing&#39;s (see Currencies across channels: https://repull.dev/docs/currencies). Its postal code is taken from the listing&#39;s own &#x60;postalCode&#x60;; when the listing has none, it falls back to a connected Airbnb listing. A listing with neither is created without a postal code, so set &#x60;postalCode&#x60; on the listing first.  ## Guards  Every action that takes a &#x60;property_id&#x60; requires a property connected to this workspace; any other id returns &#x60;404 not_found&#x60;. Every action that takes a &#x60;listing_id&#x60; requires a listing in this workspace; any other id returns &#x60;404 not_found&#x60;.  &#x60;create-property&#x60; refuses a listing with no coordinates (&#x60;422 missing_coordinates&#x60;) before anything is created — creating a Booking.com property cannot be undone.  &#x60;create-property&#x60; is subject to the same published-listing gate as the dashboard: no plan, or the plan&#39;s listing limit reached, returns &#x60;403 billing_error&#x60; with &#x60;used&#x60; and &#x60;limit&#x60;, and nothing is created.  Returns &#x60;403 listing_inactive&#x60; when the listing — or any listing mapped to the Booking.com property — is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  If a property is created and a later step fails, the response is &#x60;422 booking_create_partial&#x60; carrying &#x60;property_id&#x60;. The property EXISTS. Do not retry &#x60;create-property&#x60;, which would open a second one — continue with &#x60;add-room&#x60; and &#x60;advance&#x60;.
    # @param booking_setup_request [BookingSetupRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def booking_setup_with_http_info(booking_setup_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.booking_setup ...'
      end
      # verify the required parameter 'booking_setup_request' is set
      if @api_client.config.client_side_validation && booking_setup_request.nil?
        fail ArgumentError, "Missing the required parameter 'booking_setup_request' when calling BookingComApi.booking_setup"
      end
      # resource path
      local_var_path = '/v1/channels/booking/setup'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(booking_setup_request)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.booking_setup",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#booking_setup\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the Booking.com host profile on many properties
    # Apply one host profile to several Booking.com properties, or to all of them, in one call. The body takes the same fields as `PUT /v1/channels/booking/properties/{id}/host-profile` (left-out fields stay as they are), plus exactly one of:  - `propertyIds`: Booking.com hotel ids (`hotelId` in `GET /v1/channels/booking/properties`); - `listingIds`: Repull listing ids, each resolved to its property; - `all: true`: every Booking.com property connected to this workspace.  Booking.com takes host profiles one property at a time, so Repull works on the properties in parallel and answers once all are done, with one result per property: `applied` (with `changed`, the parts written; `[]` when the property already matched), `failed` (with `errors`, Booking.com's reasons and request ids, and `changed`, what did land) or `skipped` (under `all: true`, a property Repull cannot change through the API: one connected through the Extranet login, or one with an inactive listing; `reason` says which). A property you named that cannot be changed is `failed`, not `skipped`.  The call is idempotent: running it again sends only what still differs, so it is safe to retry after a timeout or to rerun after fixing a failed property. `photoUrl` is downloaded once and uploaded to every property; a bad URL is refused (`422 photo_fetch_failed`) before any property is touched. Invalid fields are refused the same way.
    # @param booking_host_profile_bulk_update [BookingHostProfileBulkUpdate] 
    # @param [Hash] opts the optional parameters
    # @return [BookingHostProfileBulkResponse]
    def bulk_update_booking_host_profile(booking_host_profile_bulk_update, opts = {})
      data, _status_code, _headers = bulk_update_booking_host_profile_with_http_info(booking_host_profile_bulk_update, opts)
      data
    end

    # Set the Booking.com host profile on many properties
    # Apply one host profile to several Booking.com properties, or to all of them, in one call. The body takes the same fields as &#x60;PUT /v1/channels/booking/properties/{id}/host-profile&#x60; (left-out fields stay as they are), plus exactly one of:  - &#x60;propertyIds&#x60;: Booking.com hotel ids (&#x60;hotelId&#x60; in &#x60;GET /v1/channels/booking/properties&#x60;); - &#x60;listingIds&#x60;: Repull listing ids, each resolved to its property; - &#x60;all: true&#x60;: every Booking.com property connected to this workspace.  Booking.com takes host profiles one property at a time, so Repull works on the properties in parallel and answers once all are done, with one result per property: &#x60;applied&#x60; (with &#x60;changed&#x60;, the parts written; &#x60;[]&#x60; when the property already matched), &#x60;failed&#x60; (with &#x60;errors&#x60;, Booking.com&#39;s reasons and request ids, and &#x60;changed&#x60;, what did land) or &#x60;skipped&#x60; (under &#x60;all: true&#x60;, a property Repull cannot change through the API: one connected through the Extranet login, or one with an inactive listing; &#x60;reason&#x60; says which). A property you named that cannot be changed is &#x60;failed&#x60;, not &#x60;skipped&#x60;.  The call is idempotent: running it again sends only what still differs, so it is safe to retry after a timeout or to rerun after fixing a failed property. &#x60;photoUrl&#x60; is downloaded once and uploaded to every property; a bad URL is refused (&#x60;422 photo_fetch_failed&#x60;) before any property is touched. Invalid fields are refused the same way.
    # @param booking_host_profile_bulk_update [BookingHostProfileBulkUpdate] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(BookingHostProfileBulkResponse, Integer, Hash)>] BookingHostProfileBulkResponse data, response status code and response headers
    def bulk_update_booking_host_profile_with_http_info(booking_host_profile_bulk_update, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.bulk_update_booking_host_profile ...'
      end
      # verify the required parameter 'booking_host_profile_bulk_update' is set
      if @api_client.config.client_side_validation && booking_host_profile_bulk_update.nil?
        fail ArgumentError, "Missing the required parameter 'booking_host_profile_bulk_update' when calling BookingComApi.bulk_update_booking_host_profile"
      end
      # resource path
      local_var_path = '/v1/channels/booking/host-profile'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(booking_host_profile_bulk_update)

      # return_type
      return_type = opts[:debug_return_type] || 'BookingHostProfileBulkResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.bulk_update_booking_host_profile",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#bulk_update_booking_host_profile\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Subscribe to a Booking.com notification
    # **Not available through the API — always returns `403 forbidden`.** Booking.com notification subscriptions belong to the Repull platform account that every workspace shares: they are per notification type, not per property, so reading or changing them would affect every workspace. Booking.com events for your own properties are delivered through Repull webhooks — subscribe with `POST /v1/webhooks`.
    # @param create_booking_webhook_request [CreateBookingWebhookRequest] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def create_booking_webhook(create_booking_webhook_request, opts = {})
      create_booking_webhook_with_http_info(create_booking_webhook_request, opts)
      nil
    end

    # Subscribe to a Booking.com notification
    # **Not available through the API — always returns &#x60;403 forbidden&#x60;.** Booking.com notification subscriptions belong to the Repull platform account that every workspace shares: they are per notification type, not per property, so reading or changing them would affect every workspace. Booking.com events for your own properties are delivered through Repull webhooks — subscribe with &#x60;POST /v1/webhooks&#x60;.
    # @param create_booking_webhook_request [CreateBookingWebhookRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def create_booking_webhook_with_http_info(create_booking_webhook_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.create_booking_webhook ...'
      end
      # verify the required parameter 'create_booking_webhook_request' is set
      if @api_client.config.client_side_validation && create_booking_webhook_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_booking_webhook_request' when calling BookingComApi.create_booking_webhook"
      end
      # resource path
      local_var_path = '/v1/channels/booking/webhooks'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_booking_webhook_request)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.create_booking_webhook",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#create_booking_webhook\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Remove a Booking.com host photo or company logo
    # Remove the host photo or company logo from one Booking.com property's host profile. Nothing else in the profile changes. Removing a photo that is not there changes nothing (`changed: []`).
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property.
    # @return [BookingHostPhotoResponse]
    def delete_booking_host_photo(id, opts = {})
      data, _status_code, _headers = delete_booking_host_photo_with_http_info(id, opts)
      data
    end

    # Remove a Booking.com host photo or company logo
    # Remove the host photo or company logo from one Booking.com property&#39;s host profile. Nothing else in the profile changes. Removing a photo that is not there changes nothing (&#x60;changed: []&#x60;).
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property.
    # @return [Array<(BookingHostPhotoResponse, Integer, Hash)>] BookingHostPhotoResponse data, response status code and response headers
    def delete_booking_host_photo_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.delete_booking_host_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.delete_booking_host_photo"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}/host-profile/photo'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'BookingHostPhotoResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.delete_booking_host_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#delete_booking_host_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete Booking.com photos
    # Delete photos by `photoId` (comma-separated for several). A photo is deleted from the PROPERTY, so from every room's gallery too. Every id is checked first: one that is not on the property refuses the whole call with `404` and nothing is deleted. Booking.com refuses to delete the main photo while the property is open — set another one with `PUT …/photos/cover` first. Each photo is reported; some refused is `200` with `errors`, all refused is `422 booking_rejected`.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param photo_id [String] The &#x60;id&#x60; of the photo to delete (comma-separated for several).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [DeleteBookingListingPhotos200Response]
    def delete_booking_listing_photos(id, photo_id, opts = {})
      data, _status_code, _headers = delete_booking_listing_photos_with_http_info(id, photo_id, opts)
      data
    end

    # Delete Booking.com photos
    # Delete photos by &#x60;photoId&#x60; (comma-separated for several). A photo is deleted from the PROPERTY, so from every room&#39;s gallery too. Every id is checked first: one that is not on the property refuses the whole call with &#x60;404&#x60; and nothing is deleted. Booking.com refuses to delete the main photo while the property is open — set another one with &#x60;PUT …/photos/cover&#x60; first. Each photo is reported; some refused is &#x60;200&#x60; with &#x60;errors&#x60;, all refused is &#x60;422 booking_rejected&#x60;.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and &#x60;inRoomGallery&#x60; marks the ones in this listing&#39;s room gallery (Expedia&#39;s &#x60;onRoomType&#x60;). Photo ids are the &#x60;id&#x60;s of &#x60;GET …/photos&#x60;; a photo that is not on this listing&#39;s property is refused with &#x60;404&#x60; before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param photo_id [String] The &#x60;id&#x60; of the photo to delete (comma-separated for several).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(DeleteBookingListingPhotos200Response, Integer, Hash)>] DeleteBookingListingPhotos200Response data, response status code and response headers
    def delete_booking_listing_photos_with_http_info(id, photo_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.delete_booking_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.delete_booking_listing_photos"
      end
      # verify the required parameter 'photo_id' is set
      if @api_client.config.client_side_validation && photo_id.nil?
        fail ArgumentError, "Missing the required parameter 'photo_id' when calling BookingComApi.delete_booking_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'photoId'] = photo_id
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'DeleteBookingListingPhotos200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.delete_booking_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#delete_booking_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Unsubscribe from a Booking.com notification
    # **Not available through the API — always returns `403 forbidden`.** Booking.com notification subscriptions belong to the Repull platform account that every workspace shares: they are per notification type, not per property, so reading or changing them would affect every workspace. Booking.com events for your own properties are delivered through Repull webhooks — subscribe with `POST /v1/webhooks`.
    # @param notification_type [String] Booking.com CNS notification type to unsubscribe.
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def delete_booking_webhook(notification_type, opts = {})
      delete_booking_webhook_with_http_info(notification_type, opts)
      nil
    end

    # Unsubscribe from a Booking.com notification
    # **Not available through the API — always returns &#x60;403 forbidden&#x60;.** Booking.com notification subscriptions belong to the Repull platform account that every workspace shares: they are per notification type, not per property, so reading or changing them would affect every workspace. Booking.com events for your own properties are delivered through Repull webhooks — subscribe with &#x60;POST /v1/webhooks&#x60;.
    # @param notification_type [String] Booking.com CNS notification type to unsubscribe.
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def delete_booking_webhook_with_http_info(notification_type, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.delete_booking_webhook ...'
      end
      # verify the required parameter 'notification_type' is set
      if @api_client.config.client_side_validation && notification_type.nil?
        fail ArgumentError, "Missing the required parameter 'notification_type' when calling BookingComApi.delete_booking_webhook"
      end
      # resource path
      local_var_path = '/v1/channels/booking/webhooks'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'notification_type'] = notification_type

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
        :operation => :"BookingComApi.delete_booking_webhook",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#delete_booking_webhook\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read current Booking.com rates/availability/restrictions
    # **Deprecated** — use `GET /v1/availability?listing_ids=…&source=channel`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#booking-availability). It is removed only once no one calls it.  **Official Booking.com connection only (raw Booking.com data).** This reads Booking.com's own rates and availability API, so it answers only for properties on the official Booking.com connection. To read a listing's calendar on any channel and connection type, use `GET /v1/availability/{propertyId}`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Read the current rate, availability, and restriction state for a Booking.com property so you can reconcile before writing with the PUT on this path. Keyed by `property_id` (the Booking hotel id), symmetric with the PUT.  Proxies Booking's `getRoomRateAvailability` — the returned fields (price, rooms-to-sell, min/max stay, closed-to-arrival/departure, stop-sell) are whatever Booking.com emits for the window. `number_of_days` can be up to 366: Booking.com answers at most 31 days per read, so a longer window is read in 31-day pieces and merged into one answer. A listing-id-keyed equivalent is available at `GET /v1/channels/booking/listings/{id}/pricing`.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [String] Booking.com hotel/property id.
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date Window start (ISO YYYY-MM-DD). Without it the window starts today.
    # @option opts [Integer] :number_of_days Window length in days, 1 to 366. Booking.com itself answers at most 31 days per read: a longer window is read in consecutive 31-day Booking.com calls and merged, so &#x60;result&#x60; has every night of it in the same shape as a short read (each room once, its nights in date order). More than 366 returns &#x60;400 invalid_params&#x60;.
    # @option opts [String] :room_id Restrict to a single Booking.com room id.
    # @option opts [Boolean] :room_level Defaults to &#x60;true&#x60;: availability per room, which is how Booking.com keeps inventory. Send &#x60;false&#x60; for the per-rate read — its &#x60;roomsToSell&#x60; is often 0 for rooms that are on sale.
    # @return [BookingAvailabilityStateResponse]
    def get_booking_availability(property_id, opts = {})
      data, _status_code, _headers = get_booking_availability_with_http_info(property_id, opts)
      data
    end

    # Read current Booking.com rates/availability/restrictions
    # **Deprecated** — use &#x60;GET /v1/availability?listing_ids&#x3D;…&amp;source&#x3D;channel&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#booking-availability). It is removed only once no one calls it.  **Official Booking.com connection only (raw Booking.com data).** This reads Booking.com&#39;s own rates and availability API, so it answers only for properties on the official Booking.com connection. To read a listing&#39;s calendar on any channel and connection type, use &#x60;GET /v1/availability/{propertyId}&#x60;. For a property connected through the Booking.com Extranet login it answers &#x60;422 not_available_on_extranet&#x60; with the endpoint to use instead.  Read the current rate, availability, and restriction state for a Booking.com property so you can reconcile before writing with the PUT on this path. Keyed by &#x60;property_id&#x60; (the Booking hotel id), symmetric with the PUT.  Proxies Booking&#39;s &#x60;getRoomRateAvailability&#x60; — the returned fields (price, rooms-to-sell, min/max stay, closed-to-arrival/departure, stop-sell) are whatever Booking.com emits for the window. &#x60;number_of_days&#x60; can be up to 366: Booking.com answers at most 31 days per read, so a longer window is read in 31-day pieces and merged into one answer. A listing-id-keyed equivalent is available at &#x60;GET /v1/channels/booking/listings/{id}/pricing&#x60;.  &#x60;property_id&#x60; must be a Booking.com property connected to this workspace (&#x60;GET /v1/channels/booking/properties&#x60; lists them). Any other id — including one connected to a different workspace — returns &#x60;404 not_found&#x60;, the same answer as an id that does not exist.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [String] Booking.com hotel/property id.
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date Window start (ISO YYYY-MM-DD). Without it the window starts today.
    # @option opts [Integer] :number_of_days Window length in days, 1 to 366. Booking.com itself answers at most 31 days per read: a longer window is read in consecutive 31-day Booking.com calls and merged, so &#x60;result&#x60; has every night of it in the same shape as a short read (each room once, its nights in date order). More than 366 returns &#x60;400 invalid_params&#x60;.
    # @option opts [String] :room_id Restrict to a single Booking.com room id.
    # @option opts [Boolean] :room_level Defaults to &#x60;true&#x60;: availability per room, which is how Booking.com keeps inventory. Send &#x60;false&#x60; for the per-rate read — its &#x60;roomsToSell&#x60; is often 0 for rooms that are on sale.
    # @return [Array<(BookingAvailabilityStateResponse, Integer, Hash)>] BookingAvailabilityStateResponse data, response status code and response headers
    def get_booking_availability_with_http_info(property_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_availability ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling BookingComApi.get_booking_availability"
      end
      if @api_client.config.client_side_validation && !opts[:'number_of_days'].nil? && opts[:'number_of_days'] > 366
        fail ArgumentError, 'invalid value for "opts[:"number_of_days"]" when calling BookingComApi.get_booking_availability, must be smaller than or equal to 366.'
      end

      if @api_client.config.client_side_validation && !opts[:'number_of_days'].nil? && opts[:'number_of_days'] < 1
        fail ArgumentError, 'invalid value for "opts[:"number_of_days"]" when calling BookingComApi.get_booking_availability, must be greater than or equal to 1.'
      end

      # resource path
      local_var_path = '/v1/channels/booking/availability'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'property_id'] = property_id
      query_params[:'start_date'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'number_of_days'] = opts[:'number_of_days'] if !opts[:'number_of_days'].nil?
      query_params[:'room_id'] = opts[:'room_id'] if !opts[:'room_id'].nil?
      query_params[:'room_level'] = opts[:'room_level'] if !opts[:'room_level'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'BookingAvailabilityStateResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.get_booking_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Booking.com charges
    # **Official Booking.com connection only (raw Booking.com data).** This reads Booking.com's own charges API, which is available only on the official Booking.com connection; there is no unified equivalent. What a guest was charged on a stay is in the reservation's price breakdown on `GET /v1/reservations/{id}`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Fetch the extra-charge set (cleaning fee, resort fee, city tax, etc.) configured for a Booking.com property. Pass the Booking.com `property_id` as a query param — required.  The answer is Booking.com's envelope as before (`data.propertyCharges`, `data.roomCharges`, `errors`, `warnings`, `meta`) with `data.propertyId` and `data.currency` added: the property's Booking.com currency, in which every fixed `amount.value` is charged (`null` when Booking.com has not reported it yet). Each charge keeps Booking.com's structure (`chargeKey` + `chargePeriods`), so one read here can be sent back to `PUT` as is.  A property whose access Booking.com withdrew (Booking.com 403, code 497 \"Authorization error\") answers `403 connection_reauth_required`: reconnect it with `POST /v1/connect/booking`; retrying will not help.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [String] Booking.com hotel/property id.
    # @param [Hash] opts the optional parameters
    # @return [GetBookingCharges200Response]
    def get_booking_charges(property_id, opts = {})
      data, _status_code, _headers = get_booking_charges_with_http_info(property_id, opts)
      data
    end

    # Get Booking.com charges
    # **Official Booking.com connection only (raw Booking.com data).** This reads Booking.com&#39;s own charges API, which is available only on the official Booking.com connection; there is no unified equivalent. What a guest was charged on a stay is in the reservation&#39;s price breakdown on &#x60;GET /v1/reservations/{id}&#x60;. For a property connected through the Booking.com Extranet login it answers &#x60;422 not_available_on_extranet&#x60; with the endpoint to use instead.  Fetch the extra-charge set (cleaning fee, resort fee, city tax, etc.) configured for a Booking.com property. Pass the Booking.com &#x60;property_id&#x60; as a query param — required.  The answer is Booking.com&#39;s envelope as before (&#x60;data.propertyCharges&#x60;, &#x60;data.roomCharges&#x60;, &#x60;errors&#x60;, &#x60;warnings&#x60;, &#x60;meta&#x60;) with &#x60;data.propertyId&#x60; and &#x60;data.currency&#x60; added: the property&#39;s Booking.com currency, in which every fixed &#x60;amount.value&#x60; is charged (&#x60;null&#x60; when Booking.com has not reported it yet). Each charge keeps Booking.com&#39;s structure (&#x60;chargeKey&#x60; + &#x60;chargePeriods&#x60;), so one read here can be sent back to &#x60;PUT&#x60; as is.  A property whose access Booking.com withdrew (Booking.com 403, code 497 \&quot;Authorization error\&quot;) answers &#x60;403 connection_reauth_required&#x60;: reconnect it with &#x60;POST /v1/connect/booking&#x60;; retrying will not help.  &#x60;property_id&#x60; must be a Booking.com property connected to this workspace (&#x60;GET /v1/channels/booking/properties&#x60; lists them). Any other id — including one connected to a different workspace — returns &#x60;404 not_found&#x60;, the same answer as an id that does not exist.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [String] Booking.com hotel/property id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetBookingCharges200Response, Integer, Hash)>] GetBookingCharges200Response data, response status code and response headers
    def get_booking_charges_with_http_info(property_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_charges ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling BookingComApi.get_booking_charges"
      end
      # resource path
      local_var_path = '/v1/channels/booking/charges'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'property_id'] = property_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetBookingCharges200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.get_booking_charges",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_charges\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Booking.com content
    # Read one kind of content for a Booking.com property, straight from Booking.com.  | `type` | What it is | |---|---| | `photos` | The property's photos, across every page of Booking.com's photo list (if Repull has to stop early the answer says `truncated: true` with `truncatedReason`). Add `room_id` to read one room's gallery. To delete photos, set the order, the main photo or tags, use `/v1/channels/booking/listings/{id}/photos` (and `/photos/order`, `/photos/cover`), the same photo routes Airbnb and Vrbo have. | | `facilities` | Property facilities, or a room's with `room_id`. `GET` returns Booking.com's id with `name` — Booking.com's own name for it (`PARKING`, `WIRELESS_LAN`), from its Facilities meta list — and `category: null` (Booking.com's official API has no facility categories). Write back with the ids. | | `description` | The property description. Booking.com rewrites what you send into its own multilingual copy; allow about 3 hours to appear. | | `settings` | House rules, pets, children, damage deposit, invoice recipient, booking model. | | `policies` | Cancellation and prepayment policies. | | `licences` | The region's licence rules and the licence on file. | | `checkin_methods` | How guests get in (holiday homes). | | `contacts` | Who Booking.com contacts about the property. |  `amenities` is accepted as another name for `facilities`, and `descriptions` for `description`.  **Properties connected through the Booking.com Extranet login.** Booking.com's content API does not answer for them, so `facilities` and `policies` come from what Repull reads off the Extranet once a day, in the same shape, with `source: \"extranet\"` and `readAt`. Facilities list only what is present, with each one's `name` and `category`; `room_id` returns that room's amenities. Policies add each policy's `name`, `prepaymentDescription`, `nonRefundable` and the `ratePlans` that use it (`policyCode` is null), and the response adds `rules`: check-in and check-out times, house rules, children, age limit, internet, parking, damage deposit, extra charges, accepted cards and how guests get in. Other types, and every write, answer `422 not_available_on_extranet`; before the first read, `409 content_not_synced`. Neither means the connection needs reconnecting.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [String] Booking.com property id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Which content to read. (default to 'photos')
    # @option opts [String] :room_id A Booking.com room id, for &#x60;photos&#x60;, &#x60;facilities&#x60; and &#x60;licences&#x60;.
    # @return [BookingContentResponse]
    def get_booking_content(property_id, opts = {})
      data, _status_code, _headers = get_booking_content_with_http_info(property_id, opts)
      data
    end

    # Get Booking.com content
    # Read one kind of content for a Booking.com property, straight from Booking.com.  | &#x60;type&#x60; | What it is | |---|---| | &#x60;photos&#x60; | The property&#39;s photos, across every page of Booking.com&#39;s photo list (if Repull has to stop early the answer says &#x60;truncated: true&#x60; with &#x60;truncatedReason&#x60;). Add &#x60;room_id&#x60; to read one room&#39;s gallery. To delete photos, set the order, the main photo or tags, use &#x60;/v1/channels/booking/listings/{id}/photos&#x60; (and &#x60;/photos/order&#x60;, &#x60;/photos/cover&#x60;), the same photo routes Airbnb and Vrbo have. | | &#x60;facilities&#x60; | Property facilities, or a room&#39;s with &#x60;room_id&#x60;. &#x60;GET&#x60; returns Booking.com&#39;s id with &#x60;name&#x60; — Booking.com&#39;s own name for it (&#x60;PARKING&#x60;, &#x60;WIRELESS_LAN&#x60;), from its Facilities meta list — and &#x60;category: null&#x60; (Booking.com&#39;s official API has no facility categories). Write back with the ids. | | &#x60;description&#x60; | The property description. Booking.com rewrites what you send into its own multilingual copy; allow about 3 hours to appear. | | &#x60;settings&#x60; | House rules, pets, children, damage deposit, invoice recipient, booking model. | | &#x60;policies&#x60; | Cancellation and prepayment policies. | | &#x60;licences&#x60; | The region&#39;s licence rules and the licence on file. | | &#x60;checkin_methods&#x60; | How guests get in (holiday homes). | | &#x60;contacts&#x60; | Who Booking.com contacts about the property. |  &#x60;amenities&#x60; is accepted as another name for &#x60;facilities&#x60;, and &#x60;descriptions&#x60; for &#x60;description&#x60;.  **Properties connected through the Booking.com Extranet login.** Booking.com&#39;s content API does not answer for them, so &#x60;facilities&#x60; and &#x60;policies&#x60; come from what Repull reads off the Extranet once a day, in the same shape, with &#x60;source: \&quot;extranet\&quot;&#x60; and &#x60;readAt&#x60;. Facilities list only what is present, with each one&#39;s &#x60;name&#x60; and &#x60;category&#x60;; &#x60;room_id&#x60; returns that room&#39;s amenities. Policies add each policy&#39;s &#x60;name&#x60;, &#x60;prepaymentDescription&#x60;, &#x60;nonRefundable&#x60; and the &#x60;ratePlans&#x60; that use it (&#x60;policyCode&#x60; is null), and the response adds &#x60;rules&#x60;: check-in and check-out times, house rules, children, age limit, internet, parking, damage deposit, extra charges, accepted cards and how guests get in. Other types, and every write, answer &#x60;422 not_available_on_extranet&#x60;; before the first read, &#x60;409 content_not_synced&#x60;. Neither means the connection needs reconnecting.  &#x60;property_id&#x60; must be a Booking.com property connected to this workspace (&#x60;GET /v1/channels/booking/properties&#x60; lists them). Any other id — including one connected to a different workspace — returns &#x60;404 not_found&#x60;, the same answer as an id that does not exist.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [String] Booking.com property id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Which content to read. (default to 'photos')
    # @option opts [String] :room_id A Booking.com room id, for &#x60;photos&#x60;, &#x60;facilities&#x60; and &#x60;licences&#x60;.
    # @return [Array<(BookingContentResponse, Integer, Hash)>] BookingContentResponse data, response status code and response headers
    def get_booking_content_with_http_info(property_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_content ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling BookingComApi.get_booking_content"
      end
      allowable_values = ["photos", "facilities", "description", "settings", "policies", "licences", "checkin_methods", "contacts"]
      if @api_client.config.client_side_validation && opts[:'type'] && !allowable_values.include?(opts[:'type'])
        fail ArgumentError, "invalid value for \"type\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/booking/content'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'property_id'] = property_id
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?
      query_params[:'room_id'] = opts[:'room_id'] if !opts[:'room_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'BookingContentResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.get_booking_content",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_content\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a Booking.com property's host profile
    # Read the host profile Booking.com shows on the property page, live from Booking.com: the host or company name, whether it is a company, whether the host lives on site, the built / renovated / renting-since dates, the host photo or logo, the languages spoken, and the host messages per language.  `messages` is keyed by message type, then by Booking.com language code: `aboutHost` (Booking.com's `owner_info`, \"about the host\" or \"about the company\"), `neighbourhood` (`neighborhood_info`), `welcome` (`welcome_message`) and `familyTips` (Booking.com family tips). The shape is the same as the `PUT` body, so a read can be edited and sent back.  A property with no host profile yet answers with `profileExists: false` and empty fields, not an error.  The trader (professional host) declaration is not part of any Booking.com connectivity API; it is set in the Booking.com Extranet.  Refusals: `403 listing_inactive`, `422 not_available_on_extranet` (property connected through the Extranet login), `403 insufficient_access` (Booking.com refused Repull access to the property).
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The host profile of the Booking.com property this listing is published under.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. A read without it uses the oldest mapping (the rest are in &#x60;otherHotelIds&#x60;); a write without it is refused with &#x60;409 ambiguous_booking_mapping&#x60;.
    # @return [GetBookingHostProfile200Response]
    def get_booking_host_profile(id, opts = {})
      data, _status_code, _headers = get_booking_host_profile_with_http_info(id, opts)
      data
    end

    # Get a Booking.com property&#39;s host profile
    # Read the host profile Booking.com shows on the property page, live from Booking.com: the host or company name, whether it is a company, whether the host lives on site, the built / renovated / renting-since dates, the host photo or logo, the languages spoken, and the host messages per language.  &#x60;messages&#x60; is keyed by message type, then by Booking.com language code: &#x60;aboutHost&#x60; (Booking.com&#39;s &#x60;owner_info&#x60;, \&quot;about the host\&quot; or \&quot;about the company\&quot;), &#x60;neighbourhood&#x60; (&#x60;neighborhood_info&#x60;), &#x60;welcome&#x60; (&#x60;welcome_message&#x60;) and &#x60;familyTips&#x60; (Booking.com family tips). The shape is the same as the &#x60;PUT&#x60; body, so a read can be edited and sent back.  A property with no host profile yet answers with &#x60;profileExists: false&#x60; and empty fields, not an error.  The trader (professional host) declaration is not part of any Booking.com connectivity API; it is set in the Booking.com Extranet.  Refusals: &#x60;403 listing_inactive&#x60;, &#x60;422 not_available_on_extranet&#x60; (property connected through the Extranet login), &#x60;403 insufficient_access&#x60; (Booking.com refused Repull access to the property).
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The host profile of the Booking.com property this listing is published under.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. A read without it uses the oldest mapping (the rest are in &#x60;otherHotelIds&#x60;); a write without it is refused with &#x60;409 ambiguous_booking_mapping&#x60;.
    # @return [Array<(GetBookingHostProfile200Response, Integer, Hash)>] GetBookingHostProfile200Response data, response status code and response headers
    def get_booking_host_profile_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_host_profile ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.get_booking_host_profile"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}/host-profile'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetBookingHostProfile200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.get_booking_host_profile",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_host_profile\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get the Booking.com room details
    # The size (`interiorSize`, as on Vrbo) and the floors of the Booking.com room (unit) this listing is mapped to. Read live from Booking.com's Rooms API.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [GetBookingListingDetails200Response]
    def get_booking_listing_details(id, opts = {})
      data, _status_code, _headers = get_booking_listing_details_with_http_info(id, opts)
      data
    end

    # Get the Booking.com room details
    # The size (&#x60;interiorSize&#x60;, as on Vrbo) and the floors of the Booking.com room (unit) this listing is mapped to. Read live from Booking.com&#39;s Rooms API.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(GetBookingListingDetails200Response, Integer, Hash)>] GetBookingListingDetails200Response data, response status code and response headers
    def get_booking_listing_details_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_listing_details ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.get_booking_listing_details"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/details'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetBookingListingDetails200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.get_booking_listing_details",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_listing_details\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Booking.com pricing for a listing
    # Resolves the Repull listing id to its Booking.com `hotel_id` (via the room mapping the Connect flow records for the authenticated workspace), then proxies Booking's `getRoomRateAvailability` for the requested window. Pricing on Booking is per-room/per-rate-plan, so `room_id` and `room_level` flow through query params unchanged.  Mirrors the per-channel `/listings/{id}/pricing` shape used by Airbnb so SDK consumers can carry a Repull listing id across channels. `id` is a Repull listing id, never a Booking.com hotel id — the hotel-id surface is `/v1/channels/booking/availability`.  A listing can be published under several Booking.com properties. GET uses the oldest and reports the rest in `otherHotelIds`; PUT refuses with `409 ambiguous_booking_mapping` rather than push rates into a property it guessed at. `?hotel_id=` names the property explicitly for either.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. Resolved to a Booking.com hotel id via the workspace mapping.
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date 
    # @option opts [Integer] :number_of_days Window length in days, 1 to 366. Booking.com answers at most 31 days per read: a longer window is read in consecutive 31-day Booking.com calls and merged into one answer. More than 366 returns &#x60;400 invalid_params&#x60;.
    # @option opts [String] :room_id 
    # @option opts [Boolean] :room_level Defaults to &#x60;true&#x60;: availability per room, which is how Booking.com keeps inventory. Send &#x60;false&#x60; for the per-rate read — its &#x60;roomsToSell&#x60; is often 0 for rooms that are on sale.
    # @option opts [String] :hotel_id Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in &#x60;otherHotelIds&#x60;), while a write is refused with &#x60;409 ambiguous_booking_mapping&#x60; rather than guess. &#x60;GET /v1/channels/booking/properties&#x60; lists the valid ids.
    # @return [BookingPricingResponse]
    def get_booking_listing_pricing(id, opts = {})
      data, _status_code, _headers = get_booking_listing_pricing_with_http_info(id, opts)
      data
    end

    # Get Booking.com pricing for a listing
    # Resolves the Repull listing id to its Booking.com &#x60;hotel_id&#x60; (via the room mapping the Connect flow records for the authenticated workspace), then proxies Booking&#39;s &#x60;getRoomRateAvailability&#x60; for the requested window. Pricing on Booking is per-room/per-rate-plan, so &#x60;room_id&#x60; and &#x60;room_level&#x60; flow through query params unchanged.  Mirrors the per-channel &#x60;/listings/{id}/pricing&#x60; shape used by Airbnb so SDK consumers can carry a Repull listing id across channels. &#x60;id&#x60; is a Repull listing id, never a Booking.com hotel id — the hotel-id surface is &#x60;/v1/channels/booking/availability&#x60;.  A listing can be published under several Booking.com properties. GET uses the oldest and reports the rest in &#x60;otherHotelIds&#x60;; PUT refuses with &#x60;409 ambiguous_booking_mapping&#x60; rather than push rates into a property it guessed at. &#x60;?hotel_id&#x3D;&#x60; names the property explicitly for either.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. Resolved to a Booking.com hotel id via the workspace mapping.
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date 
    # @option opts [Integer] :number_of_days Window length in days, 1 to 366. Booking.com answers at most 31 days per read: a longer window is read in consecutive 31-day Booking.com calls and merged into one answer. More than 366 returns &#x60;400 invalid_params&#x60;.
    # @option opts [String] :room_id 
    # @option opts [Boolean] :room_level Defaults to &#x60;true&#x60;: availability per room, which is how Booking.com keeps inventory. Send &#x60;false&#x60; for the per-rate read — its &#x60;roomsToSell&#x60; is often 0 for rooms that are on sale.
    # @option opts [String] :hotel_id Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in &#x60;otherHotelIds&#x60;), while a write is refused with &#x60;409 ambiguous_booking_mapping&#x60; rather than guess. &#x60;GET /v1/channels/booking/properties&#x60; lists the valid ids.
    # @return [Array<(BookingPricingResponse, Integer, Hash)>] BookingPricingResponse data, response status code and response headers
    def get_booking_listing_pricing_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_listing_pricing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.get_booking_listing_pricing"
      end
      if @api_client.config.client_side_validation && !opts[:'number_of_days'].nil? && opts[:'number_of_days'] > 366
        fail ArgumentError, 'invalid value for "opts[:"number_of_days"]" when calling BookingComApi.get_booking_listing_pricing, must be smaller than or equal to 366.'
      end

      if @api_client.config.client_side_validation && !opts[:'number_of_days'].nil? && opts[:'number_of_days'] < 1
        fail ArgumentError, 'invalid value for "opts[:"number_of_days"]" when calling BookingComApi.get_booking_listing_pricing, must be greater than or equal to 1.'
      end

      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/pricing'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'startDate'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'number_of_days'] = opts[:'number_of_days'] if !opts[:'number_of_days'].nil?
      query_params[:'room_id'] = opts[:'room_id'] if !opts[:'room_id'].nil?
      query_params[:'room_level'] = opts[:'room_level'] if !opts[:'room_level'].nil?
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'BookingPricingResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.get_booking_listing_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_listing_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Booking.com listing quality
    # The quality of the listing's Booking.com property in the shape Expedia's quality uses — `score` / `outOf` (Booking.com's page score, with the area average), `nextSteps` (the page-score steps not done yet, then Booking.com's opportunities in its priority order) and `subscores` (page score, quality rating, review score and work-friendly score as percentages) — plus Booking.com's full Property Scores and Opportunities answers. Read live, read-only.  When one of the two reads fails and the other answers, the answer is `200` with the failed part in `unavailable` and Booking.com's reason; when both fail it is the error (`403 insufficient_access` with Booking.com's reason, …) — never an empty answer.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [GetBookingListingQuality200Response]
    def get_booking_listing_quality(id, opts = {})
      data, _status_code, _headers = get_booking_listing_quality_with_http_info(id, opts)
      data
    end

    # Get Booking.com listing quality
    # The quality of the listing&#39;s Booking.com property in the shape Expedia&#39;s quality uses — &#x60;score&#x60; / &#x60;outOf&#x60; (Booking.com&#39;s page score, with the area average), &#x60;nextSteps&#x60; (the page-score steps not done yet, then Booking.com&#39;s opportunities in its priority order) and &#x60;subscores&#x60; (page score, quality rating, review score and work-friendly score as percentages) — plus Booking.com&#39;s full Property Scores and Opportunities answers. Read live, read-only.  When one of the two reads fails and the other answers, the answer is &#x60;200&#x60; with the failed part in &#x60;unavailable&#x60; and Booking.com&#39;s reason; when both fail it is the error (&#x60;403 insufficient_access&#x60; with Booking.com&#39;s reason, …) — never an empty answer.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(GetBookingListingQuality200Response, Integer, Hash)>] GetBookingListingQuality200Response data, response status code and response headers
    def get_booking_listing_quality_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_listing_quality ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.get_booking_listing_quality"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/quality'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetBookingListingQuality200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.get_booking_listing_quality",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_listing_quality\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get the Booking.com rooms
    # The bedrooms and living rooms, with their beds, of the Booking.com room (unit) this listing is mapped to, in Airbnb's room fields (`roomNumber`, `roomType`, `beds[{type, quantity}]`) with Booking.com's own names next to them. Read live from Booking.com's Rooms API.  Bathrooms, occupancy and the room's name are on `GET /v1/channels/booking/properties/{id}/rooms/{roomId}`; the size and floors on `GET …/details`. A listing mapped to the property as a whole (not to a room) answers `404`.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [GetBookingListingRooms200Response]
    def get_booking_listing_rooms(id, opts = {})
      data, _status_code, _headers = get_booking_listing_rooms_with_http_info(id, opts)
      data
    end

    # Get the Booking.com rooms
    # The bedrooms and living rooms, with their beds, of the Booking.com room (unit) this listing is mapped to, in Airbnb&#39;s room fields (&#x60;roomNumber&#x60;, &#x60;roomType&#x60;, &#x60;beds[{type, quantity}]&#x60;) with Booking.com&#39;s own names next to them. Read live from Booking.com&#39;s Rooms API.  Bathrooms, occupancy and the room&#39;s name are on &#x60;GET /v1/channels/booking/properties/{id}/rooms/{roomId}&#x60;; the size and floors on &#x60;GET …/details&#x60;. A listing mapped to the property as a whole (not to a room) answers &#x60;404&#x60;.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(GetBookingListingRooms200Response, Integer, Hash)>] GetBookingListingRooms200Response data, response status code and response headers
    def get_booking_listing_rooms_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_listing_rooms ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.get_booking_listing_rooms"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetBookingListingRooms200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.get_booking_listing_rooms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_listing_rooms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get Booking.com connection for a listing
    # Return the Booking.com connection record(s) for a Repull listing — the linked Booking hotel id, sync flags, markup, sync category, suspension state, and the Booking room the mapping runs through.  `id` is a **Repull listing id**, not a Booking.com hotel id, despite the `properties` segment. (The hotel-id surface is `/v1/channels/booking/availability`.) The mapping is read from wherever the Connect flow recorded it — `listings_booking_rooms` for anything mapped through `POST /v1/connect/booking/map-rooms`, which is essentially every live mapping. A listing on a room of a property connected through the Booking.com Extranet login is returned the same way, as `GET /v1/channels/booking/properties` lists it (each row's `id` is then the Extranet connection's id).  An ARRAY, because one listing can be published under several Booking.com properties at once; `mappedVia` says which record carries each mapping. A listing with no Booking.com mapping returns 404, and the message says which id space the path takes.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def get_booking_property(id, opts = {})
      get_booking_property_with_http_info(id, opts)
      nil
    end

    # Get Booking.com connection for a listing
    # Return the Booking.com connection record(s) for a Repull listing — the linked Booking hotel id, sync flags, markup, sync category, suspension state, and the Booking room the mapping runs through.  &#x60;id&#x60; is a **Repull listing id**, not a Booking.com hotel id, despite the &#x60;properties&#x60; segment. (The hotel-id surface is &#x60;/v1/channels/booking/availability&#x60;.) The mapping is read from wherever the Connect flow recorded it — &#x60;listings_booking_rooms&#x60; for anything mapped through &#x60;POST /v1/connect/booking/map-rooms&#x60;, which is essentially every live mapping. A listing on a room of a property connected through the Booking.com Extranet login is returned the same way, as &#x60;GET /v1/channels/booking/properties&#x60; lists it (each row&#39;s &#x60;id&#x60; is then the Extranet connection&#39;s id).  An ARRAY, because one listing can be published under several Booking.com properties at once; &#x60;mappedVia&#x60; says which record carries each mapping. A listing with no Booking.com mapping returns 404, and the message says which id space the path takes.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def get_booking_property_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_property ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.get_booking_property"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}'.sub('{id}', CGI.escape(id.to_s))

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
        :operation => :"BookingComApi.get_booking_property",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_property\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a Booking.com room's occupancy and bathrooms
    # The room's max guests, adults, children and infants and its bathrooms, read live from Booking.com.  `id` is a **Repull listing id**; `roomId` is the Booking.com `roomId` from `GET /v1/channels/booking/properties/{id}/rooms`.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param room_id [String] Booking.com room id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is on more than one property.
    # @return [BookingRoomSettingsResponse]
    def get_booking_room(id, room_id, opts = {})
      data, _status_code, _headers = get_booking_room_with_http_info(id, room_id, opts)
      data
    end

    # Get a Booking.com room&#39;s occupancy and bathrooms
    # The room&#39;s max guests, adults, children and infants and its bathrooms, read live from Booking.com.  &#x60;id&#x60; is a **Repull listing id**; &#x60;roomId&#x60; is the Booking.com &#x60;roomId&#x60; from &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60;.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param room_id [String] Booking.com room id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is on more than one property.
    # @return [Array<(BookingRoomSettingsResponse, Integer, Hash)>] BookingRoomSettingsResponse data, response status code and response headers
    def get_booking_room_with_http_info(id, room_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.get_booking_room ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.get_booking_room"
      end
      # verify the required parameter 'room_id' is set
      if @api_client.config.client_side_validation && room_id.nil?
        fail ArgumentError, "Missing the required parameter 'room_id' when calling BookingComApi.get_booking_room"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}/rooms/{roomId}'.sub('{id}', CGI.escape(id.to_s)).sub('{roomId}', CGI.escape(room_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'BookingRoomSettingsResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.get_booking_room",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#get_booking_room\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Booking.com conversations
    # **Official Booking.com connection only (raw Booking.com data).** This reads Booking.com's own messaging API, so it answers only for properties on the official Booking.com connection. To read guest messages from every channel and connection type, use `GET /v1/conversations` (`platform=booking` for Booking.com only) and `GET /v1/conversations/{id}/messages`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  List Booking.com guest conversations. Cursor-paginated. Use the messaging POST to send a reply.  Scoped to this workspace. With `property_id`, the property must be connected to this workspace — any other id returns `404 not_found`. Without it, only messages for this workspace's own Booking.com properties are returned.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param [Hash] opts the optional parameters
    # @return [Array<BookingConversation>]
    def list_booking_conversations(opts = {})
      data, _status_code, _headers = list_booking_conversations_with_http_info(opts)
      data
    end

    # List Booking.com conversations
    # **Official Booking.com connection only (raw Booking.com data).** This reads Booking.com&#39;s own messaging API, so it answers only for properties on the official Booking.com connection. To read guest messages from every channel and connection type, use &#x60;GET /v1/conversations&#x60; (&#x60;platform&#x3D;booking&#x60; for Booking.com only) and &#x60;GET /v1/conversations/{id}/messages&#x60;. For a property connected through the Booking.com Extranet login it answers &#x60;422 not_available_on_extranet&#x60; with the endpoint to use instead.  List Booking.com guest conversations. Cursor-paginated. Use the messaging POST to send a reply.  Scoped to this workspace. With &#x60;property_id&#x60;, the property must be connected to this workspace — any other id returns &#x60;404 not_found&#x60;. Without it, only messages for this workspace&#39;s own Booking.com properties are returned.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param [Hash] opts the optional parameters
    # @return [Array<(Array<BookingConversation>, Integer, Hash)>] Array<BookingConversation> data, response status code and response headers
    def list_booking_conversations_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.list_booking_conversations ...'
      end
      # resource path
      local_var_path = '/v1/channels/booking/messaging'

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
      return_type = opts[:debug_return_type] || 'Array<BookingConversation>'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.list_booking_conversations",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#list_booking_conversations\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List the Booking.com photos
    # The photos of the listing's Booking.com property, every page of Booking.com's list, each with its tags, whether it is the main photo (`cover`), its position (`rank`) and whether it is in this listing's room gallery. Also the property gallery (order, main photo, smart ordering), the room gallery and Booking.com's tag list. Read live from Booking.com's Photo API.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [ListBookingListingPhotos200Response]
    def list_booking_listing_photos(id, opts = {})
      data, _status_code, _headers = list_booking_listing_photos_with_http_info(id, opts)
      data
    end

    # List the Booking.com photos
    # The photos of the listing&#39;s Booking.com property, every page of Booking.com&#39;s list, each with its tags, whether it is the main photo (&#x60;cover&#x60;), its position (&#x60;rank&#x60;) and whether it is in this listing&#39;s room gallery. Also the property gallery (order, main photo, smart ordering), the room gallery and Booking.com&#39;s tag list. Read live from Booking.com&#39;s Photo API.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and &#x60;inRoomGallery&#x60; marks the ones in this listing&#39;s room gallery (Expedia&#39;s &#x60;onRoomType&#x60;). Photo ids are the &#x60;id&#x60;s of &#x60;GET …/photos&#x60;; a photo that is not on this listing&#39;s property is refused with &#x60;404&#x60; before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(ListBookingListingPhotos200Response, Integer, Hash)>] ListBookingListingPhotos200Response data, response status code and response headers
    def list_booking_listing_photos_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.list_booking_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.list_booking_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListBookingListingPhotos200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.list_booking_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#list_booking_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Booking.com properties
    # List every Booking.com property this workspace holds. Each property is returned ONCE, with the Repull listings mapped under it.  A Booking.com property is a building; its rooms are what guests book, and each room is mapped to one Repull listing — so one property routinely carries many listings. `listings[].roomBookingId` is the Booking.com room id an ARI write takes.  A property whose rooms are not mapped yet is still listed, with `mappingStatus: \"unmapped\"` and an empty `listings` array. That is a real mid-onboarding state, not an error: finish `POST /v1/connect/booking/map-rooms` and the listings appear. Such a property used to be dropped silently, which made a mapped-but-unreadable workspace indistinguishable from one with no Booking connection at all.  Inactive listings are left out of `listings` unless `?status=inactive|all` asks for them; they then appear with identity fields only (`listingId`, `name`, `city`, `status`, `inactiveReason`, room). `mappingStatus` counts every mapped listing, inactive ones included, so a property whose listings are all inactive is still `mapped`.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :status &#x60;active&#x60; (default) leaves inactive listings out. &#x60;inactive&#x60; returns only them and &#x60;all&#x60; returns both. An inactive listing comes back with identity fields only (ids, &#x60;name&#x60;, &#x60;city&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60;, its account), which is enough to show what can be activated. Every row carries &#x60;status&#x60;. (default to 'active')
    # @return [Array<BookingProperty>]
    def list_booking_properties(opts = {})
      data, _status_code, _headers = list_booking_properties_with_http_info(opts)
      data
    end

    # List Booking.com properties
    # List every Booking.com property this workspace holds. Each property is returned ONCE, with the Repull listings mapped under it.  A Booking.com property is a building; its rooms are what guests book, and each room is mapped to one Repull listing — so one property routinely carries many listings. &#x60;listings[].roomBookingId&#x60; is the Booking.com room id an ARI write takes.  A property whose rooms are not mapped yet is still listed, with &#x60;mappingStatus: \&quot;unmapped\&quot;&#x60; and an empty &#x60;listings&#x60; array. That is a real mid-onboarding state, not an error: finish &#x60;POST /v1/connect/booking/map-rooms&#x60; and the listings appear. Such a property used to be dropped silently, which made a mapped-but-unreadable workspace indistinguishable from one with no Booking connection at all.  Inactive listings are left out of &#x60;listings&#x60; unless &#x60;?status&#x3D;inactive|all&#x60; asks for them; they then appear with identity fields only (&#x60;listingId&#x60;, &#x60;name&#x60;, &#x60;city&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60;, room). &#x60;mappingStatus&#x60; counts every mapped listing, inactive ones included, so a property whose listings are all inactive is still &#x60;mapped&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :status &#x60;active&#x60; (default) leaves inactive listings out. &#x60;inactive&#x60; returns only them and &#x60;all&#x60; returns both. An inactive listing comes back with identity fields only (ids, &#x60;name&#x60;, &#x60;city&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60;, its account), which is enough to show what can be activated. Every row carries &#x60;status&#x60;. (default to 'active')
    # @return [Array<(Array<BookingProperty>, Integer, Hash)>] Array<BookingProperty> data, response status code and response headers
    def list_booking_properties_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.list_booking_properties ...'
      end
      allowable_values = ["active", "inactive", "all"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'Array<BookingProperty>'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.list_booking_properties",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#list_booking_properties\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Booking.com rooms + rate-plan ids for a listing
    # Return every Booking.com room and its rate plans for a listing, each with the `roomId` / `rateId` needed to assemble a restriction write via `PUT /v1/channels/booking/availability`.  `id` is a **Repull listing id**, not a Booking.com hotel id, despite the `properties` segment — resolved to the Booking `hotel_id` through the workspace mapping, read from wherever the Connect flow recorded it (`listings_booking_rooms` for anything mapped through `POST /v1/connect/booking/map-rooms`). A listing with no active Booking.com mapping returns 404, and the message says which id space the path takes. When the listing is published under several properties the oldest is used, the rest come back in `otherHotelIds`, and `?hotel_id=` names a different one. Sourced from Booking's B.XML roomrates feed, which returns rooms and rate plans together (the rooms-unit feed alone omits rate-plan ids). This is the API-key surface for the room/rate ids that were previously only reachable inside the hosted Connect room-mapping flow.  `source` says where the answer came from. `booking` means it was read live just now. If Booking.com returns nothing usable for the property, the rooms and rate plans recorded at the last import are served instead, `source` is `mirror`, and `mirrorReason` names what went wrong live — the ids are Booking.com's own and can be written against, but they can be stale, and `maxPersons`, `policy`, `policyId`, `policyCode`, `pricingType` and `isChildRate` come back `null` because only the live feed states them. `rooms` is empty only when Booking.com and the last import both have nothing; a read that failed is an error, never an empty list.  Each rate plan's `policy` is named from Booking.com's cancellation code with the same names `GET /v1/listings/{id}/rate-plans` uses (`flexible`, `non_refundable`, …; `policyCode` is the code itself), never from Booking.com's own label for the policy, which does not follow the policy.  Each rate plan carries `maxPersons` — the party size that rate plan prices, which is the `occupancy` a rate amount must be written at. Each room carries `maxAdults`, Booking.com's capacity for the room, which is what a rate write falls back to when the rate plan states no `maxPersons`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. Resolved to a Booking.com hotel id via the workspace mapping.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in &#x60;otherHotelIds&#x60;), while a write is refused with &#x60;409 ambiguous_booking_mapping&#x60; rather than guess. &#x60;GET /v1/channels/booking/properties&#x60; lists the valid ids.
    # @return [BookingRoomsRatesResponse]
    def list_booking_property_rooms(id, opts = {})
      data, _status_code, _headers = list_booking_property_rooms_with_http_info(id, opts)
      data
    end

    # List Booking.com rooms + rate-plan ids for a listing
    # Return every Booking.com room and its rate plans for a listing, each with the &#x60;roomId&#x60; / &#x60;rateId&#x60; needed to assemble a restriction write via &#x60;PUT /v1/channels/booking/availability&#x60;.  &#x60;id&#x60; is a **Repull listing id**, not a Booking.com hotel id, despite the &#x60;properties&#x60; segment — resolved to the Booking &#x60;hotel_id&#x60; through the workspace mapping, read from wherever the Connect flow recorded it (&#x60;listings_booking_rooms&#x60; for anything mapped through &#x60;POST /v1/connect/booking/map-rooms&#x60;). A listing with no active Booking.com mapping returns 404, and the message says which id space the path takes. When the listing is published under several properties the oldest is used, the rest come back in &#x60;otherHotelIds&#x60;, and &#x60;?hotel_id&#x3D;&#x60; names a different one. Sourced from Booking&#39;s B.XML roomrates feed, which returns rooms and rate plans together (the rooms-unit feed alone omits rate-plan ids). This is the API-key surface for the room/rate ids that were previously only reachable inside the hosted Connect room-mapping flow.  &#x60;source&#x60; says where the answer came from. &#x60;booking&#x60; means it was read live just now. If Booking.com returns nothing usable for the property, the rooms and rate plans recorded at the last import are served instead, &#x60;source&#x60; is &#x60;mirror&#x60;, and &#x60;mirrorReason&#x60; names what went wrong live — the ids are Booking.com&#39;s own and can be written against, but they can be stale, and &#x60;maxPersons&#x60;, &#x60;policy&#x60;, &#x60;policyId&#x60;, &#x60;policyCode&#x60;, &#x60;pricingType&#x60; and &#x60;isChildRate&#x60; come back &#x60;null&#x60; because only the live feed states them. &#x60;rooms&#x60; is empty only when Booking.com and the last import both have nothing; a read that failed is an error, never an empty list.  Each rate plan&#39;s &#x60;policy&#x60; is named from Booking.com&#39;s cancellation code with the same names &#x60;GET /v1/listings/{id}/rate-plans&#x60; uses (&#x60;flexible&#x60;, &#x60;non_refundable&#x60;, …; &#x60;policyCode&#x60; is the code itself), never from Booking.com&#39;s own label for the policy, which does not follow the policy.  Each rate plan carries &#x60;maxPersons&#x60; — the party size that rate plan prices, which is the &#x60;occupancy&#x60; a rate amount must be written at. Each room carries &#x60;maxAdults&#x60;, Booking.com&#39;s capacity for the room, which is what a rate write falls back to when the rate plan states no &#x60;maxPersons&#x60;.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. Resolved to a Booking.com hotel id via the workspace mapping.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in &#x60;otherHotelIds&#x60;), while a write is refused with &#x60;409 ambiguous_booking_mapping&#x60; rather than guess. &#x60;GET /v1/channels/booking/properties&#x60; lists the valid ids.
    # @return [Array<(BookingRoomsRatesResponse, Integer, Hash)>] BookingRoomsRatesResponse data, response status code and response headers
    def list_booking_property_rooms_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.list_booking_property_rooms ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.list_booking_property_rooms"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'BookingRoomsRatesResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.list_booking_property_rooms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#list_booking_property_rooms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Booking.com reservations
    # Pull reservations from Booking.com. `type=new` (default) returns un-acknowledged bookings; `type=modified` returns changed bookings. Pass both `reservation_id` and `hotel_id` to fetch a single reservation's full details. Acknowledge processed reservations with the POST so Booking stops re-serving them in the `new` queue.  Scoped to this workspace. `hotel_id` (or its alias `property_id`) must be a property connected to this workspace; any other id returns `404 not_found`, the same as an id that does not exist. Without a hotel, `new`/`modified` cover every Booking.com property this workspace holds (and return `404 not_found` if it holds none). A `reservation_id` that belongs to another workspace returns `404 not_found`.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Which set to pull. &#x60;details&#x60; requires &#x60;reservation_id&#x60; + &#x60;hotel_id&#x60;. (default to 'new')
    # @option opts [String] :hotel_id Booking.com hotel id — filters &#x60;new&#x60;/&#x60;modified&#x60;, and is required with &#x60;reservation_id&#x60; for details.
    # @option opts [String] :reservation_id Booking.com reservation id — with &#x60;hotel_id&#x60;, returns that reservation&#39;s details.
    # @return [ListBookingReservations200Response]
    def list_booking_reservations(opts = {})
      data, _status_code, _headers = list_booking_reservations_with_http_info(opts)
      data
    end

    # List Booking.com reservations
    # Pull reservations from Booking.com. &#x60;type&#x3D;new&#x60; (default) returns un-acknowledged bookings; &#x60;type&#x3D;modified&#x60; returns changed bookings. Pass both &#x60;reservation_id&#x60; and &#x60;hotel_id&#x60; to fetch a single reservation&#39;s full details. Acknowledge processed reservations with the POST so Booking stops re-serving them in the &#x60;new&#x60; queue.  Scoped to this workspace. &#x60;hotel_id&#x60; (or its alias &#x60;property_id&#x60;) must be a property connected to this workspace; any other id returns &#x60;404 not_found&#x60;, the same as an id that does not exist. Without a hotel, &#x60;new&#x60;/&#x60;modified&#x60; cover every Booking.com property this workspace holds (and return &#x60;404 not_found&#x60; if it holds none). A &#x60;reservation_id&#x60; that belongs to another workspace returns &#x60;404 not_found&#x60;.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Which set to pull. &#x60;details&#x60; requires &#x60;reservation_id&#x60; + &#x60;hotel_id&#x60;. (default to 'new')
    # @option opts [String] :hotel_id Booking.com hotel id — filters &#x60;new&#x60;/&#x60;modified&#x60;, and is required with &#x60;reservation_id&#x60; for details.
    # @option opts [String] :reservation_id Booking.com reservation id — with &#x60;hotel_id&#x60;, returns that reservation&#39;s details.
    # @return [Array<(ListBookingReservations200Response, Integer, Hash)>] ListBookingReservations200Response data, response status code and response headers
    def list_booking_reservations_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.list_booking_reservations ...'
      end
      allowable_values = ["new", "modified", "details"]
      if @api_client.config.client_side_validation && opts[:'type'] && !allowable_values.include?(opts[:'type'])
        fail ArgumentError, "invalid value for \"type\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/channels/booking/reservations'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?
      query_params[:'reservation_id'] = opts[:'reservation_id'] if !opts[:'reservation_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListBookingReservations200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.list_booking_reservations",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#list_booking_reservations\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Booking.com reviews
    # **Official Booking.com connection only (raw Booking.com data).** This reads Booking.com's own reviews API, so it answers only for properties on the official Booking.com connection. To read reviews from every channel and connection type, use `GET /v1/reviews` (`platform=booking` for Booking.com only). For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  List guest reviews for a Booking.com property. Pass `property_id` (the Booking.com hotel id) as a query param — required.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [String] Booking.com hotel/property id.
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def list_booking_reviews(property_id, opts = {})
      list_booking_reviews_with_http_info(property_id, opts)
      nil
    end

    # List Booking.com reviews
    # **Official Booking.com connection only (raw Booking.com data).** This reads Booking.com&#39;s own reviews API, so it answers only for properties on the official Booking.com connection. To read reviews from every channel and connection type, use &#x60;GET /v1/reviews&#x60; (&#x60;platform&#x3D;booking&#x60; for Booking.com only). For a property connected through the Booking.com Extranet login it answers &#x60;422 not_available_on_extranet&#x60; with the endpoint to use instead.  List guest reviews for a Booking.com property. Pass &#x60;property_id&#x60; (the Booking.com hotel id) as a query param — required.  &#x60;property_id&#x60; must be a Booking.com property connected to this workspace (&#x60;GET /v1/channels/booking/properties&#x60; lists them). Any other id — including one connected to a different workspace — returns &#x60;404 not_found&#x60;, the same answer as an id that does not exist.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [String] Booking.com hotel/property id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def list_booking_reviews_with_http_info(property_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.list_booking_reviews ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling BookingComApi.list_booking_reviews"
      end
      # resource path
      local_var_path = '/v1/channels/booking/reviews'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'property_id'] = property_id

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
        :operation => :"BookingComApi.list_booking_reviews",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#list_booking_reviews\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List the names a Booking.com room can take
    # The names a Booking.com room can be given with `PATCH /v1/channels/booking/properties/{id}/rooms/{roomId}`. Booking.com names rooms from a fixed list per unit type; this returns the names of the room's unit type that fit its bedroom count (a name with no bedroom count fits any room). `current` marks the room's own name; `inUse` marks names another room of the property already has, which Booking.com would refuse.  `unitTypes` lists the unit types a room can be given. Pass `?unitTypeId=` to list the names of another type, for a type change.  Refusals: `422 not_available_on_extranet` (property connected through the Extranet login), `422 invalid_unit_type`, `403 insufficient_access`, `403 listing_inactive`, `404 not_found` (no such room on the property).
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param room_id [String] Booking.com room id (&#x60;roomId&#x60; from &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60;).
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :unit_type_id List the names of this unit type instead of the room&#39;s own (one of &#x60;unitTypes[].unitTypeId&#x60;).
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Omit it and the oldest mapping is used.
    # @return [BookingRoomNamesResponse]
    def list_booking_room_names(id, room_id, opts = {})
      data, _status_code, _headers = list_booking_room_names_with_http_info(id, room_id, opts)
      data
    end

    # List the names a Booking.com room can take
    # The names a Booking.com room can be given with &#x60;PATCH /v1/channels/booking/properties/{id}/rooms/{roomId}&#x60;. Booking.com names rooms from a fixed list per unit type; this returns the names of the room&#39;s unit type that fit its bedroom count (a name with no bedroom count fits any room). &#x60;current&#x60; marks the room&#39;s own name; &#x60;inUse&#x60; marks names another room of the property already has, which Booking.com would refuse.  &#x60;unitTypes&#x60; lists the unit types a room can be given. Pass &#x60;?unitTypeId&#x3D;&#x60; to list the names of another type, for a type change.  Refusals: &#x60;422 not_available_on_extranet&#x60; (property connected through the Extranet login), &#x60;422 invalid_unit_type&#x60;, &#x60;403 insufficient_access&#x60;, &#x60;403 listing_inactive&#x60;, &#x60;404 not_found&#x60; (no such room on the property).
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param room_id [String] Booking.com room id (&#x60;roomId&#x60; from &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60;).
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :unit_type_id List the names of this unit type instead of the room&#39;s own (one of &#x60;unitTypes[].unitTypeId&#x60;).
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Omit it and the oldest mapping is used.
    # @return [Array<(BookingRoomNamesResponse, Integer, Hash)>] BookingRoomNamesResponse data, response status code and response headers
    def list_booking_room_names_with_http_info(id, room_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.list_booking_room_names ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.list_booking_room_names"
      end
      # verify the required parameter 'room_id' is set
      if @api_client.config.client_side_validation && room_id.nil?
        fail ArgumentError, "Missing the required parameter 'room_id' when calling BookingComApi.list_booking_room_names"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}/rooms/{roomId}/names'.sub('{id}', CGI.escape(id.to_s)).sub('{roomId}', CGI.escape(room_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'unitTypeId'] = opts[:'unit_type_id'] if !opts[:'unit_type_id'].nil?
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'BookingRoomNamesResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.list_booking_room_names",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#list_booking_room_names\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Booking.com transactions (settlement ledger)
    # **Deprecated** — use `GET /v1/transactions?platform=booking`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#booking-transactions). It is removed only once no one calls it.  The Booking.com settlement ledger for this workspace: every payout (Payments by Booking.com → bank transfer) and reservation charge, with the gross the guest paid, Booking's commission and payments service fee, and the net paid out, each tied to its reservation. Official Connectivity-API and extranet-connected accounts are returned together as one Booking.com — there is no `booking_extranet` distinction and nothing extra to request. Cursor-paginated, newest first. (For all channels at once, use `/v1/transactions`.) Nothing about a listing that is inactive in Repull (not billed) is served — no rows, no counts, no totals: rows on inactive listings are left out; an Airbnb payout whose lines are all on inactive listings is left out; a payout that also paid active listings shows only those lines, and its `amount` / `payout.paidOutAmount` are their sum, not the bank transfer. A row tied to no listing (an account-level adjustment) is served only when its account has an active listing. A payout statement that lists a booking not served is not linked (`payout.statementUnavailableReason: \"covers_inactive_listings\"`). Activate the listings to see their rows.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Filter by transaction type, e.g. &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Refund&#x60;.
    # @option opts [String] :status Filter by raw status.
    # @option opts [Boolean] :is_payout When &#x60;true&#x60;, only payout rows (money that reached the host).
    # @option opts [Integer] :limit Page size (default 100, max 500).
    # @option opts [String] :cursor Opaque pagination cursor from a previous &#x60;pagination.nextCursor&#x60;.
    # @return [ListBookingTransactions200Response]
    def list_booking_transactions(opts = {})
      data, _status_code, _headers = list_booking_transactions_with_http_info(opts)
      data
    end

    # List Booking.com transactions (settlement ledger)
    # **Deprecated** — use &#x60;GET /v1/transactions?platform&#x3D;booking&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#booking-transactions). It is removed only once no one calls it.  The Booking.com settlement ledger for this workspace: every payout (Payments by Booking.com → bank transfer) and reservation charge, with the gross the guest paid, Booking&#39;s commission and payments service fee, and the net paid out, each tied to its reservation. Official Connectivity-API and extranet-connected accounts are returned together as one Booking.com — there is no &#x60;booking_extranet&#x60; distinction and nothing extra to request. Cursor-paginated, newest first. (For all channels at once, use &#x60;/v1/transactions&#x60;.) Nothing about a listing that is inactive in Repull (not billed) is served — no rows, no counts, no totals: rows on inactive listings are left out; an Airbnb payout whose lines are all on inactive listings is left out; a payout that also paid active listings shows only those lines, and its &#x60;amount&#x60; / &#x60;payout.paidOutAmount&#x60; are their sum, not the bank transfer. A row tied to no listing (an account-level adjustment) is served only when its account has an active listing. A payout statement that lists a booking not served is not linked (&#x60;payout.statementUnavailableReason: \&quot;covers_inactive_listings\&quot;&#x60;). Activate the listings to see their rows.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :type Filter by transaction type, e.g. &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Refund&#x60;.
    # @option opts [String] :status Filter by raw status.
    # @option opts [Boolean] :is_payout When &#x60;true&#x60;, only payout rows (money that reached the host).
    # @option opts [Integer] :limit Page size (default 100, max 500).
    # @option opts [String] :cursor Opaque pagination cursor from a previous &#x60;pagination.nextCursor&#x60;.
    # @return [Array<(ListBookingTransactions200Response, Integer, Hash)>] ListBookingTransactions200Response data, response status code and response headers
    def list_booking_transactions_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.list_booking_transactions ...'
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 500
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling BookingComApi.list_booking_transactions, must be smaller than or equal to 500.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling BookingComApi.list_booking_transactions, must be greater than or equal to 1.'
      end

      # resource path
      local_var_path = '/v1/channels/booking/transactions'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'is_payout'] = opts[:'is_payout'] if !opts[:'is_payout'].nil?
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
      return_type = opts[:debug_return_type] || 'ListBookingTransactions200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.list_booking_transactions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#list_booking_transactions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Booking.com webhook subscriptions
    # **Not available through the API — always returns `403 forbidden`.** Booking.com notification subscriptions belong to the Repull platform account that every workspace shares: they are per notification type, not per property, so reading or changing them would affect every workspace. Booking.com events for your own properties are delivered through Repull webhooks — subscribe with `POST /v1/webhooks`.
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def list_booking_webhooks(opts = {})
      list_booking_webhooks_with_http_info(opts)
      nil
    end

    # List Booking.com webhook subscriptions
    # **Not available through the API — always returns &#x60;403 forbidden&#x60;.** Booking.com notification subscriptions belong to the Repull platform account that every workspace shares: they are per notification type, not per property, so reading or changing them would affect every workspace. Booking.com events for your own properties are delivered through Repull webhooks — subscribe with &#x60;POST /v1/webhooks&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def list_booking_webhooks_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.list_booking_webhooks ...'
      end
      # resource path
      local_var_path = '/v1/channels/booking/webhooks'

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
        :operation => :"BookingComApi.list_booking_webhooks",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#list_booking_webhooks\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Map a Booking.com room to a Repull listing
    # Link a Booking.com room to a canonical Repull listing — the API-key equivalent of the room mapping the hosted Connect flow performs, and the counterpart of `POST /v1/channels/airbnb/listings/map`.  Discover `roomBookingId` with `GET /v1/channels/booking/properties/{id}/rooms`, which returns every room of a property with the `roomId` this route takes.  Booking.com attaches at the ROOM level: a property is a building and its rooms are what a guest books, so each room maps to one listing. Pass `listingId: null` to unmap a room and remove its channel link.  The room mapping and its channel link are repointed together in one transaction, so a link can never outlive the mapping it describes — a stale link keeps routing that room's reservations to the previous listing. Re-sending a mapping that is already in place writes nothing (`alreadyMapped: true`).  **The property's reservations are pulled as part of the call.** Once the room is mapped, every active reservation Booking.com holds for the property is imported and attached to its listing — `reservationsImported` says how many were processed. One already present is left as it is, so re-sending never duplicates. You do not need a follow-up call: reservations that arrived before the room was mapped are never picked up by the regular sync, so this is the moment they are brought in. It runs on every successful map, including a re-send, so re-sending retries an import that did not run. If the import cannot run, the mapping still stands and `reservationsImported` is `null`. A property with a long booking history can take tens of seconds. Unmapping pulls nothing.  Unlike the Airbnb route, there is no conflict when the target listing already carries another Booking.com room: one listing served by several rooms is a normal arrangement and is not refused.  Scope is enforced on both sides against your workspace — the room's property and the target listing. A room or listing belonging to another workspace returns the same 404 as one that does not exist.  Returns `403 listing_inactive` when the target listing, or the listing the room is mapped to now, is inactive; nothing is changed.
    # @param map_booking_room_request [MapBookingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @return [MapBookingRoomResponse]
    def map_booking_room(map_booking_room_request, opts = {})
      data, _status_code, _headers = map_booking_room_with_http_info(map_booking_room_request, opts)
      data
    end

    # Map a Booking.com room to a Repull listing
    # Link a Booking.com room to a canonical Repull listing — the API-key equivalent of the room mapping the hosted Connect flow performs, and the counterpart of &#x60;POST /v1/channels/airbnb/listings/map&#x60;.  Discover &#x60;roomBookingId&#x60; with &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60;, which returns every room of a property with the &#x60;roomId&#x60; this route takes.  Booking.com attaches at the ROOM level: a property is a building and its rooms are what a guest books, so each room maps to one listing. Pass &#x60;listingId: null&#x60; to unmap a room and remove its channel link.  The room mapping and its channel link are repointed together in one transaction, so a link can never outlive the mapping it describes — a stale link keeps routing that room&#39;s reservations to the previous listing. Re-sending a mapping that is already in place writes nothing (&#x60;alreadyMapped: true&#x60;).  **The property&#39;s reservations are pulled as part of the call.** Once the room is mapped, every active reservation Booking.com holds for the property is imported and attached to its listing — &#x60;reservationsImported&#x60; says how many were processed. One already present is left as it is, so re-sending never duplicates. You do not need a follow-up call: reservations that arrived before the room was mapped are never picked up by the regular sync, so this is the moment they are brought in. It runs on every successful map, including a re-send, so re-sending retries an import that did not run. If the import cannot run, the mapping still stands and &#x60;reservationsImported&#x60; is &#x60;null&#x60;. A property with a long booking history can take tens of seconds. Unmapping pulls nothing.  Unlike the Airbnb route, there is no conflict when the target listing already carries another Booking.com room: one listing served by several rooms is a normal arrangement and is not refused.  Scope is enforced on both sides against your workspace — the room&#39;s property and the target listing. A room or listing belonging to another workspace returns the same 404 as one that does not exist.  Returns &#x60;403 listing_inactive&#x60; when the target listing, or the listing the room is mapped to now, is inactive; nothing is changed.
    # @param map_booking_room_request [MapBookingRoomRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(MapBookingRoomResponse, Integer, Hash)>] MapBookingRoomResponse data, response status code and response headers
    def map_booking_room_with_http_info(map_booking_room_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.map_booking_room ...'
      end
      # verify the required parameter 'map_booking_room_request' is set
      if @api_client.config.client_side_validation && map_booking_room_request.nil?
        fail ArgumentError, "Missing the required parameter 'map_booking_room_request' when calling BookingComApi.map_booking_room"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/map'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(map_booking_room_request)

      # return_type
      return_type = opts[:debug_return_type] || 'MapBookingRoomResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.map_booking_room",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#map_booking_room\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Rename a Booking.com property
    # Change the property name guests see on Booking.com. Only the name is sent (Booking.com's Property API) — never rooms, prices or availability.  `id` is a **Repull listing id**: the property is the one this listing is on (send `?hotel_id=` when it is on several; without it such a listing is refused with `409 ambiguous_booking_mapping`).  The name is checked against Booking.com's rules before anything is sent: 3–255 characters, no emoji, none of `| < >`, and not all capitals (`422 invalid_params` naming `name`). Booking.com's own refusal comes back as `422 booking_rejected` with its reason. The property is read back and the name it now holds is returned; Repull's stored copy is updated. Sending the name it already has changes nothing (`changed: false`).  To name a property when you create it, send `name` to `POST /v1/channels/booking/setup` `create-property`.  Refusals: `422 invalid_params`, `422 booking_rejected`, `422 not_available_on_extranet` (property connected through the Extranet login), `409 ambiguous_booking_mapping`, `403 listing_inactive`, `404 not_found`.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param booking_property_rename_request [BookingPropertyRenameRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is on more than one property.
    # @return [BookingPropertyRenameResponse]
    def rename_booking_property(id, booking_property_rename_request, opts = {})
      data, _status_code, _headers = rename_booking_property_with_http_info(id, booking_property_rename_request, opts)
      data
    end

    # Rename a Booking.com property
    # Change the property name guests see on Booking.com. Only the name is sent (Booking.com&#39;s Property API) — never rooms, prices or availability.  &#x60;id&#x60; is a **Repull listing id**: the property is the one this listing is on (send &#x60;?hotel_id&#x3D;&#x60; when it is on several; without it such a listing is refused with &#x60;409 ambiguous_booking_mapping&#x60;).  The name is checked against Booking.com&#39;s rules before anything is sent: 3–255 characters, no emoji, none of &#x60;| &lt; &gt;&#x60;, and not all capitals (&#x60;422 invalid_params&#x60; naming &#x60;name&#x60;). Booking.com&#39;s own refusal comes back as &#x60;422 booking_rejected&#x60; with its reason. The property is read back and the name it now holds is returned; Repull&#39;s stored copy is updated. Sending the name it already has changes nothing (&#x60;changed: false&#x60;).  To name a property when you create it, send &#x60;name&#x60; to &#x60;POST /v1/channels/booking/setup&#x60; &#x60;create-property&#x60;.  Refusals: &#x60;422 invalid_params&#x60;, &#x60;422 booking_rejected&#x60;, &#x60;422 not_available_on_extranet&#x60; (property connected through the Extranet login), &#x60;409 ambiguous_booking_mapping&#x60;, &#x60;403 listing_inactive&#x60;, &#x60;404 not_found&#x60;.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param booking_property_rename_request [BookingPropertyRenameRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is on more than one property.
    # @return [Array<(BookingPropertyRenameResponse, Integer, Hash)>] BookingPropertyRenameResponse data, response status code and response headers
    def rename_booking_property_with_http_info(id, booking_property_rename_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.rename_booking_property ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.rename_booking_property"
      end
      # verify the required parameter 'booking_property_rename_request' is set
      if @api_client.config.client_side_validation && booking_property_rename_request.nil?
        fail ArgumentError, "Missing the required parameter 'booking_property_rename_request' when calling BookingComApi.rename_booking_property"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(booking_property_rename_request)

      # return_type
      return_type = opts[:debug_return_type] || 'BookingPropertyRenameResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.rename_booking_property",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#rename_booking_property\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Change a Booking.com room: name, occupancy, bathrooms
    # Change a Booking.com room's name (and unit type), its occupancy (max guests, adults, children) and its bathrooms, without touching anything else. Send any combination.  ## Occupancy and bathrooms  `maxGuests`, `maxAdults` and `maxChildren` go to the room's occupancy on Booking.com; adults and children can't be more than guests, and infants stay as they are. `bathrooms` sets how many bathrooms the room has, keeping the ones Booking.com already has and where they are; `bathroomDetails` sets the exact list (`[{\"type\": \"private\", \"location\": \"ensuite\"}]`, `[]` for none). The room is read back and the answer is what Booking.com holds (`BookingRoomSettingsResponse`). The same values are stored on the listing that owns the room (`storedOnListingId`), so a later `POST /v1/listings/{id}/publish/booking` sends them again instead of reverting them. To set them on the listing first and publish later, use `PUT /v1/listings/{id}/content` with `occupancy.maxAdults`, `occupancy.maxChildren`, `occupancy.bathroomDetails`.  When one part lands and Booking.com refuses another, the answer is 200 with `errors` naming the refused part and Booking.com's reason; when nothing lands it is `422 booking_rejected`.  ## Name  Give a Booking.com room a new name, and optionally a new unit type, without touching anything else. Only the name (and, for a type change, the type) is sent to Booking.com: never prices, availability or restrictions.  `id` is a **Repull listing id** (as on `GET /v1/channels/booking/properties/{id}/rooms`); `roomId` is the Booking.com `roomId` from that endpoint. Any room of the listing's property can be renamed.  Booking.com names rooms from a fixed list per unit type, not free text. Send `unitNameId`, or `name` with the exact text of a name. `GET /v1/channels/booking/properties/{id}/rooms/{roomId}/names` lists the names the room can take. A name that states a bedroom count (\"Two-Bedroom Apartment\", \"Studio Apartment\" = none) must match the room's bedrooms on Booking.com.  To change the unit type too, send `unitTypeId` with a name of that type. Booking.com changes the type on the same room; the room's beds and sub-rooms stay as they are.  After the change the room is read back from Booking.com and the name it now holds is returned. Repull's stored copy of the room is updated, so `GET …/rooms` shows the new name. Sending the name the room already has changes nothing (`changed: false`).  Refusals: `409 room_name_taken` (another room of the property has this name), `422 invalid_unit_name` (not a name for this unit type or bedroom count; `valid_values` lists the right ones), `422 invalid_unit_type`, `422 not_available_on_extranet` (property connected through the Extranet login), `403 insufficient_access` (Booking.com refused Repull access to the property's rooms), `403 listing_inactive`, `409 ambiguous_booking_mapping` (listing on several properties: pass `?hotel_id=`), `422 booking_rejected`.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param room_id [String] Booking.com room id (&#x60;roomId&#x60; from &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60;).
    # @param booking_room_rename_request [BookingRoomRenameRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Without it such a listing is refused with &#x60;409 ambiguous_booking_mapping&#x60;.
    # @return [RenameBookingRoom200Response]
    def rename_booking_room(id, room_id, booking_room_rename_request, opts = {})
      data, _status_code, _headers = rename_booking_room_with_http_info(id, room_id, booking_room_rename_request, opts)
      data
    end

    # Change a Booking.com room: name, occupancy, bathrooms
    # Change a Booking.com room&#39;s name (and unit type), its occupancy (max guests, adults, children) and its bathrooms, without touching anything else. Send any combination.  ## Occupancy and bathrooms  &#x60;maxGuests&#x60;, &#x60;maxAdults&#x60; and &#x60;maxChildren&#x60; go to the room&#39;s occupancy on Booking.com; adults and children can&#39;t be more than guests, and infants stay as they are. &#x60;bathrooms&#x60; sets how many bathrooms the room has, keeping the ones Booking.com already has and where they are; &#x60;bathroomDetails&#x60; sets the exact list (&#x60;[{\&quot;type\&quot;: \&quot;private\&quot;, \&quot;location\&quot;: \&quot;ensuite\&quot;}]&#x60;, &#x60;[]&#x60; for none). The room is read back and the answer is what Booking.com holds (&#x60;BookingRoomSettingsResponse&#x60;). The same values are stored on the listing that owns the room (&#x60;storedOnListingId&#x60;), so a later &#x60;POST /v1/listings/{id}/publish/booking&#x60; sends them again instead of reverting them. To set them on the listing first and publish later, use &#x60;PUT /v1/listings/{id}/content&#x60; with &#x60;occupancy.maxAdults&#x60;, &#x60;occupancy.maxChildren&#x60;, &#x60;occupancy.bathroomDetails&#x60;.  When one part lands and Booking.com refuses another, the answer is 200 with &#x60;errors&#x60; naming the refused part and Booking.com&#39;s reason; when nothing lands it is &#x60;422 booking_rejected&#x60;.  ## Name  Give a Booking.com room a new name, and optionally a new unit type, without touching anything else. Only the name (and, for a type change, the type) is sent to Booking.com: never prices, availability or restrictions.  &#x60;id&#x60; is a **Repull listing id** (as on &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60;); &#x60;roomId&#x60; is the Booking.com &#x60;roomId&#x60; from that endpoint. Any room of the listing&#39;s property can be renamed.  Booking.com names rooms from a fixed list per unit type, not free text. Send &#x60;unitNameId&#x60;, or &#x60;name&#x60; with the exact text of a name. &#x60;GET /v1/channels/booking/properties/{id}/rooms/{roomId}/names&#x60; lists the names the room can take. A name that states a bedroom count (\&quot;Two-Bedroom Apartment\&quot;, \&quot;Studio Apartment\&quot; &#x3D; none) must match the room&#39;s bedrooms on Booking.com.  To change the unit type too, send &#x60;unitTypeId&#x60; with a name of that type. Booking.com changes the type on the same room; the room&#39;s beds and sub-rooms stay as they are.  After the change the room is read back from Booking.com and the name it now holds is returned. Repull&#39;s stored copy of the room is updated, so &#x60;GET …/rooms&#x60; shows the new name. Sending the name the room already has changes nothing (&#x60;changed: false&#x60;).  Refusals: &#x60;409 room_name_taken&#x60; (another room of the property has this name), &#x60;422 invalid_unit_name&#x60; (not a name for this unit type or bedroom count; &#x60;valid_values&#x60; lists the right ones), &#x60;422 invalid_unit_type&#x60;, &#x60;422 not_available_on_extranet&#x60; (property connected through the Extranet login), &#x60;403 insufficient_access&#x60; (Booking.com refused Repull access to the property&#39;s rooms), &#x60;403 listing_inactive&#x60;, &#x60;409 ambiguous_booking_mapping&#x60; (listing on several properties: pass &#x60;?hotel_id&#x3D;&#x60;), &#x60;422 booking_rejected&#x60;.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param room_id [String] Booking.com room id (&#x60;roomId&#x60; from &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60;).
    # @param booking_room_rename_request [BookingRoomRenameRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Without it such a listing is refused with &#x60;409 ambiguous_booking_mapping&#x60;.
    # @return [Array<(RenameBookingRoom200Response, Integer, Hash)>] RenameBookingRoom200Response data, response status code and response headers
    def rename_booking_room_with_http_info(id, room_id, booking_room_rename_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.rename_booking_room ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.rename_booking_room"
      end
      # verify the required parameter 'room_id' is set
      if @api_client.config.client_side_validation && room_id.nil?
        fail ArgumentError, "Missing the required parameter 'room_id' when calling BookingComApi.rename_booking_room"
      end
      # verify the required parameter 'booking_room_rename_request' is set
      if @api_client.config.client_side_validation && booking_room_rename_request.nil?
        fail ArgumentError, "Missing the required parameter 'booking_room_rename_request' when calling BookingComApi.rename_booking_room"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}/rooms/{roomId}'.sub('{id}', CGI.escape(id.to_s)).sub('{roomId}', CGI.escape(room_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(booking_room_rename_request)

      # return_type
      return_type = opts[:debug_return_type] || 'RenameBookingRoom200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.rename_booking_room",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#rename_booking_room\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Reorder the Booking.com photos
    # Put the photos in this order, first photo first. Photos left out keep their order after the ones sent (as on Airbnb and Vrbo), so moving one photo to the front is `{\"photo_ids\": [\"<id>\"]}`. Booking.com ignores a manual order while its smart ordering is on, so Repull turns smart ordering off first and says so in `note`. `room_gallery: true` orders this listing's room gallery instead (rooms have no smart ordering). Duplicates, and ids not in that gallery, are refused before anything is sent. Re-sending the order already in place sends nothing.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param reorder_booking_listing_photos_request [ReorderBookingListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [ReorderBookingListingPhotos200Response]
    def reorder_booking_listing_photos(id, reorder_booking_listing_photos_request, opts = {})
      data, _status_code, _headers = reorder_booking_listing_photos_with_http_info(id, reorder_booking_listing_photos_request, opts)
      data
    end

    # Reorder the Booking.com photos
    # Put the photos in this order, first photo first. Photos left out keep their order after the ones sent (as on Airbnb and Vrbo), so moving one photo to the front is &#x60;{\&quot;photo_ids\&quot;: [\&quot;&lt;id&gt;\&quot;]}&#x60;. Booking.com ignores a manual order while its smart ordering is on, so Repull turns smart ordering off first and says so in &#x60;note&#x60;. &#x60;room_gallery: true&#x60; orders this listing&#39;s room gallery instead (rooms have no smart ordering). Duplicates, and ids not in that gallery, are refused before anything is sent. Re-sending the order already in place sends nothing.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and &#x60;inRoomGallery&#x60; marks the ones in this listing&#39;s room gallery (Expedia&#39;s &#x60;onRoomType&#x60;). Photo ids are the &#x60;id&#x60;s of &#x60;GET …/photos&#x60;; a photo that is not on this listing&#39;s property is refused with &#x60;404&#x60; before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param reorder_booking_listing_photos_request [ReorderBookingListingPhotosRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(ReorderBookingListingPhotos200Response, Integer, Hash)>] ReorderBookingListingPhotos200Response data, response status code and response headers
    def reorder_booking_listing_photos_with_http_info(id, reorder_booking_listing_photos_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.reorder_booking_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.reorder_booking_listing_photos"
      end
      # verify the required parameter 'reorder_booking_listing_photos_request' is set
      if @api_client.config.client_side_validation && reorder_booking_listing_photos_request.nil?
        fail ArgumentError, "Missing the required parameter 'reorder_booking_listing_photos_request' when calling BookingComApi.reorder_booking_listing_photos"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/photos/order'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(reorder_booking_listing_photos_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ReorderBookingListingPhotos200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.reorder_booking_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#reorder_booking_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Reply to Booking.com review
    # **Official Booking.com connection only (raw Booking.com data).** This writes through Booking.com's own reviews API, so it works only for properties on the official Booking.com connection. To reply on any channel and connection type, use `POST /v1/reviews/{id}/reply`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Post a public host reply to a guest review on Booking.com. Booking allows one host reply per review — repeated POSTs are rejected by upstream.  Booking.com does NOT support host-authored reviews of guests via the API (platform-level limitation), so this endpoint is reply-only.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param reply_booking_review_request [ReplyBookingReviewRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ReplyBookingReview200Response]
    def reply_booking_review(reply_booking_review_request, opts = {})
      data, _status_code, _headers = reply_booking_review_with_http_info(reply_booking_review_request, opts)
      data
    end

    # Reply to Booking.com review
    # **Official Booking.com connection only (raw Booking.com data).** This writes through Booking.com&#39;s own reviews API, so it works only for properties on the official Booking.com connection. To reply on any channel and connection type, use &#x60;POST /v1/reviews/{id}/reply&#x60;. For a property connected through the Booking.com Extranet login it answers &#x60;422 not_available_on_extranet&#x60; with the endpoint to use instead.  Post a public host reply to a guest review on Booking.com. Booking allows one host reply per review — repeated POSTs are rejected by upstream.  Booking.com does NOT support host-authored reviews of guests via the API (platform-level limitation), so this endpoint is reply-only.  &#x60;property_id&#x60; must be a Booking.com property connected to this workspace (&#x60;GET /v1/channels/booking/properties&#x60; lists them). Any other id — including one connected to a different workspace — returns &#x60;404 not_found&#x60;, the same answer as an id that does not exist.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param reply_booking_review_request [ReplyBookingReviewRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ReplyBookingReview200Response, Integer, Hash)>] ReplyBookingReview200Response data, response status code and response headers
    def reply_booking_review_with_http_info(reply_booking_review_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.reply_booking_review ...'
      end
      # verify the required parameter 'reply_booking_review_request' is set
      if @api_client.config.client_side_validation && reply_booking_review_request.nil?
        fail ArgumentError, "Missing the required parameter 'reply_booking_review_request' when calling BookingComApi.reply_booking_review"
      end
      # resource path
      local_var_path = '/v1/channels/booking/reviews'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(reply_booking_review_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ReplyBookingReview200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.reply_booking_review",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#reply_booking_review\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Send Booking.com message
    # **Official Booking.com connection only (raw Booking.com data).** This sends through Booking.com's own messaging API, so it works only for properties on the official Booking.com connection. To message a guest on any channel and connection type, use `POST /v1/conversations/{id}/messages`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Send a text message in a Booking.com conversation as the host. Booking enforces content rules similar to Airbnb.  **Text only.** To send photos, use `POST /v1/conversations/{id}/messages` with `attachments` (JPEG or PNG, up to 10 MB each, with message text) — it uploads the files to Booking.com and records them in the conversation. Passing `attachments`, `attachment_ids` or `mediaUrl` here returns `422 attachments_not_supported` and sends nothing.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param send_booking_message_request [SendBookingMessageRequest] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def send_booking_message(send_booking_message_request, opts = {})
      send_booking_message_with_http_info(send_booking_message_request, opts)
      nil
    end

    # Send Booking.com message
    # **Official Booking.com connection only (raw Booking.com data).** This sends through Booking.com&#39;s own messaging API, so it works only for properties on the official Booking.com connection. To message a guest on any channel and connection type, use &#x60;POST /v1/conversations/{id}/messages&#x60;. For a property connected through the Booking.com Extranet login it answers &#x60;422 not_available_on_extranet&#x60; with the endpoint to use instead.  Send a text message in a Booking.com conversation as the host. Booking enforces content rules similar to Airbnb.  **Text only.** To send photos, use &#x60;POST /v1/conversations/{id}/messages&#x60; with &#x60;attachments&#x60; (JPEG or PNG, up to 10 MB each, with message text) — it uploads the files to Booking.com and records them in the conversation. Passing &#x60;attachments&#x60;, &#x60;attachment_ids&#x60; or &#x60;mediaUrl&#x60; here returns &#x60;422 attachments_not_supported&#x60; and sends nothing.  &#x60;property_id&#x60; must be a Booking.com property connected to this workspace (&#x60;GET /v1/channels/booking/properties&#x60; lists them). Any other id — including one connected to a different workspace — returns &#x60;404 not_found&#x60;, the same answer as an id that does not exist.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param send_booking_message_request [SendBookingMessageRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def send_booking_message_with_http_info(send_booking_message_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.send_booking_message ...'
      end
      # verify the required parameter 'send_booking_message_request' is set
      if @api_client.config.client_side_validation && send_booking_message_request.nil?
        fail ArgumentError, "Missing the required parameter 'send_booking_message_request' when calling BookingComApi.send_booking_message"
      end
      # resource path
      local_var_path = '/v1/channels/booking/messaging'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(send_booking_message_request)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.send_booking_message",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#send_booking_message\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the Booking.com cover photo
    # Make one photo the main photo of the listing's Booking.com property — the photo guests see first. The gallery is read back. Sending the photo that already is the main photo changes nothing (`changed: false`).  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param set_vrbo_listing_cover_photo_request [SetVrboListingCoverPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [SetBookingListingCoverPhoto200Response]
    def set_booking_listing_cover_photo(id, set_vrbo_listing_cover_photo_request, opts = {})
      data, _status_code, _headers = set_booking_listing_cover_photo_with_http_info(id, set_vrbo_listing_cover_photo_request, opts)
      data
    end

    # Set the Booking.com cover photo
    # Make one photo the main photo of the listing&#39;s Booking.com property — the photo guests see first. The gallery is read back. Sending the photo that already is the main photo changes nothing (&#x60;changed: false&#x60;).  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and &#x60;inRoomGallery&#x60; marks the ones in this listing&#39;s room gallery (Expedia&#39;s &#x60;onRoomType&#x60;). Photo ids are the &#x60;id&#x60;s of &#x60;GET …/photos&#x60;; a photo that is not on this listing&#39;s property is refused with &#x60;404&#x60; before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param set_vrbo_listing_cover_photo_request [SetVrboListingCoverPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(SetBookingListingCoverPhoto200Response, Integer, Hash)>] SetBookingListingCoverPhoto200Response data, response status code and response headers
    def set_booking_listing_cover_photo_with_http_info(id, set_vrbo_listing_cover_photo_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.set_booking_listing_cover_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.set_booking_listing_cover_photo"
      end
      # verify the required parameter 'set_vrbo_listing_cover_photo_request' is set
      if @api_client.config.client_side_validation && set_vrbo_listing_cover_photo_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_vrbo_listing_cover_photo_request' when calling BookingComApi.set_booking_listing_cover_photo"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/photos/cover'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_vrbo_listing_cover_photo_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SetBookingListingCoverPhoto200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.set_booking_listing_cover_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#set_booking_listing_cover_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Booking.com rates/availability
    # **Deprecated** — use `PATCH /v1/availability/batch with `items[]` (or PUT /v1/availability/{id} with `ratePlanId`)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#booking-availability). It is removed only once no one calls it.  **Official Booking.com connection only (raw Booking.com data).** This writes through Booking.com's own rates and availability API, so it works only for properties on the official Booking.com connection. To change a listing's calendar on any channel, use `PUT /v1/availability/{propertyId}`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Write rates, availability and restrictions to a Booking.com property. `type` selects the write:  - `rates` — nightly prices, plus any length-of-stay / arrival restrictions sent with them. - `availability` — inventory (`availableRooms`), the stop-sell flag (`closed`), and restrictions. Omit `availableRooms` and `closed` for a restriction-only write. - `derived-pricing` — occupancy-based pricing: what a smaller party pays relative to the nightly price (see below).  **Dates are inclusive at both ends.** `{ \"start\": \"2026-11-04\", \"end\": \"2026-11-04\" }` is exactly one night.  **A rate amount needs an occupancy.** Booking.com stores the amount against the party size the rate plan prices: sent above that number it declines the price in silence, sent below it it answers 400. Send `occupancy`, or omit it and Repull resolves it from Booking.com's own data and echoes the value and its `source` back in `occupancy[]`. If it cannot be resolved the write is refused with `422` naming `updates[N].occupancy`.  **Restrictions are sent in the same call, on their own wire.** A price and a minimum stay are two writes on Booking.com's side. Send them together and the response reports each separately: `price` and `restrictions` carry their own state, their own read-back, and — when refused — Booking.com's own reason. The top-level `applied` is `partial` when they disagree, so a price that landed is never reported as a failure. `minStay`, `maxStay`, `minStayArrival`, `maxStayArrival`, `closedToArrival`, `closedToDeparture` and the advance booking window `minAdvanceRes` / `maxAdvanceRes` are written and read back. The advance window is a string in Booking.com's format — days and/or hours as `nD`, `nH` or `nDnH` (`\"2D\"`, `\"12H\"`, `\"1D6H\"`), at most `\"360D\"`; `\"0D\"` removes it; any other value is `422 restriction_out_of_range`. Booking.com keeps the window per night beside the night's own open/closed status, so Repull reads each night first and writes it back with its own status — a closed night stays closed. `exactStayArrival` is refused with `422 restriction_not_supported`; set it on the rate plan in the Extranet. Nothing you send is ever silently ignored.  **Length-of-stay limits.** Booking.com keeps a maximum stay of 1–90 nights and a minimum of 1–91; `0` removes the limit. A value outside that is refused with `422 restriction_out_of_range` naming the field — Booking.com would acknowledge it and then store something else (a `maxStayArrival` of 365 is stored as no maximum), so send `0` for \"no limit\". `minStay`/`maxStay` are stay-through limits (any stay covering the night); `minStayArrival`/`maxStayArrival` apply only to stays that start on the night.  **Occupancy-based pricing (`type: \"derived-pricing\"`).** The nightly price you write with `type: \"rates\"` is the price for `leadingOccupancy` guests (the rate plan's `maxPersons`). Each item in `occupancies` prices another party size relative to it: `additional` is a signed amount in the rate currency, `percentage` a signed percent. The rule applies to every night, date-specific prices included. A write replaces the rate plan's whole rule set; `\"occupancies\": []` removes every rule. Example — EUR 12.01 off for 1 and 2 guests on a 3-guest rate: `{\"type\":\"derived-pricing\",\"property_id\":\"17610853\",\"updates\":[{\"roomId\":\"1761085301\",\"rateId\":\"70596570\",\"leadingOccupancy\":3,\"occupancies\":[{\"persons\":2,\"additional\":-12.01},{\"persons\":1,\"additional\":-12.01}]}]}`. The rules are read back after the write, and at any time on `GET /v1/channels/booking/properties/{id}/rooms` (`rates[].occupancyPricing`). A wrong shape is `422 invalid_params` naming the field; a rule Booking.com refuses is `422 booking_rejected` with its code.  **Inventory is not part of a rate update.** `roomsToSell` on a `rates` update returns `422 inventory_not_in_rate_update`; send it as `type: \"availability\"` instead.  **The response says what is known.** Booking.com acknowledges a write with no per-date status, so the nights are read back — prices and restrictions out of the same read: `applied` is `verified`, `mismatch`, `partial`, `rejected` or `unverified` (send `verify: false` to skip the read-back). A restriction-only `availability` write is read back the same way. Every night is read, however long the range. A bare acknowledgement is never reported as \"all updates applied\". Booking.com stores a 1-night minimum as no minimum, so `minStay: 1` reads back as `0` and still counts as applied.  Restrictions never leak across channels — this endpoint writes only to Booking.com. When Booking.com refuses a write outright, their own reason comes back as `422 booking_rejected` with `booking_ruid`; a genuine outage on their side is `502 booking_error`.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param booking_availability_update_request [BookingAvailabilityUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateBookingAvailability200Response]
    def update_booking_availability(booking_availability_update_request, opts = {})
      data, _status_code, _headers = update_booking_availability_with_http_info(booking_availability_update_request, opts)
      data
    end

    # Update Booking.com rates/availability
    # **Deprecated** — use &#x60;PATCH /v1/availability/batch with &#x60;items[]&#x60; (or PUT /v1/availability/{id} with &#x60;ratePlanId&#x60;)&#x60;, which does the same for every channel. This endpoint keeps working; every response carries &#x60;Deprecation: true&#x60; and a &#x60;Link&#x60; to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#booking-availability). It is removed only once no one calls it.  **Official Booking.com connection only (raw Booking.com data).** This writes through Booking.com&#39;s own rates and availability API, so it works only for properties on the official Booking.com connection. To change a listing&#39;s calendar on any channel, use &#x60;PUT /v1/availability/{propertyId}&#x60;. For a property connected through the Booking.com Extranet login it answers &#x60;422 not_available_on_extranet&#x60; with the endpoint to use instead.  Write rates, availability and restrictions to a Booking.com property. &#x60;type&#x60; selects the write:  - &#x60;rates&#x60; — nightly prices, plus any length-of-stay / arrival restrictions sent with them. - &#x60;availability&#x60; — inventory (&#x60;availableRooms&#x60;), the stop-sell flag (&#x60;closed&#x60;), and restrictions. Omit &#x60;availableRooms&#x60; and &#x60;closed&#x60; for a restriction-only write. - &#x60;derived-pricing&#x60; — occupancy-based pricing: what a smaller party pays relative to the nightly price (see below).  **Dates are inclusive at both ends.** &#x60;{ \&quot;start\&quot;: \&quot;2026-11-04\&quot;, \&quot;end\&quot;: \&quot;2026-11-04\&quot; }&#x60; is exactly one night.  **A rate amount needs an occupancy.** Booking.com stores the amount against the party size the rate plan prices: sent above that number it declines the price in silence, sent below it it answers 400. Send &#x60;occupancy&#x60;, or omit it and Repull resolves it from Booking.com&#39;s own data and echoes the value and its &#x60;source&#x60; back in &#x60;occupancy[]&#x60;. If it cannot be resolved the write is refused with &#x60;422&#x60; naming &#x60;updates[N].occupancy&#x60;.  **Restrictions are sent in the same call, on their own wire.** A price and a minimum stay are two writes on Booking.com&#39;s side. Send them together and the response reports each separately: &#x60;price&#x60; and &#x60;restrictions&#x60; carry their own state, their own read-back, and — when refused — Booking.com&#39;s own reason. The top-level &#x60;applied&#x60; is &#x60;partial&#x60; when they disagree, so a price that landed is never reported as a failure. &#x60;minStay&#x60;, &#x60;maxStay&#x60;, &#x60;minStayArrival&#x60;, &#x60;maxStayArrival&#x60;, &#x60;closedToArrival&#x60;, &#x60;closedToDeparture&#x60; and the advance booking window &#x60;minAdvanceRes&#x60; / &#x60;maxAdvanceRes&#x60; are written and read back. The advance window is a string in Booking.com&#39;s format — days and/or hours as &#x60;nD&#x60;, &#x60;nH&#x60; or &#x60;nDnH&#x60; (&#x60;\&quot;2D\&quot;&#x60;, &#x60;\&quot;12H\&quot;&#x60;, &#x60;\&quot;1D6H\&quot;&#x60;), at most &#x60;\&quot;360D\&quot;&#x60;; &#x60;\&quot;0D\&quot;&#x60; removes it; any other value is &#x60;422 restriction_out_of_range&#x60;. Booking.com keeps the window per night beside the night&#39;s own open/closed status, so Repull reads each night first and writes it back with its own status — a closed night stays closed. &#x60;exactStayArrival&#x60; is refused with &#x60;422 restriction_not_supported&#x60;; set it on the rate plan in the Extranet. Nothing you send is ever silently ignored.  **Length-of-stay limits.** Booking.com keeps a maximum stay of 1–90 nights and a minimum of 1–91; &#x60;0&#x60; removes the limit. A value outside that is refused with &#x60;422 restriction_out_of_range&#x60; naming the field — Booking.com would acknowledge it and then store something else (a &#x60;maxStayArrival&#x60; of 365 is stored as no maximum), so send &#x60;0&#x60; for \&quot;no limit\&quot;. &#x60;minStay&#x60;/&#x60;maxStay&#x60; are stay-through limits (any stay covering the night); &#x60;minStayArrival&#x60;/&#x60;maxStayArrival&#x60; apply only to stays that start on the night.  **Occupancy-based pricing (&#x60;type: \&quot;derived-pricing\&quot;&#x60;).** The nightly price you write with &#x60;type: \&quot;rates\&quot;&#x60; is the price for &#x60;leadingOccupancy&#x60; guests (the rate plan&#39;s &#x60;maxPersons&#x60;). Each item in &#x60;occupancies&#x60; prices another party size relative to it: &#x60;additional&#x60; is a signed amount in the rate currency, &#x60;percentage&#x60; a signed percent. The rule applies to every night, date-specific prices included. A write replaces the rate plan&#39;s whole rule set; &#x60;\&quot;occupancies\&quot;: []&#x60; removes every rule. Example — EUR 12.01 off for 1 and 2 guests on a 3-guest rate: &#x60;{\&quot;type\&quot;:\&quot;derived-pricing\&quot;,\&quot;property_id\&quot;:\&quot;17610853\&quot;,\&quot;updates\&quot;:[{\&quot;roomId\&quot;:\&quot;1761085301\&quot;,\&quot;rateId\&quot;:\&quot;70596570\&quot;,\&quot;leadingOccupancy\&quot;:3,\&quot;occupancies\&quot;:[{\&quot;persons\&quot;:2,\&quot;additional\&quot;:-12.01},{\&quot;persons\&quot;:1,\&quot;additional\&quot;:-12.01}]}]}&#x60;. The rules are read back after the write, and at any time on &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60; (&#x60;rates[].occupancyPricing&#x60;). A wrong shape is &#x60;422 invalid_params&#x60; naming the field; a rule Booking.com refuses is &#x60;422 booking_rejected&#x60; with its code.  **Inventory is not part of a rate update.** &#x60;roomsToSell&#x60; on a &#x60;rates&#x60; update returns &#x60;422 inventory_not_in_rate_update&#x60;; send it as &#x60;type: \&quot;availability\&quot;&#x60; instead.  **The response says what is known.** Booking.com acknowledges a write with no per-date status, so the nights are read back — prices and restrictions out of the same read: &#x60;applied&#x60; is &#x60;verified&#x60;, &#x60;mismatch&#x60;, &#x60;partial&#x60;, &#x60;rejected&#x60; or &#x60;unverified&#x60; (send &#x60;verify: false&#x60; to skip the read-back). A restriction-only &#x60;availability&#x60; write is read back the same way. Every night is read, however long the range. A bare acknowledgement is never reported as \&quot;all updates applied\&quot;. Booking.com stores a 1-night minimum as no minimum, so &#x60;minStay: 1&#x60; reads back as &#x60;0&#x60; and still counts as applied.  Restrictions never leak across channels — this endpoint writes only to Booking.com. When Booking.com refuses a write outright, their own reason comes back as &#x60;422 booking_rejected&#x60; with &#x60;booking_ruid&#x60;; a genuine outage on their side is &#x60;502 booking_error&#x60;.  &#x60;property_id&#x60; must be a Booking.com property connected to this workspace (&#x60;GET /v1/channels/booking/properties&#x60; lists them). Any other id — including one connected to a different workspace — returns &#x60;404 not_found&#x60;, the same answer as an id that does not exist.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param booking_availability_update_request [BookingAvailabilityUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateBookingAvailability200Response, Integer, Hash)>] UpdateBookingAvailability200Response data, response status code and response headers
    def update_booking_availability_with_http_info(booking_availability_update_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.update_booking_availability ...'
      end
      # verify the required parameter 'booking_availability_update_request' is set
      if @api_client.config.client_side_validation && booking_availability_update_request.nil?
        fail ArgumentError, "Missing the required parameter 'booking_availability_update_request' when calling BookingComApi.update_booking_availability"
      end
      # resource path
      local_var_path = '/v1/channels/booking/availability'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(booking_availability_update_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateBookingAvailability200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.update_booking_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#update_booking_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set Booking.com charges
    # **Official Booking.com connection only (raw Booking.com data).** This writes through Booking.com's own charges API, which is available only on the official Booking.com connection. On an Extranet connection, change charges in the Booking.com Extranet. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Set or remove extra charges (cleaning fee, pet fee, taxes …) on a Booking.com property. The body carries the target `property_id` and `charges` in Booking.com's Charges API shape: `{ \"property_charges\": [...], \"room_charges\": [...] }`, each charge a `charge_key` (`type`, `guest_origin`, `travel_purpose`) and its `charge_periods`. The camelCase shape `GET` returns is accepted too, and a bare array is read as `property_charges`.  **Only the charge types you name are changed.** Every other charge on the property is left as it is, so you do not need to resend charges you are not changing.  **Removing a charge:** send the charge with `configuration: null` on each period to clear, using the `from` date `GET` returns for that period:  ```json {\"property_id\":\"17734092\",\"charges\":{\"property_charges\":[{\"charge_key\":{\"type\":\"PETFEE\",\"guest_origin\":\"ANY\",\"travel_purpose\":\"ANY\"},\"charge_periods\":[{\"applicable\":{\"from\":\"2026-11-26\"},\"configuration\":null}]}]}} ```  An amount of `0` and an empty `charge_periods` do not remove a charge — Booking.com refuses both, and so does this endpoint, with `422 invalid_params` naming the field. A write Booking.com refuses is `422 booking_rejected` with Booking.com's own reason.  Modes Booking.com accepts on a write: `PER_STAY`, `PER_NIGHT`, `PER_PERSON_PER_STAY`, `PER_PERSON_PER_NIGHT`, `PERCENTAGE` (with `base`) and `INCALCULABLE`. There is no per-pet mode.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param update_booking_charges_request [UpdateBookingChargesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def update_booking_charges(update_booking_charges_request, opts = {})
      update_booking_charges_with_http_info(update_booking_charges_request, opts)
      nil
    end

    # Set Booking.com charges
    # **Official Booking.com connection only (raw Booking.com data).** This writes through Booking.com&#39;s own charges API, which is available only on the official Booking.com connection. On an Extranet connection, change charges in the Booking.com Extranet. For a property connected through the Booking.com Extranet login it answers &#x60;422 not_available_on_extranet&#x60; with the endpoint to use instead.  Set or remove extra charges (cleaning fee, pet fee, taxes …) on a Booking.com property. The body carries the target &#x60;property_id&#x60; and &#x60;charges&#x60; in Booking.com&#39;s Charges API shape: &#x60;{ \&quot;property_charges\&quot;: [...], \&quot;room_charges\&quot;: [...] }&#x60;, each charge a &#x60;charge_key&#x60; (&#x60;type&#x60;, &#x60;guest_origin&#x60;, &#x60;travel_purpose&#x60;) and its &#x60;charge_periods&#x60;. The camelCase shape &#x60;GET&#x60; returns is accepted too, and a bare array is read as &#x60;property_charges&#x60;.  **Only the charge types you name are changed.** Every other charge on the property is left as it is, so you do not need to resend charges you are not changing.  **Removing a charge:** send the charge with &#x60;configuration: null&#x60; on each period to clear, using the &#x60;from&#x60; date &#x60;GET&#x60; returns for that period:  &#x60;&#x60;&#x60;json {\&quot;property_id\&quot;:\&quot;17734092\&quot;,\&quot;charges\&quot;:{\&quot;property_charges\&quot;:[{\&quot;charge_key\&quot;:{\&quot;type\&quot;:\&quot;PETFEE\&quot;,\&quot;guest_origin\&quot;:\&quot;ANY\&quot;,\&quot;travel_purpose\&quot;:\&quot;ANY\&quot;},\&quot;charge_periods\&quot;:[{\&quot;applicable\&quot;:{\&quot;from\&quot;:\&quot;2026-11-26\&quot;},\&quot;configuration\&quot;:null}]}]}} &#x60;&#x60;&#x60;  An amount of &#x60;0&#x60; and an empty &#x60;charge_periods&#x60; do not remove a charge — Booking.com refuses both, and so does this endpoint, with &#x60;422 invalid_params&#x60; naming the field. A write Booking.com refuses is &#x60;422 booking_rejected&#x60; with Booking.com&#39;s own reason.  Modes Booking.com accepts on a write: &#x60;PER_STAY&#x60;, &#x60;PER_NIGHT&#x60;, &#x60;PER_PERSON_PER_STAY&#x60;, &#x60;PER_PERSON_PER_NIGHT&#x60;, &#x60;PERCENTAGE&#x60; (with &#x60;base&#x60;) and &#x60;INCALCULABLE&#x60;. There is no per-pet mode.  &#x60;property_id&#x60; must be a Booking.com property connected to this workspace (&#x60;GET /v1/channels/booking/properties&#x60; lists them). Any other id — including one connected to a different workspace — returns &#x60;404 not_found&#x60;, the same answer as an id that does not exist.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param update_booking_charges_request [UpdateBookingChargesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def update_booking_charges_with_http_info(update_booking_charges_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.update_booking_charges ...'
      end
      # verify the required parameter 'update_booking_charges_request' is set
      if @api_client.config.client_side_validation && update_booking_charges_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_booking_charges_request' when calling BookingComApi.update_booking_charges"
      end
      # resource path
      local_var_path = '/v1/channels/booking/charges'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_booking_charges_request)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.update_booking_charges",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#update_booking_charges\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Booking.com content
    # Write one kind of content to a Booking.com property only. Nothing on the canonical listing or on Airbnb changes. To send the listing's own content to every channel instead, use `PUT /v1/listings/{id}/content` and publish.  | `type` | What it is | |---|---| | `photos` | The property's photos, across every page of Booking.com's photo list (if Repull has to stop early the answer says `truncated: true` with `truncatedReason`). Add `room_id` to read one room's gallery. To delete photos, set the order, the main photo or tags, use `/v1/channels/booking/listings/{id}/photos` (and `/photos/order`, `/photos/cover`), the same photo routes Airbnb and Vrbo have. | | `facilities` | Property facilities, or a room's with `room_id`. `GET` returns Booking.com's id with `name` — Booking.com's own name for it (`PARKING`, `WIRELESS_LAN`), from its Facilities meta list — and `category: null` (Booking.com's official API has no facility categories). Write back with the ids. | | `description` | The property description. Booking.com rewrites what you send into its own multilingual copy; allow about 3 hours to appear. | | `settings` | House rules, pets, children, damage deposit, invoice recipient, booking model. | | `policies` | Cancellation and prepayment policies. | | `licences` | The region's licence rules and the licence on file. | | `checkin_methods` | How guests get in (holiday homes). | | `contacts` | Who Booking.com contacts about the property. |  `amenities` is accepted as another name for `facilities`, and `descriptions` for `description`.  What each `type` takes:  - `description`: `text`, optional `language` (default `en`). - `facilities`: `facilities: [{ facilityId | roomFacilityId, state: \"PRESENT\" | \"MISSING\", instances? }]` — the ids `GET ?type=facilities` returns. Facilities you do not send stay as they are. - `photos`: `photos: [{ url }]`, uploaded in the background. With `room_id`, send `photo_ids` instead to add photos that have finished processing to that room. - `settings`: `settings: { <block>: {…} }`, for example `{ \"pets\": { \"pets_allowed\": \"PETS_ALLOWED\" } }`. Each block is written separately and reported in `results`. Setting `pets_allowed` to `PETS_NOT_ALLOWED` also removes the property's pet fee (`results.pets.petFeeRemoved`) and sets `policies.booking.allowsPets` to `false` on the listings mapped to it, so a later push does not add a pet fee back. - `policies`: `policyCode` (152 = free cancellation at any time, 1 = non-refundable, …), optional `prepaymentRequired`; add `policyId` to change an existing policy. A property holds at most 7 policies and none can be deleted. - `licences`: `variantId` and `contentData: [{ name, value }]`, from the rules `GET ?type=licences` returns; optional `room_id`. - `checkin_methods`: `methods: [{ checkin_method }]`, using a name from `GET ?type=checkin_methods` `available`. - `contacts`: `contacts: [...]` in Booking.com's contact shape.  If Booking.com refuses the write, the response is `422 booking_rejected` with Booking.com's reason, even when Booking.com answered HTTP 200. Resending the same body will be refused again.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param update_booking_content_request [UpdateBookingContentRequest] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def update_booking_content(update_booking_content_request, opts = {})
      update_booking_content_with_http_info(update_booking_content_request, opts)
      nil
    end

    # Update Booking.com content
    # Write one kind of content to a Booking.com property only. Nothing on the canonical listing or on Airbnb changes. To send the listing&#39;s own content to every channel instead, use &#x60;PUT /v1/listings/{id}/content&#x60; and publish.  | &#x60;type&#x60; | What it is | |---|---| | &#x60;photos&#x60; | The property&#39;s photos, across every page of Booking.com&#39;s photo list (if Repull has to stop early the answer says &#x60;truncated: true&#x60; with &#x60;truncatedReason&#x60;). Add &#x60;room_id&#x60; to read one room&#39;s gallery. To delete photos, set the order, the main photo or tags, use &#x60;/v1/channels/booking/listings/{id}/photos&#x60; (and &#x60;/photos/order&#x60;, &#x60;/photos/cover&#x60;), the same photo routes Airbnb and Vrbo have. | | &#x60;facilities&#x60; | Property facilities, or a room&#39;s with &#x60;room_id&#x60;. &#x60;GET&#x60; returns Booking.com&#39;s id with &#x60;name&#x60; — Booking.com&#39;s own name for it (&#x60;PARKING&#x60;, &#x60;WIRELESS_LAN&#x60;), from its Facilities meta list — and &#x60;category: null&#x60; (Booking.com&#39;s official API has no facility categories). Write back with the ids. | | &#x60;description&#x60; | The property description. Booking.com rewrites what you send into its own multilingual copy; allow about 3 hours to appear. | | &#x60;settings&#x60; | House rules, pets, children, damage deposit, invoice recipient, booking model. | | &#x60;policies&#x60; | Cancellation and prepayment policies. | | &#x60;licences&#x60; | The region&#39;s licence rules and the licence on file. | | &#x60;checkin_methods&#x60; | How guests get in (holiday homes). | | &#x60;contacts&#x60; | Who Booking.com contacts about the property. |  &#x60;amenities&#x60; is accepted as another name for &#x60;facilities&#x60;, and &#x60;descriptions&#x60; for &#x60;description&#x60;.  What each &#x60;type&#x60; takes:  - &#x60;description&#x60;: &#x60;text&#x60;, optional &#x60;language&#x60; (default &#x60;en&#x60;). - &#x60;facilities&#x60;: &#x60;facilities: [{ facilityId | roomFacilityId, state: \&quot;PRESENT\&quot; | \&quot;MISSING\&quot;, instances? }]&#x60; — the ids &#x60;GET ?type&#x3D;facilities&#x60; returns. Facilities you do not send stay as they are. - &#x60;photos&#x60;: &#x60;photos: [{ url }]&#x60;, uploaded in the background. With &#x60;room_id&#x60;, send &#x60;photo_ids&#x60; instead to add photos that have finished processing to that room. - &#x60;settings&#x60;: &#x60;settings: { &lt;block&gt;: {…} }&#x60;, for example &#x60;{ \&quot;pets\&quot;: { \&quot;pets_allowed\&quot;: \&quot;PETS_ALLOWED\&quot; } }&#x60;. Each block is written separately and reported in &#x60;results&#x60;. Setting &#x60;pets_allowed&#x60; to &#x60;PETS_NOT_ALLOWED&#x60; also removes the property&#39;s pet fee (&#x60;results.pets.petFeeRemoved&#x60;) and sets &#x60;policies.booking.allowsPets&#x60; to &#x60;false&#x60; on the listings mapped to it, so a later push does not add a pet fee back. - &#x60;policies&#x60;: &#x60;policyCode&#x60; (152 &#x3D; free cancellation at any time, 1 &#x3D; non-refundable, …), optional &#x60;prepaymentRequired&#x60;; add &#x60;policyId&#x60; to change an existing policy. A property holds at most 7 policies and none can be deleted. - &#x60;licences&#x60;: &#x60;variantId&#x60; and &#x60;contentData: [{ name, value }]&#x60;, from the rules &#x60;GET ?type&#x3D;licences&#x60; returns; optional &#x60;room_id&#x60;. - &#x60;checkin_methods&#x60;: &#x60;methods: [{ checkin_method }]&#x60;, using a name from &#x60;GET ?type&#x3D;checkin_methods&#x60; &#x60;available&#x60;. - &#x60;contacts&#x60;: &#x60;contacts: [...]&#x60; in Booking.com&#39;s contact shape.  If Booking.com refuses the write, the response is &#x60;422 booking_rejected&#x60; with Booking.com&#39;s reason, even when Booking.com answered HTTP 200. Resending the same body will be refused again.  &#x60;property_id&#x60; must be a Booking.com property connected to this workspace (&#x60;GET /v1/channels/booking/properties&#x60; lists them). Any other id — including one connected to a different workspace — returns &#x60;404 not_found&#x60;, the same answer as an id that does not exist.  Returns &#x60;403 listing_inactive&#x60; when any listing mapped to the Booking.com property is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param update_booking_content_request [UpdateBookingContentRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def update_booking_content_with_http_info(update_booking_content_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.update_booking_content ...'
      end
      # verify the required parameter 'update_booking_content_request' is set
      if @api_client.config.client_side_validation && update_booking_content_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_booking_content_request' when calling BookingComApi.update_booking_content"
      end
      # resource path
      local_var_path = '/v1/channels/booking/content'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_booking_content_request)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.update_booking_content",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#update_booking_content\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set a Booking.com property's host profile
    # Change the host profile of one Booking.com property. Every field is optional: **fields you leave out stay as they are** on Booking.com, and so do message languages you leave out.  - `nameOrCompany`, `isCompanyProfile`, `hostLocation` (`onsite` / `offsite`), `builtDate`, `renovatedDate`, `rentingSince` (dates as `YYYY-MM-DD`; Booking.com cannot clear a date once set). - `languagesSpoken`: Booking.com language codes, e.g. `[\"en-gb\", \"sv\"]`. Replaces the list; `[]` clears it. - `photoUrl`: an image URL Repull downloads and uploads as the host photo or company logo; `null` removes the photo. - `messages`: `{ \"aboutHost\": { \"en-gb\": \"…\", \"sv\": \"…\" }, \"neighbourhood\": { … } }`. Types: `aboutHost` (Booking.com `owner_info`), `neighbourhood` (`neighborhood_info`), `welcome` (`welcome_message`), `familyTips` (Booking.com family tips). One message per type and language, at most 2,000 characters. A language set to `null` or `\"\"` removes that message; a type set to `null` removes it in every language. Languages are Booking.com codes: `en-gb` or `en-us`, not `en`.  Only what differs from Booking.com's current profile is sent, so repeating a request changes nothing (`changed: []`). The answer is the profile as Booking.com holds it afterwards, plus `changed`, the parts that were written.  To apply the same profile to many properties, or all of them, use `PUT /v1/channels/booking/host-profile`.  Refusals: `422 invalid_params` (checked before anything is sent; `valid_values` lists the accepted language codes), `422 photo_fetch_failed` (the photo URL could not be downloaded), `422 booking_rejected` (Booking.com refused; `message` is its reason, `booking_ruid` its request id, `changed` what did land and `errors` each refused part), `403 listing_inactive`, `403 insufficient_access`, `409 ambiguous_booking_mapping` (pass `?hotel_id=`), `422 not_available_on_extranet`.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The host profile of the Booking.com property this listing is published under.
    # @param booking_host_profile_update [BookingHostProfileUpdate] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. A read without it uses the oldest mapping (the rest are in &#x60;otherHotelIds&#x60;); a write without it is refused with &#x60;409 ambiguous_booking_mapping&#x60;.
    # @return [BookingHostProfileWriteResponse]
    def update_booking_host_profile(id, booking_host_profile_update, opts = {})
      data, _status_code, _headers = update_booking_host_profile_with_http_info(id, booking_host_profile_update, opts)
      data
    end

    # Set a Booking.com property&#39;s host profile
    # Change the host profile of one Booking.com property. Every field is optional: **fields you leave out stay as they are** on Booking.com, and so do message languages you leave out.  - &#x60;nameOrCompany&#x60;, &#x60;isCompanyProfile&#x60;, &#x60;hostLocation&#x60; (&#x60;onsite&#x60; / &#x60;offsite&#x60;), &#x60;builtDate&#x60;, &#x60;renovatedDate&#x60;, &#x60;rentingSince&#x60; (dates as &#x60;YYYY-MM-DD&#x60;; Booking.com cannot clear a date once set). - &#x60;languagesSpoken&#x60;: Booking.com language codes, e.g. &#x60;[\&quot;en-gb\&quot;, \&quot;sv\&quot;]&#x60;. Replaces the list; &#x60;[]&#x60; clears it. - &#x60;photoUrl&#x60;: an image URL Repull downloads and uploads as the host photo or company logo; &#x60;null&#x60; removes the photo. - &#x60;messages&#x60;: &#x60;{ \&quot;aboutHost\&quot;: { \&quot;en-gb\&quot;: \&quot;…\&quot;, \&quot;sv\&quot;: \&quot;…\&quot; }, \&quot;neighbourhood\&quot;: { … } }&#x60;. Types: &#x60;aboutHost&#x60; (Booking.com &#x60;owner_info&#x60;), &#x60;neighbourhood&#x60; (&#x60;neighborhood_info&#x60;), &#x60;welcome&#x60; (&#x60;welcome_message&#x60;), &#x60;familyTips&#x60; (Booking.com family tips). One message per type and language, at most 2,000 characters. A language set to &#x60;null&#x60; or &#x60;\&quot;\&quot;&#x60; removes that message; a type set to &#x60;null&#x60; removes it in every language. Languages are Booking.com codes: &#x60;en-gb&#x60; or &#x60;en-us&#x60;, not &#x60;en&#x60;.  Only what differs from Booking.com&#39;s current profile is sent, so repeating a request changes nothing (&#x60;changed: []&#x60;). The answer is the profile as Booking.com holds it afterwards, plus &#x60;changed&#x60;, the parts that were written.  To apply the same profile to many properties, or all of them, use &#x60;PUT /v1/channels/booking/host-profile&#x60;.  Refusals: &#x60;422 invalid_params&#x60; (checked before anything is sent; &#x60;valid_values&#x60; lists the accepted language codes), &#x60;422 photo_fetch_failed&#x60; (the photo URL could not be downloaded), &#x60;422 booking_rejected&#x60; (Booking.com refused; &#x60;message&#x60; is its reason, &#x60;booking_ruid&#x60; its request id, &#x60;changed&#x60; what did land and &#x60;errors&#x60; each refused part), &#x60;403 listing_inactive&#x60;, &#x60;403 insufficient_access&#x60;, &#x60;409 ambiguous_booking_mapping&#x60; (pass &#x60;?hotel_id&#x3D;&#x60;), &#x60;422 not_available_on_extranet&#x60;.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The host profile of the Booking.com property this listing is published under.
    # @param booking_host_profile_update [BookingHostProfileUpdate] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. A read without it uses the oldest mapping (the rest are in &#x60;otherHotelIds&#x60;); a write without it is refused with &#x60;409 ambiguous_booking_mapping&#x60;.
    # @return [Array<(BookingHostProfileWriteResponse, Integer, Hash)>] BookingHostProfileWriteResponse data, response status code and response headers
    def update_booking_host_profile_with_http_info(id, booking_host_profile_update, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.update_booking_host_profile ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.update_booking_host_profile"
      end
      # verify the required parameter 'booking_host_profile_update' is set
      if @api_client.config.client_side_validation && booking_host_profile_update.nil?
        fail ArgumentError, "Missing the required parameter 'booking_host_profile_update' when calling BookingComApi.update_booking_host_profile"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}/host-profile'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(booking_host_profile_update)

      # return_type
      return_type = opts[:debug_return_type] || 'BookingHostProfileWriteResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.update_booking_host_profile",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#update_booking_host_profile\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the Booking.com room size and floors
    # Set the room's size (`interiorSize: { value, unit: sqm | sqft }`, as on Vrbo) and the floors it is on (`floors`, 0 = ground floor). Only what differs from Booking.com is sent, one part at a time, so a refused part does not stop the other: some refused is `200` with `errors`, all refused is `422 booking_rejected`. The answer is read back from Booking.com.  What lands is also stored on the listing, so a later `POST /v1/listings/{id}/publish/booking` sends the same instead of reverting it (`storedOnListingId`). The size goes to `details.propertySize`, the lowest floor to `details.listingFloor`.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param update_booking_listing_details_request [UpdateBookingListingDetailsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [UpdateBookingListingDetails200Response]
    def update_booking_listing_details(id, update_booking_listing_details_request, opts = {})
      data, _status_code, _headers = update_booking_listing_details_with_http_info(id, update_booking_listing_details_request, opts)
      data
    end

    # Set the Booking.com room size and floors
    # Set the room&#39;s size (&#x60;interiorSize: { value, unit: sqm | sqft }&#x60;, as on Vrbo) and the floors it is on (&#x60;floors&#x60;, 0 &#x3D; ground floor). Only what differs from Booking.com is sent, one part at a time, so a refused part does not stop the other: some refused is &#x60;200&#x60; with &#x60;errors&#x60;, all refused is &#x60;422 booking_rejected&#x60;. The answer is read back from Booking.com.  What lands is also stored on the listing, so a later &#x60;POST /v1/listings/{id}/publish/booking&#x60; sends the same instead of reverting it (&#x60;storedOnListingId&#x60;). The size goes to &#x60;details.propertySize&#x60;, the lowest floor to &#x60;details.listingFloor&#x60;.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param update_booking_listing_details_request [UpdateBookingListingDetailsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(UpdateBookingListingDetails200Response, Integer, Hash)>] UpdateBookingListingDetails200Response data, response status code and response headers
    def update_booking_listing_details_with_http_info(id, update_booking_listing_details_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.update_booking_listing_details ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.update_booking_listing_details"
      end
      # verify the required parameter 'update_booking_listing_details_request' is set
      if @api_client.config.client_side_validation && update_booking_listing_details_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_booking_listing_details_request' when calling BookingComApi.update_booking_listing_details"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/details'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_booking_listing_details_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateBookingListingDetails200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.update_booking_listing_details",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#update_booking_listing_details\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update a Booking.com photo
    # Change one photo: its tags (`tag_ids` replaces them; `[]` removes them all) and whether it is in this listing's room gallery (`room_gallery: true` puts it in, `false` takes it out — the photo stays on the property). Each part is sent on its own: when one is refused and the other lands the answer is `200` with `errors`; when nothing lands it is `422 booking_rejected`. The answer is the photo as Booking.com now has it.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param update_booking_listing_photo_request [UpdateBookingListingPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [UpdateBookingListingPhoto200Response]
    def update_booking_listing_photo(id, update_booking_listing_photo_request, opts = {})
      data, _status_code, _headers = update_booking_listing_photo_with_http_info(id, update_booking_listing_photo_request, opts)
      data
    end

    # Update a Booking.com photo
    # Change one photo: its tags (&#x60;tag_ids&#x60; replaces them; &#x60;[]&#x60; removes them all) and whether it is in this listing&#39;s room gallery (&#x60;room_gallery: true&#x60; puts it in, &#x60;false&#x60; takes it out — the photo stays on the property). Each part is sent on its own: when one is refused and the other lands the answer is &#x60;200&#x60; with &#x60;errors&#x60;; when nothing lands it is &#x60;422 booking_rejected&#x60;. The answer is the photo as Booking.com now has it.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and &#x60;inRoomGallery&#x60; marks the ones in this listing&#39;s room gallery (Expedia&#39;s &#x60;onRoomType&#x60;). Photo ids are the &#x60;id&#x60;s of &#x60;GET …/photos&#x60;; a photo that is not on this listing&#39;s property is refused with &#x60;404&#x60; before anything is sent.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param update_booking_listing_photo_request [UpdateBookingListingPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(UpdateBookingListingPhoto200Response, Integer, Hash)>] UpdateBookingListingPhoto200Response data, response status code and response headers
    def update_booking_listing_photo_with_http_info(id, update_booking_listing_photo_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.update_booking_listing_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.update_booking_listing_photo"
      end
      # verify the required parameter 'update_booking_listing_photo_request' is set
      if @api_client.config.client_side_validation && update_booking_listing_photo_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_booking_listing_photo_request' when calling BookingComApi.update_booking_listing_photo"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_booking_listing_photo_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateBookingListingPhoto200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.update_booking_listing_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#update_booking_listing_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update Booking.com pricing for a listing
    # Writes nightly prices for a listing's Booking.com room + rate plan. Each update needs `roomId` + `rateId` + `dateRange` + `price` + `currency`; `dateRange` is inclusive at both ends, so `start` equal to `end` writes exactly one night.  **Occupancy.** Booking.com stores a rate amount against the party size the rate plan prices. Send `occupancy` and that is what is used; omit it and it is resolved from Booking.com's own data for that (room, rate plan) and echoed back in `occupancy[]` with its `source`. When it cannot be resolved the write is refused with `422` naming `updates[N].occupancy` — a price is never sent at a guessed party size, because Booking.com declines such an amount without saying so.  **Inventory is a separate write.** `roomsToSell` on a rate update returns `422 inventory_not_in_rate_update`; use `PUT /v1/channels/booking/availability` with `type: \"availability\"`.  **Restrictions ride along, on their own wire.** Send `restrictions` with the price and Booking.com receives two writes; the response reports each separately in `price` and `restrictions`, each with its own state, read-back and — when refused — Booking.com's own reason. `minStay`, `maxStay`, `minStayArrival`, `maxStayArrival`, `closedToArrival`, `closedToDeparture` and the advance booking window `minAdvanceRes` / `maxAdvanceRes` are written and read back. The advance window is a string in Booking.com's format — days and/or hours as `nD`, `nH` or `nDnH` (`\"2D\"`, `\"12H\"`, `\"1D6H\"`), at most `\"360D\"`; `\"0D\"` removes it; any other value is `422 restriction_out_of_range`. Booking.com keeps the window per night beside the night's own open/closed status, so Repull reads each night first and writes it back with its own status — a closed night stays closed. `exactStayArrival` is refused with `422 restriction_not_supported`; set it on the rate plan in the Extranet. Nothing you send is silently ignored.  **The response says what is known.** Booking.com acknowledges a write without per-date status, so the affected nights are read back — prices and restrictions out of the same read — and `applied` reports `verified`, `mismatch`, `partial`, `rejected` or `unverified`. `partial` means one half landed and the other did not, which is never reported as a total failure. Send `verify: false` to skip the read-back; `applied` is then `unverified`. Booking.com stores a 1-night minimum as no minimum, so `minStay: 1` reads back as `0` and still counts as applied.  `id` is a Repull listing id. When it is published under several Booking.com properties this returns `409 ambiguous_booking_mapping` and pushes nothing — name the property with `?hotel_id=` instead.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param booking_pricing_update_request [BookingPricingUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in &#x60;otherHotelIds&#x60;), while a write is refused with &#x60;409 ambiguous_booking_mapping&#x60; rather than guess. &#x60;GET /v1/channels/booking/properties&#x60; lists the valid ids.
    # @return [BookingPricingUpdateResponse]
    def update_booking_listing_pricing(id, booking_pricing_update_request, opts = {})
      data, _status_code, _headers = update_booking_listing_pricing_with_http_info(id, booking_pricing_update_request, opts)
      data
    end

    # Update Booking.com pricing for a listing
    # Writes nightly prices for a listing&#39;s Booking.com room + rate plan. Each update needs &#x60;roomId&#x60; + &#x60;rateId&#x60; + &#x60;dateRange&#x60; + &#x60;price&#x60; + &#x60;currency&#x60;; &#x60;dateRange&#x60; is inclusive at both ends, so &#x60;start&#x60; equal to &#x60;end&#x60; writes exactly one night.  **Occupancy.** Booking.com stores a rate amount against the party size the rate plan prices. Send &#x60;occupancy&#x60; and that is what is used; omit it and it is resolved from Booking.com&#39;s own data for that (room, rate plan) and echoed back in &#x60;occupancy[]&#x60; with its &#x60;source&#x60;. When it cannot be resolved the write is refused with &#x60;422&#x60; naming &#x60;updates[N].occupancy&#x60; — a price is never sent at a guessed party size, because Booking.com declines such an amount without saying so.  **Inventory is a separate write.** &#x60;roomsToSell&#x60; on a rate update returns &#x60;422 inventory_not_in_rate_update&#x60;; use &#x60;PUT /v1/channels/booking/availability&#x60; with &#x60;type: \&quot;availability\&quot;&#x60;.  **Restrictions ride along, on their own wire.** Send &#x60;restrictions&#x60; with the price and Booking.com receives two writes; the response reports each separately in &#x60;price&#x60; and &#x60;restrictions&#x60;, each with its own state, read-back and — when refused — Booking.com&#39;s own reason. &#x60;minStay&#x60;, &#x60;maxStay&#x60;, &#x60;minStayArrival&#x60;, &#x60;maxStayArrival&#x60;, &#x60;closedToArrival&#x60;, &#x60;closedToDeparture&#x60; and the advance booking window &#x60;minAdvanceRes&#x60; / &#x60;maxAdvanceRes&#x60; are written and read back. The advance window is a string in Booking.com&#39;s format — days and/or hours as &#x60;nD&#x60;, &#x60;nH&#x60; or &#x60;nDnH&#x60; (&#x60;\&quot;2D\&quot;&#x60;, &#x60;\&quot;12H\&quot;&#x60;, &#x60;\&quot;1D6H\&quot;&#x60;), at most &#x60;\&quot;360D\&quot;&#x60;; &#x60;\&quot;0D\&quot;&#x60; removes it; any other value is &#x60;422 restriction_out_of_range&#x60;. Booking.com keeps the window per night beside the night&#39;s own open/closed status, so Repull reads each night first and writes it back with its own status — a closed night stays closed. &#x60;exactStayArrival&#x60; is refused with &#x60;422 restriction_not_supported&#x60;; set it on the rate plan in the Extranet. Nothing you send is silently ignored.  **The response says what is known.** Booking.com acknowledges a write without per-date status, so the affected nights are read back — prices and restrictions out of the same read — and &#x60;applied&#x60; reports &#x60;verified&#x60;, &#x60;mismatch&#x60;, &#x60;partial&#x60;, &#x60;rejected&#x60; or &#x60;unverified&#x60;. &#x60;partial&#x60; means one half landed and the other did not, which is never reported as a total failure. Send &#x60;verify: false&#x60; to skip the read-back; &#x60;applied&#x60; is then &#x60;unverified&#x60;. Booking.com stores a 1-night minimum as no minimum, so &#x60;minStay: 1&#x60; reads back as &#x60;0&#x60; and still counts as applied.  &#x60;id&#x60; is a Repull listing id. When it is published under several Booking.com properties this returns &#x60;409 ambiguous_booking_mapping&#x60; and pushes nothing — name the property with &#x60;?hotel_id&#x3D;&#x60; instead.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param booking_pricing_update_request [BookingPricingUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in &#x60;otherHotelIds&#x60;), while a write is refused with &#x60;409 ambiguous_booking_mapping&#x60; rather than guess. &#x60;GET /v1/channels/booking/properties&#x60; lists the valid ids.
    # @return [Array<(BookingPricingUpdateResponse, Integer, Hash)>] BookingPricingUpdateResponse data, response status code and response headers
    def update_booking_listing_pricing_with_http_info(id, booking_pricing_update_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.update_booking_listing_pricing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.update_booking_listing_pricing"
      end
      # verify the required parameter 'booking_pricing_update_request' is set
      if @api_client.config.client_side_validation && booking_pricing_update_request.nil?
        fail ArgumentError, "Missing the required parameter 'booking_pricing_update_request' when calling BookingComApi.update_booking_listing_pricing"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/pricing'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(booking_pricing_update_request)

      # return_type
      return_type = opts[:debug_return_type] || 'BookingPricingUpdateResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.update_booking_listing_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#update_booking_listing_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the Booking.com rooms
    # Set the bedrooms and living rooms with their beds — Airbnb's `room_type` and `beds[{type, quantity}]`. Booking.com sub-rooms have no ids of their own, so this is the whole layout (like Expedia's room-type `spaces`): it replaces what Booking.com has, and each room gets exactly the beds sent. A single-room unit type takes one `studio`; an Apartment, Holiday Home and the like take bedrooms and living rooms; a layout of the other kind is refused with `422 invalid_params` before anything is sent. The layout already in place sends nothing (`changed: false`). The answer is the layout read back from Booking.com; `previous` is the one before.  What lands is also stored on the listing, so a later `POST /v1/listings/{id}/publish/booking` sends the same instead of reverting it (`storedOnListingId`).
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param update_booking_listing_rooms_request [UpdateBookingListingRoomsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [UpdateBookingListingRooms200Response]
    def update_booking_listing_rooms(id, update_booking_listing_rooms_request, opts = {})
      data, _status_code, _headers = update_booking_listing_rooms_with_http_info(id, update_booking_listing_rooms_request, opts)
      data
    end

    # Set the Booking.com rooms
    # Set the bedrooms and living rooms with their beds — Airbnb&#39;s &#x60;room_type&#x60; and &#x60;beds[{type, quantity}]&#x60;. Booking.com sub-rooms have no ids of their own, so this is the whole layout (like Expedia&#39;s room-type &#x60;spaces&#x60;): it replaces what Booking.com has, and each room gets exactly the beds sent. A single-room unit type takes one &#x60;studio&#x60;; an Apartment, Holiday Home and the like take bedrooms and living rooms; a layout of the other kind is refused with &#x60;422 invalid_params&#x60; before anything is sent. The layout already in place sends nothing (&#x60;changed: false&#x60;). The answer is the layout read back from Booking.com; &#x60;previous&#x60; is the one before.  What lands is also stored on the listing, so a later &#x60;POST /v1/listings/{id}/publish/booking&#x60; sends the same instead of reverting it (&#x60;storedOnListingId&#x60;).
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to).
    # @param update_booking_listing_rooms_request [UpdateBookingListingRoomsRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;).
    # @return [Array<(UpdateBookingListingRooms200Response, Integer, Hash)>] UpdateBookingListingRooms200Response data, response status code and response headers
    def update_booking_listing_rooms_with_http_info(id, update_booking_listing_rooms_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.update_booking_listing_rooms ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.update_booking_listing_rooms"
      end
      # verify the required parameter 'update_booking_listing_rooms_request' is set
      if @api_client.config.client_side_validation && update_booking_listing_rooms_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_booking_listing_rooms_request' when calling BookingComApi.update_booking_listing_rooms"
      end
      # resource path
      local_var_path = '/v1/channels/booking/listings/{id}/rooms'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_booking_listing_rooms_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateBookingListingRooms200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.update_booking_listing_rooms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#update_booking_listing_rooms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Upload a Booking.com host photo or company logo
    # Set the host photo (or company logo) on one Booking.com property's host profile. Send the image's URL: Repull downloads it and uploads it to Booking.com, replacing the current photo. JPEG or PNG at a public URL, up to 15 MB; Booking.com refuses images that are too small (`422 booking_rejected`, \"image pixel size too small\"). For a file on your machine, get a URL first with `POST /v1/listings/{id}/photos/upload-url`.  `photoUrl` in the answer is Booking.com's own copy, resized by Booking.com.  The same can be done with `photoUrl` on `PUT …/host-profile`, or for many properties with `PUT /v1/channels/booking/host-profile`.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param upload_booking_host_photo_request [UploadBookingHostPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property.
    # @return [BookingHostPhotoResponse]
    def upload_booking_host_photo(id, upload_booking_host_photo_request, opts = {})
      data, _status_code, _headers = upload_booking_host_photo_with_http_info(id, upload_booking_host_photo_request, opts)
      data
    end

    # Upload a Booking.com host photo or company logo
    # Set the host photo (or company logo) on one Booking.com property&#39;s host profile. Send the image&#39;s URL: Repull downloads it and uploads it to Booking.com, replacing the current photo. JPEG or PNG at a public URL, up to 15 MB; Booking.com refuses images that are too small (&#x60;422 booking_rejected&#x60;, \&quot;image pixel size too small\&quot;). For a file on your machine, get a URL first with &#x60;POST /v1/listings/{id}/photos/upload-url&#x60;.  &#x60;photoUrl&#x60; in the answer is Booking.com&#39;s own copy, resized by Booking.com.  The same can be done with &#x60;photoUrl&#x60; on &#x60;PUT …/host-profile&#x60;, or for many properties with &#x60;PUT /v1/channels/booking/host-profile&#x60;.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param upload_booking_host_photo_request [UploadBookingHostPhotoRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one property.
    # @return [Array<(BookingHostPhotoResponse, Integer, Hash)>] BookingHostPhotoResponse data, response status code and response headers
    def upload_booking_host_photo_with_http_info(id, upload_booking_host_photo_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BookingComApi.upload_booking_host_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling BookingComApi.upload_booking_host_photo"
      end
      # verify the required parameter 'upload_booking_host_photo_request' is set
      if @api_client.config.client_side_validation && upload_booking_host_photo_request.nil?
        fail ArgumentError, "Missing the required parameter 'upload_booking_host_photo_request' when calling BookingComApi.upload_booking_host_photo"
      end
      # resource path
      local_var_path = '/v1/channels/booking/properties/{id}/host-profile/photo'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(upload_booking_host_photo_request)

      # return_type
      return_type = opts[:debug_return_type] || 'BookingHostPhotoResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BookingComApi.upload_booking_host_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BookingComApi#upload_booking_host_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
