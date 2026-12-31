=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class RatePlansApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Create a rate plan
    # Creates a rate plan on the listing's Booking.com property or Expedia room type. Read `GET /v1/listings/{id}/rate-plans/catalog` first.  **Booking.com:** `type: standalone` or `derived`. A derived plan follows its parent's price with `adjustPercent` (-10 = 10% cheaper) and, by default, its restrictions and closed dates; it can't derive from another derived plan. Set `mealPlan` and `cancellationPolicy` (a property holds at most 7 cancellation policies). The plan is linked to the rooms of `listingIds` (default: this listing) and is sold there right away. The calendar keeps pricing the plan it already priced: a new plan never takes over the listing calendar.  **Expedia:** a standalone plan takes the fields of `POST /v1/channels/expedia/listings/{id}/rates` (`name`, `baseRate`, …). A derived plan takes the Booking.com shape — `type: derived`, `derived: { parentRatePlanId, adjustPercent, kind }` — and Partner Central makes it as a linked child of the parent (a standalone plan of the listing's room type): `kind: non_refundable` (sold to every traveler, non-refundable; `cancellationPolicy: \"non_refundable\"` alone means this kind) or `kind: package` (sold only in Expedia packages, under the parent's policy). It is priced at a percent off the parent (`adjustPercent` below 0, within Partner Central's limits for the property; there is no fixed-amount derived plan) and always follows the parent's rate, restrictions and closed dates. Partner Central names it after its parent (`name` is not applied; rename it with PATCH). **One discount per kind and room type:** a discount different from the one the room type's other plans of that kind use changes them too — send `confirm: true` (they are listed in `alsoChanged`), otherwise `422 confirmation_required`. Anything Partner Central can't do (a price above the parent, a fixed amount, unlinked restrictions, another cancellation policy, meal plans, other listings) is `422 invalid_params` naming the field; an ineligible parent is `422 parent_not_found`; a `non_refundable` plan on a room type with no refundable standalone plan is `422 no_refundable_parent`. Where Partner Central doesn't offer linked plans on the property right now (it answers with its own error), a derived create is `422 derived_not_available` and the catalog says `capabilities.derived: false` with `derived.reason`; set the plan up in Partner Central or try again later. When Partner Central can't say which plans are derived, `GET …/rate-plans` says so in `linkErrors` and `warnings`.  Refusals: `409 rate_plan_name_taken`, `422 rate_plan_limit` (200 active plans), `422 cancellation_policy_limit`, `422 parent_not_found`, `422 parent_is_derived`, `422 listings_not_same_property`, `422 not_available_on_extranet`, `422 rate_plans_not_supported` (Airbnb, Vrbo). `502 rate_plan_partial`: the plan was created but a room link failed — the plan is in `ratePlan`.
    # @param id [Integer] Listing ID
    # @param rate_plan_create_request [RatePlanCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [RatePlanResponse]
    def create_listing_rate_plan(id, rate_plan_create_request, opts = {})
      data, _status_code, _headers = create_listing_rate_plan_with_http_info(id, rate_plan_create_request, opts)
      data
    end

    # Create a rate plan
    # Creates a rate plan on the listing&#39;s Booking.com property or Expedia room type. Read &#x60;GET /v1/listings/{id}/rate-plans/catalog&#x60; first.  **Booking.com:** &#x60;type: standalone&#x60; or &#x60;derived&#x60;. A derived plan follows its parent&#39;s price with &#x60;adjustPercent&#x60; (-10 &#x3D; 10% cheaper) and, by default, its restrictions and closed dates; it can&#39;t derive from another derived plan. Set &#x60;mealPlan&#x60; and &#x60;cancellationPolicy&#x60; (a property holds at most 7 cancellation policies). The plan is linked to the rooms of &#x60;listingIds&#x60; (default: this listing) and is sold there right away. The calendar keeps pricing the plan it already priced: a new plan never takes over the listing calendar.  **Expedia:** a standalone plan takes the fields of &#x60;POST /v1/channels/expedia/listings/{id}/rates&#x60; (&#x60;name&#x60;, &#x60;baseRate&#x60;, …). A derived plan takes the Booking.com shape — &#x60;type: derived&#x60;, &#x60;derived: { parentRatePlanId, adjustPercent, kind }&#x60; — and Partner Central makes it as a linked child of the parent (a standalone plan of the listing&#39;s room type): &#x60;kind: non_refundable&#x60; (sold to every traveler, non-refundable; &#x60;cancellationPolicy: \&quot;non_refundable\&quot;&#x60; alone means this kind) or &#x60;kind: package&#x60; (sold only in Expedia packages, under the parent&#39;s policy). It is priced at a percent off the parent (&#x60;adjustPercent&#x60; below 0, within Partner Central&#39;s limits for the property; there is no fixed-amount derived plan) and always follows the parent&#39;s rate, restrictions and closed dates. Partner Central names it after its parent (&#x60;name&#x60; is not applied; rename it with PATCH). **One discount per kind and room type:** a discount different from the one the room type&#39;s other plans of that kind use changes them too — send &#x60;confirm: true&#x60; (they are listed in &#x60;alsoChanged&#x60;), otherwise &#x60;422 confirmation_required&#x60;. Anything Partner Central can&#39;t do (a price above the parent, a fixed amount, unlinked restrictions, another cancellation policy, meal plans, other listings) is &#x60;422 invalid_params&#x60; naming the field; an ineligible parent is &#x60;422 parent_not_found&#x60;; a &#x60;non_refundable&#x60; plan on a room type with no refundable standalone plan is &#x60;422 no_refundable_parent&#x60;. Where Partner Central doesn&#39;t offer linked plans on the property right now (it answers with its own error), a derived create is &#x60;422 derived_not_available&#x60; and the catalog says &#x60;capabilities.derived: false&#x60; with &#x60;derived.reason&#x60;; set the plan up in Partner Central or try again later. When Partner Central can&#39;t say which plans are derived, &#x60;GET …/rate-plans&#x60; says so in &#x60;linkErrors&#x60; and &#x60;warnings&#x60;.  Refusals: &#x60;409 rate_plan_name_taken&#x60;, &#x60;422 rate_plan_limit&#x60; (200 active plans), &#x60;422 cancellation_policy_limit&#x60;, &#x60;422 parent_not_found&#x60;, &#x60;422 parent_is_derived&#x60;, &#x60;422 listings_not_same_property&#x60;, &#x60;422 not_available_on_extranet&#x60;, &#x60;422 rate_plans_not_supported&#x60; (Airbnb, Vrbo). &#x60;502 rate_plan_partial&#x60;: the plan was created but a room link failed — the plan is in &#x60;ratePlan&#x60;.
    # @param id [Integer] Listing ID
    # @param rate_plan_create_request [RatePlanCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(RatePlanResponse, Integer, Hash)>] RatePlanResponse data, response status code and response headers
    def create_listing_rate_plan_with_http_info(id, rate_plan_create_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: RatePlansApi.create_listing_rate_plan ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling RatePlansApi.create_listing_rate_plan"
      end
      # verify the required parameter 'rate_plan_create_request' is set
      if @api_client.config.client_side_validation && rate_plan_create_request.nil?
        fail ArgumentError, "Missing the required parameter 'rate_plan_create_request' when calling RatePlansApi.create_listing_rate_plan"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/rate-plans'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(rate_plan_create_request)

      # return_type
      return_type = opts[:debug_return_type] || 'RatePlanResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"RatePlansApi.create_listing_rate_plan",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: RatePlansApi#create_listing_rate_plan\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Deactivate a rate plan
    # Deactivates the plan: the channel stops selling it and keeps it, inactive (list it with `status=inactive`; reactivate with `PATCH {\"active\": true}`). Returns the plan with `active: false`.  Refused with `409 rate_plan_has_reservations` while upcoming bookings (not yet checked out) were made on the plan — they are listed in `reservations` — and with `409 calendar_plan_protected` for the plan the listing calendar prices.
    # @param id [Integer] Listing ID
    # @param rate_plan_id [String] The plan&#39;s &#x60;id&#x60;, e.g. &#x60;booking:70596571&#x60; or &#x60;expedia:123&#x60;. A bare number works when the listing is on only one of the two channels.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id Booking.com property (Hotel ID), when the listing is on several.
    # @return [RatePlanResponse]
    def deactivate_listing_rate_plan(id, rate_plan_id, opts = {})
      data, _status_code, _headers = deactivate_listing_rate_plan_with_http_info(id, rate_plan_id, opts)
      data
    end

    # Deactivate a rate plan
    # Deactivates the plan: the channel stops selling it and keeps it, inactive (list it with &#x60;status&#x3D;inactive&#x60;; reactivate with &#x60;PATCH {\&quot;active\&quot;: true}&#x60;). Returns the plan with &#x60;active: false&#x60;.  Refused with &#x60;409 rate_plan_has_reservations&#x60; while upcoming bookings (not yet checked out) were made on the plan — they are listed in &#x60;reservations&#x60; — and with &#x60;409 calendar_plan_protected&#x60; for the plan the listing calendar prices.
    # @param id [Integer] Listing ID
    # @param rate_plan_id [String] The plan&#39;s &#x60;id&#x60;, e.g. &#x60;booking:70596571&#x60; or &#x60;expedia:123&#x60;. A bare number works when the listing is on only one of the two channels.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id Booking.com property (Hotel ID), when the listing is on several.
    # @return [Array<(RatePlanResponse, Integer, Hash)>] RatePlanResponse data, response status code and response headers
    def deactivate_listing_rate_plan_with_http_info(id, rate_plan_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: RatePlansApi.deactivate_listing_rate_plan ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling RatePlansApi.deactivate_listing_rate_plan"
      end
      # verify the required parameter 'rate_plan_id' is set
      if @api_client.config.client_side_validation && rate_plan_id.nil?
        fail ArgumentError, "Missing the required parameter 'rate_plan_id' when calling RatePlansApi.deactivate_listing_rate_plan"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/rate-plans/{ratePlanId}'.sub('{id}', CGI.escape(id.to_s)).sub('{ratePlanId}', CGI.escape(rate_plan_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'propertyId'] = opts[:'property_id'] if !opts[:'property_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'RatePlanResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"RatePlansApi.deactivate_listing_rate_plan",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: RatePlansApi#deactivate_listing_rate_plan\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a rate plan
    # One rate plan of the listing, read live from the channel.
    # @param id [Integer] Listing ID
    # @param rate_plan_id [String] The plan&#39;s &#x60;id&#x60;, e.g. &#x60;booking:70596571&#x60; or &#x60;expedia:123&#x60;. A bare number works when the listing is on only one of the two channels.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id Booking.com property (Hotel ID), when the listing is on several.
    # @return [RatePlanResponse]
    def get_listing_rate_plan(id, rate_plan_id, opts = {})
      data, _status_code, _headers = get_listing_rate_plan_with_http_info(id, rate_plan_id, opts)
      data
    end

    # Get a rate plan
    # One rate plan of the listing, read live from the channel.
    # @param id [Integer] Listing ID
    # @param rate_plan_id [String] The plan&#39;s &#x60;id&#x60;, e.g. &#x60;booking:70596571&#x60; or &#x60;expedia:123&#x60;. A bare number works when the listing is on only one of the two channels.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id Booking.com property (Hotel ID), when the listing is on several.
    # @return [Array<(RatePlanResponse, Integer, Hash)>] RatePlanResponse data, response status code and response headers
    def get_listing_rate_plan_with_http_info(id, rate_plan_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: RatePlansApi.get_listing_rate_plan ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling RatePlansApi.get_listing_rate_plan"
      end
      # verify the required parameter 'rate_plan_id' is set
      if @api_client.config.client_side_validation && rate_plan_id.nil?
        fail ArgumentError, "Missing the required parameter 'rate_plan_id' when calling RatePlansApi.get_listing_rate_plan"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/rate-plans/{ratePlanId}'.sub('{id}', CGI.escape(id.to_s)).sub('{ratePlanId}', CGI.escape(rate_plan_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'propertyId'] = opts[:'property_id'] if !opts[:'property_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'RatePlanResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"RatePlansApi.get_listing_rate_plan",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: RatePlansApi#get_listing_rate_plan\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Rate plan catalog
    # Per channel the listing is on (Booking.com, Expedia): what can be created, the meal plans and cancellation policies a plan can take (`onProperty`: the Booking.com property already holds that policy), the limits (200 active rate plans and 7 cancellation policies per Booking.com property) and the calendar plan.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id Booking.com property (Hotel ID), when the listing is on several.
    # @return [RatePlanCatalogResponse]
    def get_listing_rate_plan_catalog(id, opts = {})
      data, _status_code, _headers = get_listing_rate_plan_catalog_with_http_info(id, opts)
      data
    end

    # Rate plan catalog
    # Per channel the listing is on (Booking.com, Expedia): what can be created, the meal plans and cancellation policies a plan can take (&#x60;onProperty&#x60;: the Booking.com property already holds that policy), the limits (200 active rate plans and 7 cancellation policies per Booking.com property) and the calendar plan.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id Booking.com property (Hotel ID), when the listing is on several.
    # @return [Array<(RatePlanCatalogResponse, Integer, Hash)>] RatePlanCatalogResponse data, response status code and response headers
    def get_listing_rate_plan_catalog_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: RatePlansApi.get_listing_rate_plan_catalog ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling RatePlansApi.get_listing_rate_plan_catalog"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/rate-plans/catalog'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'propertyId'] = opts[:'property_id'] if !opts[:'property_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'RatePlanCatalogResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"RatePlansApi.get_listing_rate_plan_catalog",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: RatePlansApi#get_listing_rate_plan_catalog\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List a listing's rate plans
    # The Booking.com and Expedia rate plans of the listing, in one model. A Booking.com plan belongs to the property (`scope: property`) and is sold on the rooms in `rooms`; `isCalendarPlan` marks the plan the listing calendar prices. Derived plans follow their parent's price; standalone plans other than the calendar plan are priced with `PUT /v1/channels/booking/availability` (`rateId` = `channelRatePlanId`).  The id (`booking:70596571`) is the value reservations carry in `financials.ratePlan.id`.  Airbnb and Vrbo have no rate plans: `channel=airbnb` or `channel=vrbo` is `422 rate_plans_not_supported`.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel Only this channel&#39;s plans. Default: every channel the listing is on.
    # @option opts [String] :status &#x60;active&#x60; (default), &#x60;inactive&#x60; (deactivated) or &#x60;all&#x60;. (default to 'active')
    # @option opts [String] :property_id Booking.com property (Hotel ID). Needed only when the listing has a room on several Booking.com properties.
    # @return [RatePlanListResponse]
    def list_listing_rate_plans(id, opts = {})
      data, _status_code, _headers = list_listing_rate_plans_with_http_info(id, opts)
      data
    end

    # List a listing&#39;s rate plans
    # The Booking.com and Expedia rate plans of the listing, in one model. A Booking.com plan belongs to the property (&#x60;scope: property&#x60;) and is sold on the rooms in &#x60;rooms&#x60;; &#x60;isCalendarPlan&#x60; marks the plan the listing calendar prices. Derived plans follow their parent&#39;s price; standalone plans other than the calendar plan are priced with &#x60;PUT /v1/channels/booking/availability&#x60; (&#x60;rateId&#x60; &#x3D; &#x60;channelRatePlanId&#x60;).  The id (&#x60;booking:70596571&#x60;) is the value reservations carry in &#x60;financials.ratePlan.id&#x60;.  Airbnb and Vrbo have no rate plans: &#x60;channel&#x3D;airbnb&#x60; or &#x60;channel&#x3D;vrbo&#x60; is &#x60;422 rate_plans_not_supported&#x60;.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel Only this channel&#39;s plans. Default: every channel the listing is on.
    # @option opts [String] :status &#x60;active&#x60; (default), &#x60;inactive&#x60; (deactivated) or &#x60;all&#x60;. (default to 'active')
    # @option opts [String] :property_id Booking.com property (Hotel ID). Needed only when the listing has a room on several Booking.com properties.
    # @return [Array<(RatePlanListResponse, Integer, Hash)>] RatePlanListResponse data, response status code and response headers
    def list_listing_rate_plans_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: RatePlansApi.list_listing_rate_plans ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling RatePlansApi.list_listing_rate_plans"
      end
      allowable_values = ["booking", "expedia"]
      if @api_client.config.client_side_validation && opts[:'channel'] && !allowable_values.include?(opts[:'channel'])
        fail ArgumentError, "invalid value for \"channel\", must be one of #{allowable_values}"
      end
      allowable_values = ["active", "inactive", "all"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/rate-plans'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'channel'] = opts[:'channel'] if !opts[:'channel'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'propertyId'] = opts[:'property_id'] if !opts[:'property_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'RatePlanListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"RatePlansApi.list_listing_rate_plans",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: RatePlansApi#list_listing_rate_plans\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update a rate plan
    # Changes what you send. **Booking.com:** `name`; `derived` (merged into the current settings; a standalone plan other than the calendar plan becomes derived with `parentRatePlanId` and `adjustPercent`); `mealPlan` and `cancellationPolicy` (applied on every room the plan is sold on); `listingIds` (the full set of linked listings: new ones are linked, missing ones unlinked); `active` (`false` deactivates like DELETE, `true` reactivates and links the plan to its rooms again); `pricingType` (`standard`, `rlo`, `obp`, `los`, with `maxOccupancy` for `rlo`) on every room the plan is sold on.  **Changing the pricing type removes the plan's prices on Booking.com.** Booking.com deletes the existing prices of each room-rate whose pricing type changes. Send `\"confirm\": true` to go ahead; without it the request is refused with `422 confirmation_required` and nothing is sent. The answer's `pricingTypeChange` says which rooms changed and `pricesRemoved`; send the prices again afterwards (`PUT /v1/availability/{propertyId}`). `rlo` is one price with occupancy offsets (Booking.com sets it with the room-rate's max occupancy — the room's max adults unless you send `maxOccupancy`); `obp` and `los` work only where Booking.com has enabled them for the property (otherwise `422 booking_rejected` with Booking.com's reason). Sending the type a room already has changes nothing.  The calendar plan can't be made derived, unlinked from its room or deactivated: `409 calendar_plan_protected`.  **Occupancy rules (Booking.com):** `occupancyRules: { leadingOccupancy, occupancies: [{ persons, additional | percentage, round? }] }`, sent on its own, sets the prices for fewer guests (derived pricing) — the write `PUT /v1/channels/booking/availability` with `type: \"derived-pricing\"` makes. The list replaces the rate plan's rules; `leadingOccupancy` must be the rate plan's `maxPersons`. The answer has `applied` (`verified` when read back) and the rules Booking.com holds.  **Expedia:** the fields of `PUT /v1/channels/expedia/listings/{id}/rates/{ratePlanId}`, and `active`. On a derived plan, `derived: { adjustPercent }` sent on its own (with `confirm` at most) changes its discount; Partner Central keeps one discount per kind and room type, so while other plans of that kind use the old one it needs `confirm: true` (they move too and are listed in `alsoChanged`). A derived plan can't change parent or kind, and a standalone plan can't become derived (`422`): create a new derived plan instead.
    # @param id [Integer] Listing ID
    # @param rate_plan_id [String] The plan&#39;s &#x60;id&#x60;, e.g. &#x60;booking:70596571&#x60; or &#x60;expedia:123&#x60;. A bare number works when the listing is on only one of the two channels.
    # @param rate_plan_update_request [RatePlanUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id Booking.com property (Hotel ID), when the listing is on several.
    # @return [RatePlanResponse]
    def update_listing_rate_plan(id, rate_plan_id, rate_plan_update_request, opts = {})
      data, _status_code, _headers = update_listing_rate_plan_with_http_info(id, rate_plan_id, rate_plan_update_request, opts)
      data
    end

    # Update a rate plan
    # Changes what you send. **Booking.com:** &#x60;name&#x60;; &#x60;derived&#x60; (merged into the current settings; a standalone plan other than the calendar plan becomes derived with &#x60;parentRatePlanId&#x60; and &#x60;adjustPercent&#x60;); &#x60;mealPlan&#x60; and &#x60;cancellationPolicy&#x60; (applied on every room the plan is sold on); &#x60;listingIds&#x60; (the full set of linked listings: new ones are linked, missing ones unlinked); &#x60;active&#x60; (&#x60;false&#x60; deactivates like DELETE, &#x60;true&#x60; reactivates and links the plan to its rooms again); &#x60;pricingType&#x60; (&#x60;standard&#x60;, &#x60;rlo&#x60;, &#x60;obp&#x60;, &#x60;los&#x60;, with &#x60;maxOccupancy&#x60; for &#x60;rlo&#x60;) on every room the plan is sold on.  **Changing the pricing type removes the plan&#39;s prices on Booking.com.** Booking.com deletes the existing prices of each room-rate whose pricing type changes. Send &#x60;\&quot;confirm\&quot;: true&#x60; to go ahead; without it the request is refused with &#x60;422 confirmation_required&#x60; and nothing is sent. The answer&#39;s &#x60;pricingTypeChange&#x60; says which rooms changed and &#x60;pricesRemoved&#x60;; send the prices again afterwards (&#x60;PUT /v1/availability/{propertyId}&#x60;). &#x60;rlo&#x60; is one price with occupancy offsets (Booking.com sets it with the room-rate&#39;s max occupancy — the room&#39;s max adults unless you send &#x60;maxOccupancy&#x60;); &#x60;obp&#x60; and &#x60;los&#x60; work only where Booking.com has enabled them for the property (otherwise &#x60;422 booking_rejected&#x60; with Booking.com&#39;s reason). Sending the type a room already has changes nothing.  The calendar plan can&#39;t be made derived, unlinked from its room or deactivated: &#x60;409 calendar_plan_protected&#x60;.  **Occupancy rules (Booking.com):** &#x60;occupancyRules: { leadingOccupancy, occupancies: [{ persons, additional | percentage, round? }] }&#x60;, sent on its own, sets the prices for fewer guests (derived pricing) — the write &#x60;PUT /v1/channels/booking/availability&#x60; with &#x60;type: \&quot;derived-pricing\&quot;&#x60; makes. The list replaces the rate plan&#39;s rules; &#x60;leadingOccupancy&#x60; must be the rate plan&#39;s &#x60;maxPersons&#x60;. The answer has &#x60;applied&#x60; (&#x60;verified&#x60; when read back) and the rules Booking.com holds.  **Expedia:** the fields of &#x60;PUT /v1/channels/expedia/listings/{id}/rates/{ratePlanId}&#x60;, and &#x60;active&#x60;. On a derived plan, &#x60;derived: { adjustPercent }&#x60; sent on its own (with &#x60;confirm&#x60; at most) changes its discount; Partner Central keeps one discount per kind and room type, so while other plans of that kind use the old one it needs &#x60;confirm: true&#x60; (they move too and are listed in &#x60;alsoChanged&#x60;). A derived plan can&#39;t change parent or kind, and a standalone plan can&#39;t become derived (&#x60;422&#x60;): create a new derived plan instead.
    # @param id [Integer] Listing ID
    # @param rate_plan_id [String] The plan&#39;s &#x60;id&#x60;, e.g. &#x60;booking:70596571&#x60; or &#x60;expedia:123&#x60;. A bare number works when the listing is on only one of the two channels.
    # @param rate_plan_update_request [RatePlanUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :property_id Booking.com property (Hotel ID), when the listing is on several.
    # @return [Array<(RatePlanResponse, Integer, Hash)>] RatePlanResponse data, response status code and response headers
    def update_listing_rate_plan_with_http_info(id, rate_plan_id, rate_plan_update_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: RatePlansApi.update_listing_rate_plan ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling RatePlansApi.update_listing_rate_plan"
      end
      # verify the required parameter 'rate_plan_id' is set
      if @api_client.config.client_side_validation && rate_plan_id.nil?
        fail ArgumentError, "Missing the required parameter 'rate_plan_id' when calling RatePlansApi.update_listing_rate_plan"
      end
      # verify the required parameter 'rate_plan_update_request' is set
      if @api_client.config.client_side_validation && rate_plan_update_request.nil?
        fail ArgumentError, "Missing the required parameter 'rate_plan_update_request' when calling RatePlansApi.update_listing_rate_plan"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/rate-plans/{ratePlanId}'.sub('{id}', CGI.escape(id.to_s)).sub('{ratePlanId}', CGI.escape(rate_plan_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'propertyId'] = opts[:'property_id'] if !opts[:'property_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(rate_plan_update_request)

      # return_type
      return_type = opts[:debug_return_type] || 'RatePlanResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"RatePlansApi.update_listing_rate_plan",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: RatePlansApi#update_listing_rate_plan\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
