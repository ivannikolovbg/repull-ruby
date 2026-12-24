=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class BillingApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Start an upgrade
    # Returns the URL where the workspace owner upgrades to Starter. Plans above Starter are set up with the Repull team and return `422 billing_error` with the next step.
    # @param [Hash] opts the optional parameters
    # @option opts [CreateBillingCheckoutRequest] :create_billing_checkout_request 
    # @return [CreateBillingCheckout200Response]
    def create_billing_checkout(opts = {})
      data, _status_code, _headers = create_billing_checkout_with_http_info(opts)
      data
    end

    # Start an upgrade
    # Returns the URL where the workspace owner upgrades to Starter. Plans above Starter are set up with the Repull team and return &#x60;422 billing_error&#x60; with the next step.
    # @param [Hash] opts the optional parameters
    # @option opts [CreateBillingCheckoutRequest] :create_billing_checkout_request 
    # @return [Array<(CreateBillingCheckout200Response, Integer, Hash)>] CreateBillingCheckout200Response data, response status code and response headers
    def create_billing_checkout_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BillingApi.create_billing_checkout ...'
      end
      # resource path
      local_var_path = '/v1/billing'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'create_billing_checkout_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'CreateBillingCheckout200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BillingApi.create_billing_checkout",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BillingApi#create_billing_checkout\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get plan and usage
    # The workspace's plan, its request limits, usage this period, where the owner manages the plan, and what the plan counts: `billingUnit` says whether the workspace is billed per listing or per room, and `billable` gives the count in that unit. `billable.ota` and `billable.pms` split that count into channel-connected and PMS-only listings. Add `?include=listings` to see each billable listing, its rooms and how it is connected. Same numbers as `GET /v1/usage/tier`.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :include &#x60;listings&#x60; adds &#x60;billable.byListing&#x60;: each billable listing and the rooms it counts for.
    # @return [GetBilling200Response]
    def get_billing(opts = {})
      data, _status_code, _headers = get_billing_with_http_info(opts)
      data
    end

    # Get plan and usage
    # The workspace&#39;s plan, its request limits, usage this period, where the owner manages the plan, and what the plan counts: &#x60;billingUnit&#x60; says whether the workspace is billed per listing or per room, and &#x60;billable&#x60; gives the count in that unit. &#x60;billable.ota&#x60; and &#x60;billable.pms&#x60; split that count into channel-connected and PMS-only listings. Add &#x60;?include&#x3D;listings&#x60; to see each billable listing, its rooms and how it is connected. Same numbers as &#x60;GET /v1/usage/tier&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :include &#x60;listings&#x60; adds &#x60;billable.byListing&#x60;: each billable listing and the rooms it counts for.
    # @return [Array<(GetBilling200Response, Integer, Hash)>] GetBilling200Response data, response status code and response headers
    def get_billing_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BillingApi.get_billing ...'
      end
      allowable_values = ["listings"]
      if @api_client.config.client_side_validation && opts[:'include'] && !allowable_values.include?(opts[:'include'])
        fail ArgumentError, "invalid value for \"include\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/billing'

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
      return_type = opts[:debug_return_type] || 'GetBilling200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BillingApi.get_billing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BillingApi#get_billing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List API request logs
    # Cursor-paginated raw API request log for the authenticated workspace, newest first. Filter by time `range`, `operation` id(s), status class, or free-text `q`. Walk pages with `cursor` from `pagination.nextCursor` until `pagination.hasMore` is `false`; `offset` is accepted as a shallow alias (deep walks must use `cursor`).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :range Time window ending now. (default to '24h')
    # @option opts [String] :operation Comma-separated &#x60;operation_id&#x60; filter.
    # @option opts [String] :status Status-class filter.
    # @option opts [String] :q Free-text match on path / operation / request id.
    # @option opts [Integer] :limit Page size (max 200). (default to 50)
    # @option opts [String] :cursor Opaque cursor from the previous response&#39;s &#x60;pagination.nextCursor&#x60;.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Boolean] :include_total When &#x60;true&#x60; (default), the response&#39;s &#x60;pagination.total&#x60; carries the count of rows matching the current filter, across all pages. Pass &#x60;false&#x60; to skip the count for very large workspaces where the per-page COUNT(*) cost matters. (default to true)
    # @return [GetUsageLogs200Response]
    def get_usage_logs(opts = {})
      data, _status_code, _headers = get_usage_logs_with_http_info(opts)
      data
    end

    # List API request logs
    # Cursor-paginated raw API request log for the authenticated workspace, newest first. Filter by time &#x60;range&#x60;, &#x60;operation&#x60; id(s), status class, or free-text &#x60;q&#x60;. Walk pages with &#x60;cursor&#x60; from &#x60;pagination.nextCursor&#x60; until &#x60;pagination.hasMore&#x60; is &#x60;false&#x60;; &#x60;offset&#x60; is accepted as a shallow alias (deep walks must use &#x60;cursor&#x60;).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :range Time window ending now. (default to '24h')
    # @option opts [String] :operation Comma-separated &#x60;operation_id&#x60; filter.
    # @option opts [String] :status Status-class filter.
    # @option opts [String] :q Free-text match on path / operation / request id.
    # @option opts [Integer] :limit Page size (max 200). (default to 50)
    # @option opts [String] :cursor Opaque cursor from the previous response&#39;s &#x60;pagination.nextCursor&#x60;.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Boolean] :include_total When &#x60;true&#x60; (default), the response&#39;s &#x60;pagination.total&#x60; carries the count of rows matching the current filter, across all pages. Pass &#x60;false&#x60; to skip the count for very large workspaces where the per-page COUNT(*) cost matters. (default to true)
    # @return [Array<(GetUsageLogs200Response, Integer, Hash)>] GetUsageLogs200Response data, response status code and response headers
    def get_usage_logs_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BillingApi.get_usage_logs ...'
      end
      allowable_values = ["1h", "24h", "7d", "30d"]
      if @api_client.config.client_side_validation && opts[:'range'] && !allowable_values.include?(opts[:'range'])
        fail ArgumentError, "invalid value for \"range\", must be one of #{allowable_values}"
      end
      allowable_values = ["2xx", "3xx", "4xx", "5xx"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 200
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling BillingApi.get_usage_logs, must be smaller than or equal to 200.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling BillingApi.get_usage_logs, must be greater than or equal to 1.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] > 10000
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling BillingApi.get_usage_logs, must be smaller than or equal to 10000.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] < 0
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling BillingApi.get_usage_logs, must be greater than or equal to 0.'
      end

      # resource path
      local_var_path = '/v1/usage/logs'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'range'] = opts[:'range'] if !opts[:'range'].nil?
      query_params[:'operation'] = opts[:'operation'] if !opts[:'operation'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'q'] = opts[:'q'] if !opts[:'q'].nil?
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
      return_type = opts[:debug_return_type] || 'GetUsageLogs200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BillingApi.get_usage_logs",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BillingApi#get_usage_logs\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get usage summary
    # Aggregated usage over the requested `range` — tier + plan limits, quota used/remaining, next reset, a per-operation breakdown (request/error counts, error rate, avg latency), a daily timeline, status-class distribution, and range totals. Two request quotas are reported and they reset at different times: `dailyRequests` is the daily circuit breaker that stops runaway client loops (resets at `dailyResetsAt`, the next UTC midnight) and `monthlyRequests` is the billing quota (resets at `resetsAt`). `null` limits mean unlimited on that dimension. `spendCap` reports the monthly cap on spend beyond the quota (set it with `PUT /v1/usage/spend-cap`).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :range Aggregation window ending now. (default to '30d')
    # @return [GetUsageSummary200Response]
    def get_usage_summary(opts = {})
      data, _status_code, _headers = get_usage_summary_with_http_info(opts)
      data
    end

    # Get usage summary
    # Aggregated usage over the requested &#x60;range&#x60; — tier + plan limits, quota used/remaining, next reset, a per-operation breakdown (request/error counts, error rate, avg latency), a daily timeline, status-class distribution, and range totals. Two request quotas are reported and they reset at different times: &#x60;dailyRequests&#x60; is the daily circuit breaker that stops runaway client loops (resets at &#x60;dailyResetsAt&#x60;, the next UTC midnight) and &#x60;monthlyRequests&#x60; is the billing quota (resets at &#x60;resetsAt&#x60;). &#x60;null&#x60; limits mean unlimited on that dimension. &#x60;spendCap&#x60; reports the monthly cap on spend beyond the quota (set it with &#x60;PUT /v1/usage/spend-cap&#x60;).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :range Aggregation window ending now. (default to '30d')
    # @return [Array<(GetUsageSummary200Response, Integer, Hash)>] GetUsageSummary200Response data, response status code and response headers
    def get_usage_summary_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BillingApi.get_usage_summary ...'
      end
      allowable_values = ["7d", "30d", "90d"]
      if @api_client.config.client_side_validation && opts[:'range'] && !allowable_values.include?(opts[:'range'])
        fail ArgumentError, "invalid value for \"range\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/usage/summary'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'range'] = opts[:'range'] if !opts[:'range'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetUsageSummary200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BillingApi.get_usage_summary",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BillingApi#get_usage_summary\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get tier and quota
    # Lightweight current-tier snapshot for status badges and quota meters — plan limits (daily requests, monthly requests, daily AI requests, dynamic-pricing listings), the amount used, the amount remaining, and the next reset. Two request quotas are reported and they reset at different times: `dailyRequests` is the daily circuit breaker that stops runaway client loops (resets at `dailyResetsAt`, the next UTC midnight) and `monthlyRequests` is the billing quota (resets at `resetsAt`). Exceeding the daily cap returns 429 `daily_limit_exceeded`; exceeding the monthly one returns 429 `rate_limit_exceeded`. `null` limits mean unlimited on that dimension. `billingUnit` and `billable` say whether the workspace is billed per listing or per room and the count in that unit (as on `GET /v1/billing`).
    # @param [Hash] opts the optional parameters
    # @return [GetUsageTier200Response]
    def get_usage_tier(opts = {})
      data, _status_code, _headers = get_usage_tier_with_http_info(opts)
      data
    end

    # Get tier and quota
    # Lightweight current-tier snapshot for status badges and quota meters — plan limits (daily requests, monthly requests, daily AI requests, dynamic-pricing listings), the amount used, the amount remaining, and the next reset. Two request quotas are reported and they reset at different times: &#x60;dailyRequests&#x60; is the daily circuit breaker that stops runaway client loops (resets at &#x60;dailyResetsAt&#x60;, the next UTC midnight) and &#x60;monthlyRequests&#x60; is the billing quota (resets at &#x60;resetsAt&#x60;). Exceeding the daily cap returns 429 &#x60;daily_limit_exceeded&#x60;; exceeding the monthly one returns 429 &#x60;rate_limit_exceeded&#x60;. &#x60;null&#x60; limits mean unlimited on that dimension. &#x60;billingUnit&#x60; and &#x60;billable&#x60; say whether the workspace is billed per listing or per room and the count in that unit (as on &#x60;GET /v1/billing&#x60;).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetUsageTier200Response, Integer, Hash)>] GetUsageTier200Response data, response status code and response headers
    def get_usage_tier_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BillingApi.get_usage_tier ...'
      end
      # resource path
      local_var_path = '/v1/usage/tier'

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
      return_type = opts[:debug_return_type] || 'GetUsageTier200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BillingApi.get_usage_tier",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BillingApi#get_usage_tier\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the monthly spend cap
    # Set, change or remove (`null`) the hard monthly cap on what the account spends on requests beyond its plan's included quota (billed from credits at $1 per 1,000 requests). Once this month's overage spend reaches the cap, requests past the quota get `402 spend_cap_reached` until the cap is raised or removed, or the month resets (UTC). Usage, billing, Connect and webhook deliveries are never blocked, so this call always works, even with the cap reached. A new cap applies within a minute. The cap covers the account and all its sub-workspaces; the account owner is emailed at 80% and 100% of it. `0` allows no spend beyond the quota. Also settable in Dashboard → Billing.
    # @param set_usage_spend_cap_request [SetUsageSpendCapRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SpendCap]
    def set_usage_spend_cap(set_usage_spend_cap_request, opts = {})
      data, _status_code, _headers = set_usage_spend_cap_with_http_info(set_usage_spend_cap_request, opts)
      data
    end

    # Set the monthly spend cap
    # Set, change or remove (&#x60;null&#x60;) the hard monthly cap on what the account spends on requests beyond its plan&#39;s included quota (billed from credits at $1 per 1,000 requests). Once this month&#39;s overage spend reaches the cap, requests past the quota get &#x60;402 spend_cap_reached&#x60; until the cap is raised or removed, or the month resets (UTC). Usage, billing, Connect and webhook deliveries are never blocked, so this call always works, even with the cap reached. A new cap applies within a minute. The cap covers the account and all its sub-workspaces; the account owner is emailed at 80% and 100% of it. &#x60;0&#x60; allows no spend beyond the quota. Also settable in Dashboard → Billing.
    # @param set_usage_spend_cap_request [SetUsageSpendCapRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SpendCap, Integer, Hash)>] SpendCap data, response status code and response headers
    def set_usage_spend_cap_with_http_info(set_usage_spend_cap_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: BillingApi.set_usage_spend_cap ...'
      end
      # verify the required parameter 'set_usage_spend_cap_request' is set
      if @api_client.config.client_side_validation && set_usage_spend_cap_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_usage_spend_cap_request' when calling BillingApi.set_usage_spend_cap"
      end
      # resource path
      local_var_path = '/v1/usage/spend-cap'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_usage_spend_cap_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SpendCap'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"BillingApi.set_usage_spend_cap",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: BillingApi#set_usage_spend_cap\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
