=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class QuotesApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Price a stay
    # Returns the full price breakdown for a stay — nightly total, length-of-stay discount, cleaning fee, pet and other fees, taxes, and the total. Works for every workspace.  `pricingSource` says what the price is based on. `website`: the workspace has a booking website, and the quote is what a guest is charged there, with the site's markup, custom fees and tax overrides. `listing`: the workspace has no booking website (and no `website_id` was sent), so the quote is the host's own price for the listing: its nightly rates, length-of-stay discount, cleaning, pet and other fees, and its taxes. A listing-based quote does not include the guest fees a channel adds on its own side, such as Airbnb's or Booking.com's service fees, so it can be lower than the price a guest sees there. `pms`: the listing is managed in a PMS that quotes its own stays (Streamline VRS), so the quote is the PMS's live price, and `provider` names the PMS.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [Integer] Repull property id — discover via &#x60;GET /v1/properties&#x60;.
    # @param check_in [Date] 
    # @param check_out [Date] 
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :guests Party size. When sent, the listing must sleep at least this many; omit it to price the stay without a capacity check.
    # @option opts [Integer] :pets  (default to 0)
    # @option opts [Integer] :website_id Which booking website to price against. Defaults to the workspace&#39;s first website; a workspace with no website gets the listing&#39;s own price (&#x60;pricingSource: listing&#x60;).
    # @return [Quote]
    def get_quote(property_id, check_in, check_out, opts = {})
      data, _status_code, _headers = get_quote_with_http_info(property_id, check_in, check_out, opts)
      data
    end

    # Price a stay
    # Returns the full price breakdown for a stay — nightly total, length-of-stay discount, cleaning fee, pet and other fees, taxes, and the total. Works for every workspace.  &#x60;pricingSource&#x60; says what the price is based on. &#x60;website&#x60;: the workspace has a booking website, and the quote is what a guest is charged there, with the site&#39;s markup, custom fees and tax overrides. &#x60;listing&#x60;: the workspace has no booking website (and no &#x60;website_id&#x60; was sent), so the quote is the host&#39;s own price for the listing: its nightly rates, length-of-stay discount, cleaning, pet and other fees, and its taxes. A listing-based quote does not include the guest fees a channel adds on its own side, such as Airbnb&#39;s or Booking.com&#39;s service fees, so it can be lower than the price a guest sees there. &#x60;pms&#x60;: the listing is managed in a PMS that quotes its own stays (Streamline VRS), so the quote is the PMS&#39;s live price, and &#x60;provider&#x60; names the PMS.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param property_id [Integer] Repull property id — discover via &#x60;GET /v1/properties&#x60;.
    # @param check_in [Date] 
    # @param check_out [Date] 
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :guests Party size. When sent, the listing must sleep at least this many; omit it to price the stay without a capacity check.
    # @option opts [Integer] :pets  (default to 0)
    # @option opts [Integer] :website_id Which booking website to price against. Defaults to the workspace&#39;s first website; a workspace with no website gets the listing&#39;s own price (&#x60;pricingSource: listing&#x60;).
    # @return [Array<(Quote, Integer, Hash)>] Quote data, response status code and response headers
    def get_quote_with_http_info(property_id, check_in, check_out, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: QuotesApi.get_quote ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling QuotesApi.get_quote"
      end
      # verify the required parameter 'check_in' is set
      if @api_client.config.client_side_validation && check_in.nil?
        fail ArgumentError, "Missing the required parameter 'check_in' when calling QuotesApi.get_quote"
      end
      # verify the required parameter 'check_out' is set
      if @api_client.config.client_side_validation && check_out.nil?
        fail ArgumentError, "Missing the required parameter 'check_out' when calling QuotesApi.get_quote"
      end
      # resource path
      local_var_path = '/v1/quotes'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'property_id'] = property_id
      query_params[:'check_in'] = check_in
      query_params[:'check_out'] = check_out
      query_params[:'guests'] = opts[:'guests'] if !opts[:'guests'].nil?
      query_params[:'pets'] = opts[:'pets'] if !opts[:'pets'].nil?
      query_params[:'website_id'] = opts[:'website_id'] if !opts[:'website_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'Quote'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"QuotesApi.get_quote",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: QuotesApi#get_quote\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
