=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class PricingApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Apply or decline pricing recommendations
    # Apply: writes the recommended price to the listing's calendar for the given dates and triggers the platform fan-out (Airbnb / Booking.com / VRBO). Decline: marks the recommendation as `declined` so it stops surfacing — the model can re-recommend on the next training cycle.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param listing_pricing_apply_request [ListingPricingApplyRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ListingPricingApplyResponse]
    def apply_listing_pricing(id, listing_pricing_apply_request, opts = {})
      data, _status_code, _headers = apply_listing_pricing_with_http_info(id, listing_pricing_apply_request, opts)
      data
    end

    # Apply or decline pricing recommendations
    # Apply: writes the recommended price to the listing&#39;s calendar for the given dates and triggers the platform fan-out (Airbnb / Booking.com / VRBO). Decline: marks the recommendation as &#x60;declined&#x60; so it stops surfacing — the model can re-recommend on the next training cycle.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param listing_pricing_apply_request [ListingPricingApplyRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingPricingApplyResponse, Integer, Hash)>] ListingPricingApplyResponse data, response status code and response headers
    def apply_listing_pricing_with_http_info(id, listing_pricing_apply_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.apply_listing_pricing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.apply_listing_pricing"
      end
      # verify the required parameter 'listing_pricing_apply_request' is set
      if @api_client.config.client_side_validation && listing_pricing_apply_request.nil?
        fail ArgumentError, "Missing the required parameter 'listing_pricing_apply_request' when calling PricingApi.apply_listing_pricing"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pricing'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(listing_pricing_apply_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ListingPricingApplyResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.apply_listing_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#apply_listing_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Bulk apply or decline pricing recommendations
    # Apply or decline pending Atlas pricing recommendations across many listings in one call. Built for power users with hundreds of listings who would otherwise need 500 sequential single-listing POSTs.  - `items` is capped at 500 entries per request — exceeding returns 422. - Per-item failures (stale listing IDs, no pending recs, channel auth blips) DO NOT fail the whole batch — partial success is the norm at this scale and the granular `failed[]` array lets the SDK retry just the bad entries. - Tier-limit accounting: this endpoint counts as **1 API call** regardless of how many items the body contains.  Apply path writes the recommended price to each listing's calendar via the calendar service (which fans out to Airbnb/Booking/VRBO) then marks the Atlas recommendation `applied`. Decline path is Atlas-only — fast.  Returns `403 listing_inactive` naming every inactive listing when any listing in the request is inactive; nothing is written.
    # @param bulk_pricing_request [BulkPricingRequest] 
    # @param [Hash] opts the optional parameters
    # @return [BulkPricingResponse]
    def bulk_apply_pricing(bulk_pricing_request, opts = {})
      data, _status_code, _headers = bulk_apply_pricing_with_http_info(bulk_pricing_request, opts)
      data
    end

    # Bulk apply or decline pricing recommendations
    # Apply or decline pending Atlas pricing recommendations across many listings in one call. Built for power users with hundreds of listings who would otherwise need 500 sequential single-listing POSTs.  - &#x60;items&#x60; is capped at 500 entries per request — exceeding returns 422. - Per-item failures (stale listing IDs, no pending recs, channel auth blips) DO NOT fail the whole batch — partial success is the norm at this scale and the granular &#x60;failed[]&#x60; array lets the SDK retry just the bad entries. - Tier-limit accounting: this endpoint counts as **1 API call** regardless of how many items the body contains.  Apply path writes the recommended price to each listing&#39;s calendar via the calendar service (which fans out to Airbnb/Booking/VRBO) then marks the Atlas recommendation &#x60;applied&#x60;. Decline path is Atlas-only — fast.  Returns &#x60;403 listing_inactive&#x60; naming every inactive listing when any listing in the request is inactive; nothing is written.
    # @param bulk_pricing_request [BulkPricingRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(BulkPricingResponse, Integer, Hash)>] BulkPricingResponse data, response status code and response headers
    def bulk_apply_pricing_with_http_info(bulk_pricing_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.bulk_apply_pricing ...'
      end
      # verify the required parameter 'bulk_pricing_request' is set
      if @api_client.config.client_side_validation && bulk_pricing_request.nil?
        fail ArgumentError, "Missing the required parameter 'bulk_pricing_request' when calling PricingApi.bulk_apply_pricing"
      end
      # resource path
      local_var_path = '/v1/listings/pricing/bulk'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(bulk_pricing_request)

      # return_type
      return_type = opts[:debug_return_type] || 'BulkPricingResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.bulk_apply_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#bulk_apply_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create a seasonal rule group
    # Create a rule group of pricing rules on the account. Apply it to a listing's dates with `PUT /v1/listings/{id}/pricing` `{ \"type\": \"seasonal_rules\" }`. Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer `403 airbnb_feature_not_enabled` (reads work).  **Errors:** `403 airbnb_feature_not_enabled` (Airbnb has not enabled the feature for this integration yet; not about the host's connection, reconnecting will not help; the error carries `feature`). `422 invalid_params` (a field failed validation, named in `field`; nothing sent to Airbnb). `422 airbnb_rejected` (Airbnb refused the call; `message` is Airbnb's). `403 insufficient_access` (the account is connected Read only or with Messaging & reviews; writes need Full access; nothing sent). `403 connection_reauth_required` (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). `404 not_found` (`account` is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). `404 no_connection` (the account's Airbnb connection is gone: reconnect it). `429 airbnb_rate_limited`, `502 airbnb_error` (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param create_seasonal_rule_group_request [CreateSeasonalRuleGroupRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [ListSeasonalRuleGroups200Response]
    def create_seasonal_rule_group(create_seasonal_rule_group_request, opts = {})
      data, _status_code, _headers = create_seasonal_rule_group_with_http_info(create_seasonal_rule_group_request, opts)
      data
    end

    # Create a seasonal rule group
    # Create a rule group of pricing rules on the account. Apply it to a listing&#39;s dates with &#x60;PUT /v1/listings/{id}/pricing&#x60; &#x60;{ \&quot;type\&quot;: \&quot;seasonal_rules\&quot; }&#x60;. Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer &#x60;403 airbnb_feature_not_enabled&#x60; (reads work).  **Errors:** &#x60;403 airbnb_feature_not_enabled&#x60; (Airbnb has not enabled the feature for this integration yet; not about the host&#39;s connection, reconnecting will not help; the error carries &#x60;feature&#x60;). &#x60;422 invalid_params&#x60; (a field failed validation, named in &#x60;field&#x60;; nothing sent to Airbnb). &#x60;422 airbnb_rejected&#x60; (Airbnb refused the call; &#x60;message&#x60; is Airbnb&#39;s). &#x60;403 insufficient_access&#x60; (the account is connected Read only or with Messaging &amp; reviews; writes need Full access; nothing sent). &#x60;403 connection_reauth_required&#x60; (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). &#x60;404 not_found&#x60; (&#x60;account&#x60; is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). &#x60;404 no_connection&#x60; (the account&#39;s Airbnb connection is gone: reconnect it). &#x60;429 airbnb_rate_limited&#x60;, &#x60;502 airbnb_error&#x60; (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param create_seasonal_rule_group_request [CreateSeasonalRuleGroupRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [Array<(ListSeasonalRuleGroups200Response, Integer, Hash)>] ListSeasonalRuleGroups200Response data, response status code and response headers
    def create_seasonal_rule_group_with_http_info(create_seasonal_rule_group_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.create_seasonal_rule_group ...'
      end
      # verify the required parameter 'create_seasonal_rule_group_request' is set
      if @api_client.config.client_side_validation && create_seasonal_rule_group_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_seasonal_rule_group_request' when calling PricingApi.create_seasonal_rule_group"
      end
      allowable_values = ["standard", "los"]
      if @api_client.config.client_side_validation && opts[:'pricing_model'] && !allowable_values.include?(opts[:'pricing_model'])
        fail ArgumentError, "invalid value for \"pricing_model\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/pricing/seasonal-rule-groups'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account'] = opts[:'account'] if !opts[:'account'].nil?
      query_params[:'pricingModel'] = opts[:'pricing_model'] if !opts[:'pricing_model'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_seasonal_rule_group_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ListSeasonalRuleGroups200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.create_seasonal_rule_group",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#create_seasonal_rule_group\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete a seasonal rule group
    # Delete the rule group on Airbnb. Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer `403 airbnb_feature_not_enabled` (reads work).  **Errors:** `403 airbnb_feature_not_enabled` (Airbnb has not enabled the feature for this integration yet; not about the host's connection, reconnecting will not help; the error carries `feature`). `422 invalid_params` (a field failed validation, named in `field`; nothing sent to Airbnb). `422 airbnb_rejected` (Airbnb refused the call; `message` is Airbnb's). `403 insufficient_access` (the account is connected Read only or with Messaging & reviews; writes need Full access; nothing sent). `403 connection_reauth_required` (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). `404 not_found` (`account` is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). `404 no_connection` (the account's Airbnb connection is gone: reconnect it). `429 airbnb_rate_limited`, `502 airbnb_error` (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param id [String] Airbnb&#39;s rule group id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [DeleteSeasonalRuleGroup200Response]
    def delete_seasonal_rule_group(id, opts = {})
      data, _status_code, _headers = delete_seasonal_rule_group_with_http_info(id, opts)
      data
    end

    # Delete a seasonal rule group
    # Delete the rule group on Airbnb. Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer &#x60;403 airbnb_feature_not_enabled&#x60; (reads work).  **Errors:** &#x60;403 airbnb_feature_not_enabled&#x60; (Airbnb has not enabled the feature for this integration yet; not about the host&#39;s connection, reconnecting will not help; the error carries &#x60;feature&#x60;). &#x60;422 invalid_params&#x60; (a field failed validation, named in &#x60;field&#x60;; nothing sent to Airbnb). &#x60;422 airbnb_rejected&#x60; (Airbnb refused the call; &#x60;message&#x60; is Airbnb&#39;s). &#x60;403 insufficient_access&#x60; (the account is connected Read only or with Messaging &amp; reviews; writes need Full access; nothing sent). &#x60;403 connection_reauth_required&#x60; (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). &#x60;404 not_found&#x60; (&#x60;account&#x60; is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). &#x60;404 no_connection&#x60; (the account&#39;s Airbnb connection is gone: reconnect it). &#x60;429 airbnb_rate_limited&#x60;, &#x60;502 airbnb_error&#x60; (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param id [String] Airbnb&#39;s rule group id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [Array<(DeleteSeasonalRuleGroup200Response, Integer, Hash)>] DeleteSeasonalRuleGroup200Response data, response status code and response headers
    def delete_seasonal_rule_group_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.delete_seasonal_rule_group ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.delete_seasonal_rule_group"
      end
      allowable_values = ["standard", "los"]
      if @api_client.config.client_side_validation && opts[:'pricing_model'] && !allowable_values.include?(opts[:'pricing_model'])
        fail ArgumentError, "invalid value for \"pricing_model\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/pricing/seasonal-rule-groups/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account'] = opts[:'account'] if !opts[:'account'].nil?
      query_params[:'pricingModel'] = opts[:'pricing_model'] if !opts[:'pricing_model'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'DeleteSeasonalRuleGroup200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.delete_seasonal_rule_group",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#delete_seasonal_rule_group\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get length-of-stay discounts
    # The listing's length-of-stay discount tiers (for example 5% off 3+ nights, 10% off 7+, 20% off 28+), and for each channel whether the listing is connected and which tiers it takes.  Returns `403 listing_inactive` when the listing is inactive.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [GetLengthOfStayDiscounts200Response]
    def get_length_of_stay_discounts(id, opts = {})
      data, _status_code, _headers = get_length_of_stay_discounts_with_http_info(id, opts)
      data
    end

    # Get length-of-stay discounts
    # The listing&#39;s length-of-stay discount tiers (for example 5% off 3+ nights, 10% off 7+, 20% off 28+), and for each channel whether the listing is connected and which tiers it takes.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetLengthOfStayDiscounts200Response, Integer, Hash)>] GetLengthOfStayDiscounts200Response data, response status code and response headers
    def get_length_of_stay_discounts_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.get_length_of_stay_discounts ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.get_length_of_stay_discounts"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pricing/length-of-stay'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetLengthOfStayDiscounts200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.get_length_of_stay_discounts",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#get_length_of_stay_discounts\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Read back the length-of-stay prices Repull sent (beta)
    # Repull’s own copy of the length-of-stay prices it sent for this listing — NOT read from the channel. Neither Booking.com nor Airbnb can read length-of-stay prices back, so this is the only record of them: every write the channels answered (`PUT` on this path returning 200) is kept, and returned here newest first (the last 20), each with `sentAt`, the `rates` as sent, and each channel’s answer at the time. `source` is always `repull_copy`. A price changed since in the channel’s own extranet does not show here.  Prices are as sent to Repull, in the listing currency; a channel in another currency received them converted.  Beta: enabled per workspace (`403 feature_not_enabled` otherwise).
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [GetLengthOfStayPrices200Response]
    def get_length_of_stay_prices(id, opts = {})
      data, _status_code, _headers = get_length_of_stay_prices_with_http_info(id, opts)
      data
    end

    # Read back the length-of-stay prices Repull sent (beta)
    # Repull’s own copy of the length-of-stay prices it sent for this listing — NOT read from the channel. Neither Booking.com nor Airbnb can read length-of-stay prices back, so this is the only record of them: every write the channels answered (&#x60;PUT&#x60; on this path returning 200) is kept, and returned here newest first (the last 20), each with &#x60;sentAt&#x60;, the &#x60;rates&#x60; as sent, and each channel’s answer at the time. &#x60;source&#x60; is always &#x60;repull_copy&#x60;. A price changed since in the channel’s own extranet does not show here.  Prices are as sent to Repull, in the listing currency; a channel in another currency received them converted.  Beta: enabled per workspace (&#x60;403 feature_not_enabled&#x60; otherwise).
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetLengthOfStayPrices200Response, Integer, Hash)>] GetLengthOfStayPrices200Response data, response status code and response headers
    def get_length_of_stay_prices_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.get_length_of_stay_prices ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.get_length_of_stay_prices"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pricing/length-of-stay/prices'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetLengthOfStayPrices200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.get_length_of_stay_prices",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#get_length_of_stay_prices\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get pricing recommendations
    # Returns date-by-date pricing recommendations for a listing's upcoming calendar window, plus the listing's base-price context and a 5km comp summary. Recommendations come from the Atlas pricing model — pre-computed nightly and stored in `pricing_recommendations`. Use POST to apply or decline pending recommendations.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date Inclusive start of the calendar window. Defaults to today.
    # @option opts [Date] :end_date Inclusive end of the calendar window. Defaults to today + 90 days.
    # @option opts [String] :type &#x60;recommendations&#x60; (default): the pricing recommendations below. &#x60;seasonal_rules&#x60;: the Airbnb seasonal rule groups applied to the listing, read from Airbnb — &#x60;{ listingId, type, pricingModel, account, data }&#x60; with Airbnb&#39;s timeline in &#x60;data&#x60;. Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups (default to 'recommendations')
    # @return [GetListingPricing200Response]
    def get_listing_pricing(id, opts = {})
      data, _status_code, _headers = get_listing_pricing_with_http_info(id, opts)
      data
    end

    # Get pricing recommendations
    # Returns date-by-date pricing recommendations for a listing&#39;s upcoming calendar window, plus the listing&#39;s base-price context and a 5km comp summary. Recommendations come from the Atlas pricing model — pre-computed nightly and stored in &#x60;pricing_recommendations&#x60;. Use POST to apply or decline pending recommendations.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Listing ID
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date Inclusive start of the calendar window. Defaults to today.
    # @option opts [Date] :end_date Inclusive end of the calendar window. Defaults to today + 90 days.
    # @option opts [String] :type &#x60;recommendations&#x60; (default): the pricing recommendations below. &#x60;seasonal_rules&#x60;: the Airbnb seasonal rule groups applied to the listing, read from Airbnb — &#x60;{ listingId, type, pricingModel, account, data }&#x60; with Airbnb&#39;s timeline in &#x60;data&#x60;. Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups (default to 'recommendations')
    # @return [Array<(GetListingPricing200Response, Integer, Hash)>] GetListingPricing200Response data, response status code and response headers
    def get_listing_pricing_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.get_listing_pricing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.get_listing_pricing"
      end
      allowable_values = ["recommendations", "seasonal_rules"]
      if @api_client.config.client_side_validation && opts[:'type'] && !allowable_values.include?(opts[:'type'])
        fail ArgumentError, "invalid value for \"type\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pricing'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'startDate'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'endDate'] = opts[:'end_date'] if !opts[:'end_date'].nil?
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
      return_type = opts[:debug_return_type] || 'GetListingPricing200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.get_listing_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#get_listing_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Pricing recommendation audit trail
    # Cursor-paginated audit trail of pricing recommendations vs applied prices for a listing across a date window. Use `pagination.nextCursor` from one response as the `cursor` query param of the next request.  Defaults to ±90 days from today. Cursor is a keyset on `date ASC` — stable even if rows are added during a partner's pagination walk. `limit` is capped at 500 — exceeding returns 422.  `?offset=` is also accepted as a first-class alias for shallow paging (0..10000) — see the `offset` parameter below. Mutually exclusive with `cursor`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date Inclusive. Defaults to today - 90 days.
    # @option opts [Date] :end_date Inclusive. Defaults to today + 90 days.
    # @option opts [Integer] :limit  (default to 100)
    # @option opts [String] :cursor Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @return [ListingPricingHistoryResponse]
    def get_listing_pricing_history(id, opts = {})
      data, _status_code, _headers = get_listing_pricing_history_with_http_info(id, opts)
      data
    end

    # Pricing recommendation audit trail
    # Cursor-paginated audit trail of pricing recommendations vs applied prices for a listing across a date window. Use &#x60;pagination.nextCursor&#x60; from one response as the &#x60;cursor&#x60; query param of the next request.  Defaults to ±90 days from today. Cursor is a keyset on &#x60;date ASC&#x60; — stable even if rows are added during a partner&#39;s pagination walk. &#x60;limit&#x60; is capped at 500 — exceeding returns 422.  &#x60;?offset&#x3D;&#x60; is also accepted as a first-class alias for shallow paging (0..10000) — see the &#x60;offset&#x60; parameter below. Mutually exclusive with &#x60;cursor&#x60;.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [Date] :start_date Inclusive. Defaults to today - 90 days.
    # @option opts [Date] :end_date Inclusive. Defaults to today + 90 days.
    # @option opts [Integer] :limit  (default to 100)
    # @option opts [String] :cursor Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @return [Array<(ListingPricingHistoryResponse, Integer, Hash)>] ListingPricingHistoryResponse data, response status code and response headers
    def get_listing_pricing_history_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.get_listing_pricing_history ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.get_listing_pricing_history"
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 500
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling PricingApi.get_listing_pricing_history, must be smaller than or equal to 500.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling PricingApi.get_listing_pricing_history, must be greater than or equal to 1.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] > 10000
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling PricingApi.get_listing_pricing_history, must be smaller than or equal to 10000.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] < 0
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling PricingApi.get_listing_pricing_history, must be greater than or equal to 0.'
      end

      # resource path
      local_var_path = '/v1/listings/{id}/pricing/history'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'startDate'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'endDate'] = opts[:'end_date'] if !opts[:'end_date'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
      query_params[:'offset'] = opts[:'offset'] if !opts[:'offset'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListingPricingHistoryResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.get_listing_pricing_history",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#get_listing_pricing_history\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get pricing strategy
    # Returns the strategy that constrains how the Atlas pricing model behaves for this listing. If no strategy is saved yet, returns `200` with the defaults flagged `isDefault: true` — a listing without a strategy is never a 404. Returns `404 not_found` only when the listing does not exist or is not yours.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @return [ListingPricingStrategy]
    def get_listing_pricing_strategy(id, opts = {})
      data, _status_code, _headers = get_listing_pricing_strategy_with_http_info(id, opts)
      data
    end

    # Get pricing strategy
    # Returns the strategy that constrains how the Atlas pricing model behaves for this listing. If no strategy is saved yet, returns &#x60;200&#x60; with the defaults flagged &#x60;isDefault: true&#x60; — a listing without a strategy is never a 404. Returns &#x60;404 not_found&#x60; only when the listing does not exist or is not yours.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingPricingStrategy, Integer, Hash)>] ListingPricingStrategy data, response status code and response headers
    def get_listing_pricing_strategy_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.get_listing_pricing_strategy ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.get_listing_pricing_strategy"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pricing/strategy'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'ListingPricingStrategy'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.get_listing_pricing_strategy",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#get_listing_pricing_strategy\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a seasonal rule group
    # One rule group, read from Airbnb. Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer `403 airbnb_feature_not_enabled` (reads work).  **Errors:** `403 airbnb_feature_not_enabled` (Airbnb has not enabled the feature for this integration yet; not about the host's connection, reconnecting will not help; the error carries `feature`). `422 invalid_params` (a field failed validation, named in `field`; nothing sent to Airbnb). `422 airbnb_rejected` (Airbnb refused the call; `message` is Airbnb's). `403 insufficient_access` (the account is connected Read only or with Messaging & reviews; writes need Full access; nothing sent). `403 connection_reauth_required` (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). `404 not_found` (`account` is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). `404 no_connection` (the account's Airbnb connection is gone: reconnect it). `429 airbnb_rate_limited`, `502 airbnb_error` (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param id [String] Airbnb&#39;s rule group id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [ListSeasonalRuleGroups200Response]
    def get_seasonal_rule_group(id, opts = {})
      data, _status_code, _headers = get_seasonal_rule_group_with_http_info(id, opts)
      data
    end

    # Get a seasonal rule group
    # One rule group, read from Airbnb. Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer &#x60;403 airbnb_feature_not_enabled&#x60; (reads work).  **Errors:** &#x60;403 airbnb_feature_not_enabled&#x60; (Airbnb has not enabled the feature for this integration yet; not about the host&#39;s connection, reconnecting will not help; the error carries &#x60;feature&#x60;). &#x60;422 invalid_params&#x60; (a field failed validation, named in &#x60;field&#x60;; nothing sent to Airbnb). &#x60;422 airbnb_rejected&#x60; (Airbnb refused the call; &#x60;message&#x60; is Airbnb&#39;s). &#x60;403 insufficient_access&#x60; (the account is connected Read only or with Messaging &amp; reviews; writes need Full access; nothing sent). &#x60;403 connection_reauth_required&#x60; (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). &#x60;404 not_found&#x60; (&#x60;account&#x60; is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). &#x60;404 no_connection&#x60; (the account&#39;s Airbnb connection is gone: reconnect it). &#x60;429 airbnb_rate_limited&#x60;, &#x60;502 airbnb_error&#x60; (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param id [String] Airbnb&#39;s rule group id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [Array<(ListSeasonalRuleGroups200Response, Integer, Hash)>] ListSeasonalRuleGroups200Response data, response status code and response headers
    def get_seasonal_rule_group_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.get_seasonal_rule_group ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.get_seasonal_rule_group"
      end
      allowable_values = ["standard", "los"]
      if @api_client.config.client_side_validation && opts[:'pricing_model'] && !allowable_values.include?(opts[:'pricing_model'])
        fail ArgumentError, "invalid value for \"pricing_model\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/pricing/seasonal-rule-groups/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account'] = opts[:'account'] if !opts[:'account'].nil?
      query_params[:'pricingModel'] = opts[:'pricing_model'] if !opts[:'pricing_model'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListSeasonalRuleGroups200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.get_seasonal_rule_group",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#get_seasonal_rule_group\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List seasonal rule groups
    # Every Airbnb seasonal rule group of one Airbnb account. Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer `403 airbnb_feature_not_enabled` (reads work).  **Errors:** `403 airbnb_feature_not_enabled` (Airbnb has not enabled the feature for this integration yet; not about the host's connection, reconnecting will not help; the error carries `feature`). `422 invalid_params` (a field failed validation, named in `field`; nothing sent to Airbnb). `422 airbnb_rejected` (Airbnb refused the call; `message` is Airbnb's). `403 insufficient_access` (the account is connected Read only or with Messaging & reviews; writes need Full access; nothing sent). `403 connection_reauth_required` (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). `404 not_found` (`account` is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). `404 no_connection` (the account's Airbnb connection is gone: reconnect it). `429 airbnb_rate_limited`, `502 airbnb_error` (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [ListSeasonalRuleGroups200Response]
    def list_seasonal_rule_groups(opts = {})
      data, _status_code, _headers = list_seasonal_rule_groups_with_http_info(opts)
      data
    end

    # List seasonal rule groups
    # Every Airbnb seasonal rule group of one Airbnb account. Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer &#x60;403 airbnb_feature_not_enabled&#x60; (reads work).  **Errors:** &#x60;403 airbnb_feature_not_enabled&#x60; (Airbnb has not enabled the feature for this integration yet; not about the host&#39;s connection, reconnecting will not help; the error carries &#x60;feature&#x60;). &#x60;422 invalid_params&#x60; (a field failed validation, named in &#x60;field&#x60;; nothing sent to Airbnb). &#x60;422 airbnb_rejected&#x60; (Airbnb refused the call; &#x60;message&#x60; is Airbnb&#39;s). &#x60;403 insufficient_access&#x60; (the account is connected Read only or with Messaging &amp; reviews; writes need Full access; nothing sent). &#x60;403 connection_reauth_required&#x60; (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). &#x60;404 not_found&#x60; (&#x60;account&#x60; is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). &#x60;404 no_connection&#x60; (the account&#39;s Airbnb connection is gone: reconnect it). &#x60;429 airbnb_rate_limited&#x60;, &#x60;502 airbnb_error&#x60; (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [Array<(ListSeasonalRuleGroups200Response, Integer, Hash)>] ListSeasonalRuleGroups200Response data, response status code and response headers
    def list_seasonal_rule_groups_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.list_seasonal_rule_groups ...'
      end
      allowable_values = ["standard", "los"]
      if @api_client.config.client_side_validation && opts[:'pricing_model'] && !allowable_values.include?(opts[:'pricing_model'])
        fail ArgumentError, "invalid value for \"pricing_model\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/pricing/seasonal-rule-groups'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account'] = opts[:'account'] if !opts[:'account'].nil?
      query_params[:'pricingModel'] = opts[:'pricing_model'] if !opts[:'pricing_model'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListSeasonalRuleGroups200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.list_seasonal_rule_groups",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#list_seasonal_rule_groups\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Replace a seasonal rule group
    # Change the rule group: only the fields you send (`title`, `color`, `pricingRules`) change. Airbnb replaces a group whole, so Repull reads the group from Airbnb first and sends everything else it holds unchanged — availability rules set on the group in Airbnb (minimum and maximum nights, closed for check-in or check-out) are kept. `pricingRules`, when sent, replaces the group's pricing rules as a list. The change applies on every listing and date the group is applied to. An empty body is `422`. If Airbnb's copy of the group cannot be read, nothing is changed (`502 airbnb_error`). Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer `403 airbnb_feature_not_enabled` (reads work).  **Errors:** `403 airbnb_feature_not_enabled` (Airbnb has not enabled the feature for this integration yet; not about the host's connection, reconnecting will not help; the error carries `feature`). `422 invalid_params` (a field failed validation, named in `field`; nothing sent to Airbnb). `422 airbnb_rejected` (Airbnb refused the call; `message` is Airbnb's). `403 insufficient_access` (the account is connected Read only or with Messaging & reviews; writes need Full access; nothing sent). `403 connection_reauth_required` (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). `404 not_found` (`account` is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). `404 no_connection` (the account's Airbnb connection is gone: reconnect it). `429 airbnb_rate_limited`, `502 airbnb_error` (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param id [String] Airbnb&#39;s rule group id.
    # @param create_seasonal_rule_group_request [CreateSeasonalRuleGroupRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [ListSeasonalRuleGroups200Response]
    def replace_seasonal_rule_group(id, create_seasonal_rule_group_request, opts = {})
      data, _status_code, _headers = replace_seasonal_rule_group_with_http_info(id, create_seasonal_rule_group_request, opts)
      data
    end

    # Replace a seasonal rule group
    # Change the rule group: only the fields you send (&#x60;title&#x60;, &#x60;color&#x60;, &#x60;pricingRules&#x60;) change. Airbnb replaces a group whole, so Repull reads the group from Airbnb first and sends everything else it holds unchanged — availability rules set on the group in Airbnb (minimum and maximum nights, closed for check-in or check-out) are kept. &#x60;pricingRules&#x60;, when sent, replaces the group&#39;s pricing rules as a list. The change applies on every listing and date the group is applied to. An empty body is &#x60;422&#x60;. If Airbnb&#39;s copy of the group cannot be read, nothing is changed (&#x60;502 airbnb_error&#x60;). Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer &#x60;403 airbnb_feature_not_enabled&#x60; (reads work).  **Errors:** &#x60;403 airbnb_feature_not_enabled&#x60; (Airbnb has not enabled the feature for this integration yet; not about the host&#39;s connection, reconnecting will not help; the error carries &#x60;feature&#x60;). &#x60;422 invalid_params&#x60; (a field failed validation, named in &#x60;field&#x60;; nothing sent to Airbnb). &#x60;422 airbnb_rejected&#x60; (Airbnb refused the call; &#x60;message&#x60; is Airbnb&#39;s). &#x60;403 insufficient_access&#x60; (the account is connected Read only or with Messaging &amp; reviews; writes need Full access; nothing sent). &#x60;403 connection_reauth_required&#x60; (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). &#x60;404 not_found&#x60; (&#x60;account&#x60; is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). &#x60;404 no_connection&#x60; (the account&#39;s Airbnb connection is gone: reconnect it). &#x60;429 airbnb_rate_limited&#x60;, &#x60;502 airbnb_error&#x60; (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param id [String] Airbnb&#39;s rule group id.
    # @param create_seasonal_rule_group_request [CreateSeasonalRuleGroupRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account The Airbnb account (&#x60;airbnb:&lt;host id&gt;&#x60;, the &#x60;externalAccountId&#x60; of &#x60;GET /v1/connect/airbnb&#x60;). Rule groups belong to an Airbnb account, not a listing. Optional when the workspace has one connected Airbnb account.
    # @option opts [String] :pricing_model Airbnb keeps separate groups for listings on Standard pricing (&#x60;standard&#x60;) and on LOS records (&#x60;los&#x60;). (default to 'standard')
    # @return [Array<(ListSeasonalRuleGroups200Response, Integer, Hash)>] ListSeasonalRuleGroups200Response data, response status code and response headers
    def replace_seasonal_rule_group_with_http_info(id, create_seasonal_rule_group_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.replace_seasonal_rule_group ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.replace_seasonal_rule_group"
      end
      # verify the required parameter 'create_seasonal_rule_group_request' is set
      if @api_client.config.client_side_validation && create_seasonal_rule_group_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_seasonal_rule_group_request' when calling PricingApi.replace_seasonal_rule_group"
      end
      allowable_values = ["standard", "los"]
      if @api_client.config.client_side_validation && opts[:'pricing_model'] && !allowable_values.include?(opts[:'pricing_model'])
        fail ArgumentError, "invalid value for \"pricing_model\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/pricing/seasonal-rule-groups/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account'] = opts[:'account'] if !opts[:'account'].nil?
      query_params[:'pricingModel'] = opts[:'pricing_model'] if !opts[:'pricing_model'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_seasonal_rule_group_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ListSeasonalRuleGroups200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.replace_seasonal_rule_group",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#replace_seasonal_rule_group\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set length-of-stay discounts
    # Sets the listing's length-of-stay discounts once for Airbnb, Booking.com and Vrbo. The request replaces the whole set; `[]` removes every tier.  - **Booking.com**: one promotion per tier on the listing's room (tiers up to 30 nights). - **Airbnb**: one length-of-stay discount per tier. Other length-of-stay discounts on the listing are removed; last-minute and early-bird discounts are kept. - **Vrbo**: only the weekly (7 nights) and monthly (28 nights) discounts.  Every channel in `channels` (default: every connected channel) is checked first. If one can't take the whole set, the answer is a 422 and nothing is changed on any channel. After that, `results` says what each channel did.  `weeklyDiscount` and `monthlyDiscount` on `PATCH /v1/listings/{id}` stay matched to the 7- and 28-night tiers, both ways, and `GET /v1/quotes` applies the best tier a stay reaches. A later publish sends the same tiers.
    # @param id [Integer] Listing ID
    # @param set_length_of_stay_discounts_request [SetLengthOfStayDiscountsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SetLengthOfStayDiscounts200Response]
    def set_length_of_stay_discounts(id, set_length_of_stay_discounts_request, opts = {})
      data, _status_code, _headers = set_length_of_stay_discounts_with_http_info(id, set_length_of_stay_discounts_request, opts)
      data
    end

    # Set length-of-stay discounts
    # Sets the listing&#39;s length-of-stay discounts once for Airbnb, Booking.com and Vrbo. The request replaces the whole set; &#x60;[]&#x60; removes every tier.  - **Booking.com**: one promotion per tier on the listing&#39;s room (tiers up to 30 nights). - **Airbnb**: one length-of-stay discount per tier. Other length-of-stay discounts on the listing are removed; last-minute and early-bird discounts are kept. - **Vrbo**: only the weekly (7 nights) and monthly (28 nights) discounts.  Every channel in &#x60;channels&#x60; (default: every connected channel) is checked first. If one can&#39;t take the whole set, the answer is a 422 and nothing is changed on any channel. After that, &#x60;results&#x60; says what each channel did.  &#x60;weeklyDiscount&#x60; and &#x60;monthlyDiscount&#x60; on &#x60;PATCH /v1/listings/{id}&#x60; stay matched to the 7- and 28-night tiers, both ways, and &#x60;GET /v1/quotes&#x60; applies the best tier a stay reaches. A later publish sends the same tiers.
    # @param id [Integer] Listing ID
    # @param set_length_of_stay_discounts_request [SetLengthOfStayDiscountsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SetLengthOfStayDiscounts200Response, Integer, Hash)>] SetLengthOfStayDiscounts200Response data, response status code and response headers
    def set_length_of_stay_discounts_with_http_info(id, set_length_of_stay_discounts_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.set_length_of_stay_discounts ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.set_length_of_stay_discounts"
      end
      # verify the required parameter 'set_length_of_stay_discounts_request' is set
      if @api_client.config.client_side_validation && set_length_of_stay_discounts_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_length_of_stay_discounts_request' when calling PricingApi.set_length_of_stay_discounts"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pricing/length-of-stay'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_length_of_stay_discounts_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SetLengthOfStayDiscounts200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.set_length_of_stay_discounts",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#set_length_of_stay_discounts\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set length-of-stay prices (beta)
    # Whole-stay prices per check-in date and number of nights, for listings a channel prices by length of stay:  - **Booking.com**: room-rates already on length-of-stay pricing. Booking.com switches a room-rate to it (through its Connectivity Support; this clears the room-rate's prices). Repull never switches it. Without `ratePlanId`, every length-of-stay room-rate of the listing's room is written. - **Airbnb**: listings on Airbnb's length-of-stay records. - **Vrbo** has no length-of-stay prices (`422 los_prices_not_supported`).  Every targeted channel is checked first; a refusal sends nothing. Neither channel can read these prices back, so a write the channel accepted is reported as `applied: \"unverified\"`; `GET` on this path returns Repull’s copy of what it sent, with `sentAt`.  Beta: enabled per workspace (`403 feature_not_enabled` otherwise). For discounts on every channel, use `PUT /v1/listings/{id}/pricing/length-of-stay`.
    # @param id [Integer] Listing ID
    # @param set_length_of_stay_prices_request [SetLengthOfStayPricesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SetLengthOfStayPrices200Response]
    def set_length_of_stay_prices(id, set_length_of_stay_prices_request, opts = {})
      data, _status_code, _headers = set_length_of_stay_prices_with_http_info(id, set_length_of_stay_prices_request, opts)
      data
    end

    # Set length-of-stay prices (beta)
    # Whole-stay prices per check-in date and number of nights, for listings a channel prices by length of stay:  - **Booking.com**: room-rates already on length-of-stay pricing. Booking.com switches a room-rate to it (through its Connectivity Support; this clears the room-rate&#39;s prices). Repull never switches it. Without &#x60;ratePlanId&#x60;, every length-of-stay room-rate of the listing&#39;s room is written. - **Airbnb**: listings on Airbnb&#39;s length-of-stay records. - **Vrbo** has no length-of-stay prices (&#x60;422 los_prices_not_supported&#x60;).  Every targeted channel is checked first; a refusal sends nothing. Neither channel can read these prices back, so a write the channel accepted is reported as &#x60;applied: \&quot;unverified\&quot;&#x60;; &#x60;GET&#x60; on this path returns Repull’s copy of what it sent, with &#x60;sentAt&#x60;.  Beta: enabled per workspace (&#x60;403 feature_not_enabled&#x60; otherwise). For discounts on every channel, use &#x60;PUT /v1/listings/{id}/pricing/length-of-stay&#x60;.
    # @param id [Integer] Listing ID
    # @param set_length_of_stay_prices_request [SetLengthOfStayPricesRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SetLengthOfStayPrices200Response, Integer, Hash)>] SetLengthOfStayPrices200Response data, response status code and response headers
    def set_length_of_stay_prices_with_http_info(id, set_length_of_stay_prices_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.set_length_of_stay_prices ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.set_length_of_stay_prices"
      end
      # verify the required parameter 'set_length_of_stay_prices_request' is set
      if @api_client.config.client_side_validation && set_length_of_stay_prices_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_length_of_stay_prices_request' when calling PricingApi.set_length_of_stay_prices"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pricing/length-of-stay/prices'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_length_of_stay_prices_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SetLengthOfStayPrices200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.set_length_of_stay_prices",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#set_length_of_stay_prices\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Apply or remove seasonal rule groups on a listing
    # Apply Airbnb seasonal rule groups to the listing over date ranges, or remove them. `type` is `seasonal_rules`, the only type this method writes.  - `assignments`: `[{ ruleGroupId, startDate, endDate }]` — the group applies on those dates (inclusive). - `removals`: `[{ startDate, endDate }]` — no group on those dates. This is also how an assignment is shortened.  Airbnb keeps one group per listing per date: a group applied over dates that already have one replaces it. Assignments are sent first, then removals, in the order given. Standard or LOS groups are picked from the listing's Airbnb pricing model; a listing on rate plans is `422`. The answer is the timeline read back from Airbnb. If Airbnb refuses an entry, the entries before it stay applied and the error says how many (`applied` and `total` on the error).  Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer `403 airbnb_feature_not_enabled` (reads work).  **Errors:** `403 airbnb_feature_not_enabled` (Airbnb has not enabled the feature for this integration yet; not about the host's connection, reconnecting will not help; the error carries `feature`). `422 invalid_params` (a field failed validation, named in `field`; nothing sent to Airbnb). `422 airbnb_rejected` (Airbnb refused the call; `message` is Airbnb's). `403 insufficient_access` (the account is connected Read only or with Messaging & reviews; writes need Full access; nothing sent). `403 connection_reauth_required` (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). `404 not_found` (`account` is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). `404 no_connection` (the account's Airbnb connection is gone: reconnect it). `429 airbnb_rate_limited`, `502 airbnb_error` (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param id [Integer] Listing ID
    # @param update_listing_pricing_request [UpdateListingPricingRequest] 
    # @param [Hash] opts the optional parameters
    # @return [GetListingPricing200ResponseOneOf]
    def update_listing_pricing(id, update_listing_pricing_request, opts = {})
      data, _status_code, _headers = update_listing_pricing_with_http_info(id, update_listing_pricing_request, opts)
      data
    end

    # Apply or remove seasonal rule groups on a listing
    # Apply Airbnb seasonal rule groups to the listing over date ranges, or remove them. &#x60;type&#x60; is &#x60;seasonal_rules&#x60;, the only type this method writes.  - &#x60;assignments&#x60;: &#x60;[{ ruleGroupId, startDate, endDate }]&#x60; — the group applies on those dates (inclusive). - &#x60;removals&#x60;: &#x60;[{ startDate, endDate }]&#x60; — no group on those dates. This is also how an assignment is shortened.  Airbnb keeps one group per listing per date: a group applied over dates that already have one replaces it. Assignments are sent first, then removals, in the order given. Standard or LOS groups are picked from the listing&#39;s Airbnb pricing model; a listing on rate plans is &#x60;422&#x60;. The answer is the timeline read back from Airbnb. If Airbnb refuses an entry, the entries before it stay applied and the error says how many (&#x60;applied&#x60; and &#x60;total&#x60; on the error).  Live: read from and written to Airbnb, nothing stored in Repull. Airbnb recommends at most 366 groups and 3,000 rules per host. Creating and changing groups needs Airbnb to have enabled the seasonal-rules feature for the integration; until it has, writes answer &#x60;403 airbnb_feature_not_enabled&#x60; (reads work).  **Errors:** &#x60;403 airbnb_feature_not_enabled&#x60; (Airbnb has not enabled the feature for this integration yet; not about the host&#39;s connection, reconnecting will not help; the error carries &#x60;feature&#x60;). &#x60;422 invalid_params&#x60; (a field failed validation, named in &#x60;field&#x60;; nothing sent to Airbnb). &#x60;422 airbnb_rejected&#x60; (Airbnb refused the call; &#x60;message&#x60; is Airbnb&#39;s). &#x60;403 insufficient_access&#x60; (the account is connected Read only or with Messaging &amp; reviews; writes need Full access; nothing sent). &#x60;403 connection_reauth_required&#x60; (Airbnb no longer accepts the connection: reconnect the account; retrying will not help). &#x60;404 not_found&#x60; (&#x60;account&#x60; is not a connected Airbnb account of the workspace, or the listing has no Airbnb connection). &#x60;404 no_connection&#x60; (the account&#39;s Airbnb connection is gone: reconnect it). &#x60;429 airbnb_rate_limited&#x60;, &#x60;502 airbnb_error&#x60; (retry). Guide: https://repull.dev/docs/channels/airbnb/seasonal-rule-groups
    # @param id [Integer] Listing ID
    # @param update_listing_pricing_request [UpdateListingPricingRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetListingPricing200ResponseOneOf, Integer, Hash)>] GetListingPricing200ResponseOneOf data, response status code and response headers
    def update_listing_pricing_with_http_info(id, update_listing_pricing_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.update_listing_pricing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.update_listing_pricing"
      end
      # verify the required parameter 'update_listing_pricing_request' is set
      if @api_client.config.client_side_validation && update_listing_pricing_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_listing_pricing_request' when calling PricingApi.update_listing_pricing"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pricing'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_listing_pricing_request)

      # return_type
      return_type = opts[:debug_return_type] || 'GetListingPricing200ResponseOneOf'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.update_listing_pricing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#update_listing_pricing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update pricing strategy
    # Saves the strategy for this listing — repeated PUTs are idempotent. Send only the fields you want to change; fields you leave out keep their saved value (or the default, on the first save). Returns `422 invalid_params` when a value is outside the schema (for example a `mode` other than `recommend` or `auto`), and nothing is saved. Returns `404 not_found` when the listing does not exist or is not yours.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param listing_pricing_strategy_input [ListingPricingStrategyInput] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateListingPricingStrategy200Response]
    def update_listing_pricing_strategy(id, listing_pricing_strategy_input, opts = {})
      data, _status_code, _headers = update_listing_pricing_strategy_with_http_info(id, listing_pricing_strategy_input, opts)
      data
    end

    # Update pricing strategy
    # Saves the strategy for this listing — repeated PUTs are idempotent. Send only the fields you want to change; fields you leave out keep their saved value (or the default, on the first save). Returns &#x60;422 invalid_params&#x60; when a value is outside the schema (for example a &#x60;mode&#x60; other than &#x60;recommend&#x60; or &#x60;auto&#x60;), and nothing is saved. Returns &#x60;404 not_found&#x60; when the listing does not exist or is not yours.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param listing_pricing_strategy_input [ListingPricingStrategyInput] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateListingPricingStrategy200Response, Integer, Hash)>] UpdateListingPricingStrategy200Response data, response status code and response headers
    def update_listing_pricing_strategy_with_http_info(id, listing_pricing_strategy_input, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: PricingApi.update_listing_pricing_strategy ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling PricingApi.update_listing_pricing_strategy"
      end
      # verify the required parameter 'listing_pricing_strategy_input' is set
      if @api_client.config.client_side_validation && listing_pricing_strategy_input.nil?
        fail ArgumentError, "Missing the required parameter 'listing_pricing_strategy_input' when calling PricingApi.update_listing_pricing_strategy"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pricing/strategy'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(listing_pricing_strategy_input)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateListingPricingStrategy200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"PricingApi.update_listing_pricing_strategy",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: PricingApi#update_listing_pricing_strategy\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
