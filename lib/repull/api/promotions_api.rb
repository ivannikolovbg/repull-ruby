=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class PromotionsApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Add, update or remove a promotion on many listings
    # Applies one promotion to up to 100 listings — `add` it, `remove` the listing's running promotion of that channel and type, or `update` it: with `changes` — the same fields as updating one promotion (`name`, `discountPercent`, `rules`, `confirmShared`) — change each listing's Booking.com promotion of that type (a promotion covering several listings' rooms is changed once and needs `confirmShared: true`); with `blackoutDates: { add, remove }`, set the same Airbnb blackout dates on each listing's top-rated guests or mobile-only discount (30 per calendar year each). Each listing gets its own result with the channel's reason when refused, so one refusal doesn't stop the rest. Returns `403 listing_inactive` before doing anything when any listing is inactive.
    # @param promotion_bulk_request [PromotionBulkRequest] 
    # @param [Hash] opts the optional parameters
    # @return [PromotionBulkResponse]
    def bulk_listing_promotions(promotion_bulk_request, opts = {})
      data, _status_code, _headers = bulk_listing_promotions_with_http_info(promotion_bulk_request, opts)
      data
    end

    # Add, update or remove a promotion on many listings
    # Applies one promotion to up to 100 listings — &#x60;add&#x60; it, &#x60;remove&#x60; the listing&#39;s running promotion of that channel and type, or &#x60;update&#x60; it: with &#x60;changes&#x60; — the same fields as updating one promotion (&#x60;name&#x60;, &#x60;discountPercent&#x60;, &#x60;rules&#x60;, &#x60;confirmShared&#x60;) — change each listing&#39;s Booking.com promotion of that type (a promotion covering several listings&#39; rooms is changed once and needs &#x60;confirmShared: true&#x60;); with &#x60;blackoutDates: { add, remove }&#x60;, set the same Airbnb blackout dates on each listing&#39;s top-rated guests or mobile-only discount (30 per calendar year each). Each listing gets its own result with the channel&#39;s reason when refused, so one refusal doesn&#39;t stop the rest. Returns &#x60;403 listing_inactive&#x60; before doing anything when any listing is inactive.
    # @param promotion_bulk_request [PromotionBulkRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(PromotionBulkResponse, Integer, Hash)>] PromotionBulkResponse data, response status code and response headers
    def bulk_listing_promotions_with_http_info(promotion_bulk_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PromotionsApi.bulk_listing_promotions ...'
      end
      # verify the required parameter 'promotion_bulk_request' is set
      if @api_client.config.client_side_validation && promotion_bulk_request.nil?
        fail ArgumentError, "Missing the required parameter 'promotion_bulk_request' when calling PromotionsApi.bulk_listing_promotions"
      end
      # resource path
      local_var_path = '/v1/listings/promotions/bulk'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(promotion_bulk_request)

      # return_type
      return_type = opts[:debug_return_type] || 'PromotionBulkResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PromotionsApi.bulk_listing_promotions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PromotionsApi#bulk_listing_promotions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Add a promotion to a listing
    # Adds an Airbnb, Booking.com or Expedia promotion. Read `GET /v1/listings/{id}/promotions/catalog` first for the types and fields the listing's channels accept.  **Airbnb:** send `channel` and `type` only (`top_rated_guests`, `mobile`, `new_listing`) — Airbnb sets the discount. **Booking.com:** a listing's promotion covers that listing's room; send `discountPercent` and the rules the type takes, and `hotelId` when the listing is on several properties.  **Expedia:** the promotion is made on the Expedia property the listing is a unit of and covers its rate plans (`ratePlanIds`, default every rate plan). Send `name` (no \"_\"), `discountPercent` (1–75) and `rules.stayWindow`; `early_booker` takes `rules.earlyBookerDays` (31–500), `last_minute` takes `rules.lastMinute` `{\"unit\": \"day\", \"value\": 1–30}` (or `{\"unit\": \"hour\"}` for a same-day deal), a `deal` with `rules.audience: subscribers` is a member-only deal with `rules.memberTiers` (Blue / Silver / Gold + Platinum), and `rules.audience: packages` limits it to package travellers. The answer is the promotion as Expedia reads it back.  A request a channel can't take is refused with `422` and a `promotion_*` code; the message names the channel and the field and says what to do, and `channel` / `field` are set. Booking.com writes return once Booking.com shows the change (it lags its own writes by a few seconds).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param promotion_create_request [PromotionCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [PromotionResponse]
    def create_listing_promotion(id, promotion_create_request, opts = {})
      data, _status_code, _headers = create_listing_promotion_with_http_info(id, promotion_create_request, opts)
      data
    end

    # Add a promotion to a listing
    # Adds an Airbnb, Booking.com or Expedia promotion. Read &#x60;GET /v1/listings/{id}/promotions/catalog&#x60; first for the types and fields the listing&#39;s channels accept.  **Airbnb:** send &#x60;channel&#x60; and &#x60;type&#x60; only (&#x60;top_rated_guests&#x60;, &#x60;mobile&#x60;, &#x60;new_listing&#x60;) — Airbnb sets the discount. **Booking.com:** a listing&#39;s promotion covers that listing&#39;s room; send &#x60;discountPercent&#x60; and the rules the type takes, and &#x60;hotelId&#x60; when the listing is on several properties.  **Expedia:** the promotion is made on the Expedia property the listing is a unit of and covers its rate plans (&#x60;ratePlanIds&#x60;, default every rate plan). Send &#x60;name&#x60; (no \&quot;_\&quot;), &#x60;discountPercent&#x60; (1–75) and &#x60;rules.stayWindow&#x60;; &#x60;early_booker&#x60; takes &#x60;rules.earlyBookerDays&#x60; (31–500), &#x60;last_minute&#x60; takes &#x60;rules.lastMinute&#x60; &#x60;{\&quot;unit\&quot;: \&quot;day\&quot;, \&quot;value\&quot;: 1–30}&#x60; (or &#x60;{\&quot;unit\&quot;: \&quot;hour\&quot;}&#x60; for a same-day deal), a &#x60;deal&#x60; with &#x60;rules.audience: subscribers&#x60; is a member-only deal with &#x60;rules.memberTiers&#x60; (Blue / Silver / Gold + Platinum), and &#x60;rules.audience: packages&#x60; limits it to package travellers. The answer is the promotion as Expedia reads it back.  A request a channel can&#39;t take is refused with &#x60;422&#x60; and a &#x60;promotion_*&#x60; code; the message names the channel and the field and says what to do, and &#x60;channel&#x60; / &#x60;field&#x60; are set. Booking.com writes return once Booking.com shows the change (it lags its own writes by a few seconds).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param promotion_create_request [PromotionCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(PromotionResponse, Integer, Hash)>] PromotionResponse data, response status code and response headers
    def create_listing_promotion_with_http_info(id, promotion_create_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PromotionsApi.create_listing_promotion ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PromotionsApi.create_listing_promotion"
      end
      # verify the required parameter 'promotion_create_request' is set
      if @api_client.config.client_side_validation && promotion_create_request.nil?
        fail ArgumentError, "Missing the required parameter 'promotion_create_request' when calling PromotionsApi.create_listing_promotion"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/promotions'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(promotion_create_request)

      # return_type
      return_type = opts[:debug_return_type] || 'PromotionResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PromotionsApi.create_listing_promotion",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PromotionsApi#create_listing_promotion\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Remove a promotion from a listing
    # Airbnb: ends the listing's enrolment. Airbnb disables the promotion rather than deleting it: it keeps its id and blackout dates, lists with `GET …/promotions?status=disabled`, and adding the same type again turns the same promotion (same `id`) back on. Booking.com: takes the listing's room off the promotion — it keeps running for any other rooms it covers, and is deactivated when none are left. Expedia: pauses the promotion — Expedia has no delete; it lists with `status: inactive` and `PATCH {\"active\": true}` resumes it. Airbnb Custom promotions can only be ended in Airbnb.  A request a channel can't take is refused with `422` and a `promotion_*` code; the message names the channel and the field and says what to do, and `channel` / `field` are set. Booking.com writes return once Booking.com shows the change (it lags its own writes by a few seconds).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param promotion_id [String] Promotion ID (from the list). A string: Expedia member-only deals with tiers have UUID ids.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel &#x60;expedia&#x60;: the id is an Expedia promotion id; go straight to Expedia. Optional — an id no other channel knows is looked up on Expedia when the listing is on Expedia.
    # @return [PromotionDeleteResponse]
    def delete_listing_promotion(id, promotion_id, opts = {})
      data, _status_code, _headers = delete_listing_promotion_with_http_info(id, promotion_id, opts)
      data
    end

    # Remove a promotion from a listing
    # Airbnb: ends the listing&#39;s enrolment. Airbnb disables the promotion rather than deleting it: it keeps its id and blackout dates, lists with &#x60;GET …/promotions?status&#x3D;disabled&#x60;, and adding the same type again turns the same promotion (same &#x60;id&#x60;) back on. Booking.com: takes the listing&#39;s room off the promotion — it keeps running for any other rooms it covers, and is deactivated when none are left. Expedia: pauses the promotion — Expedia has no delete; it lists with &#x60;status: inactive&#x60; and &#x60;PATCH {\&quot;active\&quot;: true}&#x60; resumes it. Airbnb Custom promotions can only be ended in Airbnb.  A request a channel can&#39;t take is refused with &#x60;422&#x60; and a &#x60;promotion_*&#x60; code; the message names the channel and the field and says what to do, and &#x60;channel&#x60; / &#x60;field&#x60; are set. Booking.com writes return once Booking.com shows the change (it lags its own writes by a few seconds).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param promotion_id [String] Promotion ID (from the list). A string: Expedia member-only deals with tiers have UUID ids.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel &#x60;expedia&#x60;: the id is an Expedia promotion id; go straight to Expedia. Optional — an id no other channel knows is looked up on Expedia when the listing is on Expedia.
    # @return [Array<(PromotionDeleteResponse, Integer, Hash)>] PromotionDeleteResponse data, response status code and response headers
    def delete_listing_promotion_with_http_info(id, promotion_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PromotionsApi.delete_listing_promotion ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PromotionsApi.delete_listing_promotion"
      end
      # verify the required parameter 'promotion_id' is set
      if @api_client.config.client_side_validation && promotion_id.nil?
        fail ArgumentError, "Missing the required parameter 'promotion_id' when calling PromotionsApi.delete_listing_promotion"
      end
      allowable_values = ["expedia"]
      if @api_client.config.client_side_validation && opts[:'channel'] && !allowable_values.include?(opts[:'channel'])
        fail ArgumentError, "invalid value for \"channel\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/promotions/{promotionId}'.sub('{id}', CGI.escape(id.to_s)).sub('{promotionId}', CGI.escape(promotion_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'channel'] = opts[:'channel'] if !opts[:'channel'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'PromotionDeleteResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PromotionsApi.delete_listing_promotion",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PromotionsApi#delete_listing_promotion\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get one promotion
    # One promotion on the listing. An Expedia promotion is read live from Expedia (add `?channel=expedia` to skip the other channels).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param promotion_id [String] Promotion ID (from the list). A string: Expedia member-only deals with tiers have UUID ids.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel &#x60;expedia&#x60;: the id is an Expedia promotion id; go straight to Expedia. Optional — an id no other channel knows is looked up on Expedia when the listing is on Expedia.
    # @return [PromotionResponse]
    def get_listing_promotion(id, promotion_id, opts = {})
      data, _status_code, _headers = get_listing_promotion_with_http_info(id, promotion_id, opts)
      data
    end

    # Get one promotion
    # One promotion on the listing. An Expedia promotion is read live from Expedia (add &#x60;?channel&#x3D;expedia&#x60; to skip the other channels).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param promotion_id [String] Promotion ID (from the list). A string: Expedia member-only deals with tiers have UUID ids.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel &#x60;expedia&#x60;: the id is an Expedia promotion id; go straight to Expedia. Optional — an id no other channel knows is looked up on Expedia when the listing is on Expedia.
    # @return [Array<(PromotionResponse, Integer, Hash)>] PromotionResponse data, response status code and response headers
    def get_listing_promotion_with_http_info(id, promotion_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PromotionsApi.get_listing_promotion ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PromotionsApi.get_listing_promotion"
      end
      # verify the required parameter 'promotion_id' is set
      if @api_client.config.client_side_validation && promotion_id.nil?
        fail ArgumentError, "Missing the required parameter 'promotion_id' when calling PromotionsApi.get_listing_promotion"
      end
      allowable_values = ["expedia"]
      if @api_client.config.client_side_validation && opts[:'channel'] && !allowable_values.include?(opts[:'channel'])
        fail ArgumentError, "invalid value for \"channel\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/promotions/{promotionId}'.sub('{id}', CGI.escape(id.to_s)).sub('{promotionId}', CGI.escape(promotion_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'channel'] = opts[:'channel'] if !opts[:'channel'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'PromotionResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PromotionsApi.get_listing_promotion",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PromotionsApi#get_listing_promotion\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Promotion types a listing can use
    # Per channel: whether the listing is connected, and each promotion type with a short description for hosts, whether it is new, whether it is available to this listing (and why not), and every field — supported or not — with its limits and any value the channel fixes. Booking.com's types and limits come from the property itself; seasonal campaigns appear while Booking.com runs them.  Airbnb asks partners to show newly available discounts with a “New” badge and to grey out fields a discount does not support rather than hide them; `isNew` and `fields` carry what that needs.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [PromotionCatalogResponse]
    def get_listing_promotion_catalog(id, opts = {})
      data, _status_code, _headers = get_listing_promotion_catalog_with_http_info(id, opts)
      data
    end

    # Promotion types a listing can use
    # Per channel: whether the listing is connected, and each promotion type with a short description for hosts, whether it is new, whether it is available to this listing (and why not), and every field — supported or not — with its limits and any value the channel fixes. Booking.com&#39;s types and limits come from the property itself; seasonal campaigns appear while Booking.com runs them.  Airbnb asks partners to show newly available discounts with a “New” badge and to grey out fields a discount does not support rather than hide them; &#x60;isNew&#x60; and &#x60;fields&#x60; carry what that needs.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [Array<(PromotionCatalogResponse, Integer, Hash)>] PromotionCatalogResponse data, response status code and response headers
    def get_listing_promotion_catalog_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PromotionsApi.get_listing_promotion_catalog ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PromotionsApi.get_listing_promotion_catalog"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/promotions/catalog'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'PromotionCatalogResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PromotionsApi.get_listing_promotion_catalog",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PromotionsApi#get_listing_promotion_catalog\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List a listing's promotions
    # Airbnb, Booking.com and Expedia promotions on the listing, in one model. Includes Airbnb promotions running or available (the new listing promotion shows as `eligible` when the listing qualifies), Airbnb Custom promotions (read-only — they override your prices on Airbnb), and Booking.com promotions covering the listing's room, including deactivated ones. Expedia promotions are those of the Expedia property the listing is a unit of — basic, early booking, last-minute, same-day, mobile, member-only (with its tiers in `rules.memberTiers`), package and international deals, paused ones included — read live from Expedia. Airbnb promotions you removed are disabled, not deleted: list them with `status=disabled`. Each Airbnb promotion's `usage.lastAppliedAt` / `lastAppliedAmount` come from the latest booking that names it, and the top-rated guests and mobile-only discounts carry `blackoutDates` and `blackoutQuota`.  Pass `refresh=true` to re-read the channels first; otherwise the stored copy is returned (kept current by Airbnb's notifications and a sync every 30 minutes).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :refresh Re-read Airbnb and Booking.com before answering (Expedia is always read live).
    # @option opts [String] :status &#x60;enabled&#x60; (default): every promotion except Airbnb promotions you disabled (Booking.com deactivated ones are listed as before, with &#x60;status: inactive&#x60;). &#x60;disabled&#x60;: only the switched-off ones — Airbnb promotions a &#x60;DELETE&#x60; disabled (read from Airbnb, including ones disabled before Repull saw them), and deactivated Booking.com promotions. &#x60;all&#x60;: both.
    # @return [PromotionListResponse]
    def list_listing_promotions(id, opts = {})
      data, _status_code, _headers = list_listing_promotions_with_http_info(id, opts)
      data
    end

    # List a listing&#39;s promotions
    # Airbnb, Booking.com and Expedia promotions on the listing, in one model. Includes Airbnb promotions running or available (the new listing promotion shows as &#x60;eligible&#x60; when the listing qualifies), Airbnb Custom promotions (read-only — they override your prices on Airbnb), and Booking.com promotions covering the listing&#39;s room, including deactivated ones. Expedia promotions are those of the Expedia property the listing is a unit of — basic, early booking, last-minute, same-day, mobile, member-only (with its tiers in &#x60;rules.memberTiers&#x60;), package and international deals, paused ones included — read live from Expedia. Airbnb promotions you removed are disabled, not deleted: list them with &#x60;status&#x3D;disabled&#x60;. Each Airbnb promotion&#39;s &#x60;usage.lastAppliedAt&#x60; / &#x60;lastAppliedAmount&#x60; come from the latest booking that names it, and the top-rated guests and mobile-only discounts carry &#x60;blackoutDates&#x60; and &#x60;blackoutQuota&#x60;.  Pass &#x60;refresh&#x3D;true&#x60; to re-read the channels first; otherwise the stored copy is returned (kept current by Airbnb&#39;s notifications and a sync every 30 minutes).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :refresh Re-read Airbnb and Booking.com before answering (Expedia is always read live).
    # @option opts [String] :status &#x60;enabled&#x60; (default): every promotion except Airbnb promotions you disabled (Booking.com deactivated ones are listed as before, with &#x60;status: inactive&#x60;). &#x60;disabled&#x60;: only the switched-off ones — Airbnb promotions a &#x60;DELETE&#x60; disabled (read from Airbnb, including ones disabled before Repull saw them), and deactivated Booking.com promotions. &#x60;all&#x60;: both.
    # @return [Array<(PromotionListResponse, Integer, Hash)>] PromotionListResponse data, response status code and response headers
    def list_listing_promotions_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PromotionsApi.list_listing_promotions ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PromotionsApi.list_listing_promotions"
      end
      allowable_values = ["enabled", "disabled", "all"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/promotions'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'refresh'] = opts[:'refresh'] if !opts[:'refresh'].nil?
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
      return_type = opts[:debug_return_type] || 'PromotionListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PromotionsApi.list_listing_promotions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PromotionsApi#list_listing_promotions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Re-read a listing's promotions now
    # Reads the listing's promotions from Airbnb and Booking.com and returns them. Booking.com promotions belong to the property, so the property's other listings are refreshed too. `errors` lists any channel that could not be read.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [PromotionRefreshResponse]
    def refresh_listing_promotions(id, opts = {})
      data, _status_code, _headers = refresh_listing_promotions_with_http_info(id, opts)
      data
    end

    # Re-read a listing&#39;s promotions now
    # Reads the listing&#39;s promotions from Airbnb and Booking.com and returns them. Booking.com promotions belong to the property, so the property&#39;s other listings are refreshed too. &#x60;errors&#x60; lists any channel that could not be read.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [Array<(PromotionRefreshResponse, Integer, Hash)>] PromotionRefreshResponse data, response status code and response headers
    def refresh_listing_promotions_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PromotionsApi.refresh_listing_promotions ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PromotionsApi.refresh_listing_promotions"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/promotions/refresh'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'PromotionRefreshResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PromotionsApi.refresh_listing_promotions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PromotionsApi#refresh_listing_promotions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Change a promotion
    # Booking.com and Expedia promotions, and blackout dates on Airbnb discounts. **Airbnb blackout dates:** on the top-rated guests and mobile-only discounts, send `blackoutDates: { add: [...], remove: [...] }` (YYYY-MM-DD) alone. Airbnb allows 30 blackout dates per discount, listing and calendar year (no rollover; a removed date frees its place); dates must be from today and at most 2 years ahead; dates that already have bookings are fine. The answer is the promotion read back from Airbnb, with `blackoutDates` and `blackoutQuota` per year. Over the quota: `422 promotion_blackout_quota_exceeded` with `remaining` per year, and nothing is changed; a past date: `422 promotion_blackout_date_in_past`; over 2 years ahead: `422 promotion_blackout_date_too_far`. Airbnb Custom promotions are refused with `422 promotion_channel_managed`. Other Airbnb promotions have nothing to change.  **Booking.com:** `rules`, when sent, replaces the promotion's rules whole. A promotion that also covers other listings' rooms changes for them too, so it needs `confirmShared: true` (otherwise `409 promotion_shared_promotion`). Promotions that come from the listing's weekly or monthly discount are changed in its pricing settings.  **Expedia:** send only what changes — `name`, `discountPercent`, `rules` (`stayWindow`, `bookingWindow`, `earlyBookerDays`, `lastMinute`, `minNights`, `maxNights`, `memberTiers`) or `ratePlanIds` — and/or `active: false` to pause it (how Expedia ends a promotion) or `active: true` to resume it. Everything not sent keeps its value; a paused promotion stays paused after an edit. Expedia contracted deals and international deals are read-only (`editable: false`).  A request a channel can't take is refused with `422` and a `promotion_*` code; the message names the channel and the field and says what to do, and `channel` / `field` are set. Booking.com writes return once Booking.com shows the change (it lags its own writes by a few seconds).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param promotion_id [String] Promotion ID (from the list). A string: Expedia member-only deals with tiers have UUID ids.
    # @param promotion_update_request [PromotionUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel &#x60;expedia&#x60;: the id is an Expedia promotion id; go straight to Expedia. Optional — an id no other channel knows is looked up on Expedia when the listing is on Expedia.
    # @return [PromotionResponse]
    def update_listing_promotion(id, promotion_id, promotion_update_request, opts = {})
      data, _status_code, _headers = update_listing_promotion_with_http_info(id, promotion_id, promotion_update_request, opts)
      data
    end

    # Change a promotion
    # Booking.com and Expedia promotions, and blackout dates on Airbnb discounts. **Airbnb blackout dates:** on the top-rated guests and mobile-only discounts, send &#x60;blackoutDates: { add: [...], remove: [...] }&#x60; (YYYY-MM-DD) alone. Airbnb allows 30 blackout dates per discount, listing and calendar year (no rollover; a removed date frees its place); dates must be from today and at most 2 years ahead; dates that already have bookings are fine. The answer is the promotion read back from Airbnb, with &#x60;blackoutDates&#x60; and &#x60;blackoutQuota&#x60; per year. Over the quota: &#x60;422 promotion_blackout_quota_exceeded&#x60; with &#x60;remaining&#x60; per year, and nothing is changed; a past date: &#x60;422 promotion_blackout_date_in_past&#x60;; over 2 years ahead: &#x60;422 promotion_blackout_date_too_far&#x60;. Airbnb Custom promotions are refused with &#x60;422 promotion_channel_managed&#x60;. Other Airbnb promotions have nothing to change.  **Booking.com:** &#x60;rules&#x60;, when sent, replaces the promotion&#39;s rules whole. A promotion that also covers other listings&#39; rooms changes for them too, so it needs &#x60;confirmShared: true&#x60; (otherwise &#x60;409 promotion_shared_promotion&#x60;). Promotions that come from the listing&#39;s weekly or monthly discount are changed in its pricing settings.  **Expedia:** send only what changes — &#x60;name&#x60;, &#x60;discountPercent&#x60;, &#x60;rules&#x60; (&#x60;stayWindow&#x60;, &#x60;bookingWindow&#x60;, &#x60;earlyBookerDays&#x60;, &#x60;lastMinute&#x60;, &#x60;minNights&#x60;, &#x60;maxNights&#x60;, &#x60;memberTiers&#x60;) or &#x60;ratePlanIds&#x60; — and/or &#x60;active: false&#x60; to pause it (how Expedia ends a promotion) or &#x60;active: true&#x60; to resume it. Everything not sent keeps its value; a paused promotion stays paused after an edit. Expedia contracted deals and international deals are read-only (&#x60;editable: false&#x60;).  A request a channel can&#39;t take is refused with &#x60;422&#x60; and a &#x60;promotion_*&#x60; code; the message names the channel and the field and says what to do, and &#x60;channel&#x60; / &#x60;field&#x60; are set. Booking.com writes return once Booking.com shows the change (it lags its own writes by a few seconds).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param promotion_id [String] Promotion ID (from the list). A string: Expedia member-only deals with tiers have UUID ids.
    # @param promotion_update_request [PromotionUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel &#x60;expedia&#x60;: the id is an Expedia promotion id; go straight to Expedia. Optional — an id no other channel knows is looked up on Expedia when the listing is on Expedia.
    # @return [Array<(PromotionResponse, Integer, Hash)>] PromotionResponse data, response status code and response headers
    def update_listing_promotion_with_http_info(id, promotion_id, promotion_update_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PromotionsApi.update_listing_promotion ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PromotionsApi.update_listing_promotion"
      end
      # verify the required parameter 'promotion_id' is set
      if @api_client.config.client_side_validation && promotion_id.nil?
        fail ArgumentError, "Missing the required parameter 'promotion_id' when calling PromotionsApi.update_listing_promotion"
      end
      # verify the required parameter 'promotion_update_request' is set
      if @api_client.config.client_side_validation && promotion_update_request.nil?
        fail ArgumentError, "Missing the required parameter 'promotion_update_request' when calling PromotionsApi.update_listing_promotion"
      end
      allowable_values = ["expedia"]
      if @api_client.config.client_side_validation && opts[:'channel'] && !allowable_values.include?(opts[:'channel'])
        fail ArgumentError, "invalid value for \"channel\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/promotions/{promotionId}'.sub('{id}', CGI.escape(id.to_s)).sub('{promotionId}', CGI.escape(promotion_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'channel'] = opts[:'channel'] if !opts[:'channel'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(promotion_update_request)

      # return_type
      return_type = opts[:debug_return_type] || 'PromotionResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PromotionsApi.update_listing_promotion",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PromotionsApi#update_listing_promotion\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
