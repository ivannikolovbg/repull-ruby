=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class TransactionsApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Download the original payout statement
    # Downloads the channel's ORIGINAL payout statement — the authoritative settlement record a host reconciles against — for a payout transaction. `{id}` is the payout `transactionId` (e.g. `booking_payout_5463377687_bank_transfer`). Repull serves the stored bytes itself (no channel session), so unlike the channel's own link it never expires or leaks a session. PDF by default; pass `?format=csv` for the CSV remittance. Returns `404` when no statement was captured for the payout (e.g. an upcoming payout, or a channel that has none). A statement is the channel's original document and cannot be redacted, so it is served only when every booking it lists is on an active listing: `404 not_found` when the payout paid only bookings on listings inactive in Repull (the ledger does not serve that payout either), and `403 listing_inactive` (with `reason: \"statement_covers_inactive_listings\"`) when it also paid some on active listings (the ledger shows those only).
    # @param id [String] The payout transaction id (&#x60;transactionId&#x60;).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :format Statement format. (default to 'pdf')
    # @return [File]
    def get_transaction_statement(id, opts = {})
      data, _status_code, _headers = get_transaction_statement_with_http_info(id, opts)
      data
    end

    # Download the original payout statement
    # Downloads the channel&#39;s ORIGINAL payout statement — the authoritative settlement record a host reconciles against — for a payout transaction. &#x60;{id}&#x60; is the payout &#x60;transactionId&#x60; (e.g. &#x60;booking_payout_5463377687_bank_transfer&#x60;). Repull serves the stored bytes itself (no channel session), so unlike the channel&#39;s own link it never expires or leaks a session. PDF by default; pass &#x60;?format&#x3D;csv&#x60; for the CSV remittance. Returns &#x60;404&#x60; when no statement was captured for the payout (e.g. an upcoming payout, or a channel that has none). A statement is the channel&#39;s original document and cannot be redacted, so it is served only when every booking it lists is on an active listing: &#x60;404 not_found&#x60; when the payout paid only bookings on listings inactive in Repull (the ledger does not serve that payout either), and &#x60;403 listing_inactive&#x60; (with &#x60;reason: \&quot;statement_covers_inactive_listings\&quot;&#x60;) when it also paid some on active listings (the ledger shows those only).
    # @param id [String] The payout transaction id (&#x60;transactionId&#x60;).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :format Statement format. (default to 'pdf')
    # @return [Array<(File, Integer, Hash)>] File data, response status code and response headers
    def get_transaction_statement_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: TransactionsApi.get_transaction_statement ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling TransactionsApi.get_transaction_statement"
      end
      allowable_values = ["pdf", "csv"]
      if @api_client.config.client_side_validation && opts[:'format'] && !allowable_values.include?(opts[:'format'])
        fail ArgumentError, "invalid value for \"format\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/transactions/{id}/statement'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'format'] = opts[:'format'] if !opts[:'format'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/pdf', 'text/csv', 'application/json']) unless header_params['Accept']
      header_params[:'X-Schema'] = opts[:'x_schema'] if !opts[:'x_schema'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'File'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"TransactionsApi.get_transaction_statement",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: TransactionsApi#get_transaction_statement\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List transactions & payments (unified ledger)
    # Every channel's money in one ledger: payouts that reached the host, the lines each payout paid (reservations, adjustments, resolutions, cancellation fees), reservation charges, refunds, unpaid lines and Expedia invoices — across Airbnb, Booking.com, Vrbo and Expedia. This is the one transactions read: the per-channel `/v1/channels/{airbnb,booking,vrbo,expedia}/transactions` endpoints are deprecated and return the same rows in their old shapes.  **Platform.** Each row carries a normalized `platform` — `booking` always means Booking.com however the account was connected (official API or extranet); there is no `booking_extranet`, and `?platform=booking` matches all of them. A property on the official connection only (no Extranet login) has one row per booking payout as Booking.com's Payments API reports it — `transactionId` `booking_api_<reservation number>`, `type: \"Payout\"`, `amount` the net payout, `grossAmount`, `fees.commission`, `fees.serviceFee` (payment charge), `payout.payoutId` the bank-transfer reference, status `COMPLETED` (paid) or `UPCOMING` (scheduled); cancelled bookings and bookings the guest pays at the property have no payout row. With the Extranet login connected, the Extranet payout import keeps the booking and carries the same Payments API numbers in `bookingPaymentsApi`.  **Channel fields.** Every row carries `details` with one block per channel — `airbnb`, `booking`, `vrbo`, `expedia` — and only the row's own channel is set (the others are `null`): Airbnb's host service fee, cleaning fee, guest, nights and line position; Booking.com's commission, payments service fee, statement and Payments API breakdown; Vrbo's property number, guest and bank account; Expedia's payment method and invoice balance. `account` is the connected account the row belongs to, the same block as on reservations and webhooks.  **Payouts.** A payout row's `amount` is the net the host received; the lines it paid share its `payout.payoutId` (group on it to reconcile a deposit). Airbnb and Vrbo lines sum to their payout exactly. `status`: `COMPLETED` (paid out), `RELEASED` (Airbnb released it, not paid out yet — the payout is held or accumulating) or `UPCOMING` (not released yet).  **Order and paging.** Newest first by the row's filed date (its payout's date when settled), then by channel, each payout followed by its lines. Cursor-paginated; `pagination.total` counts every row the filters match (`include_total=false` to skip it). `dataFreshness` says when each connected account's ledger was last refreshed; refresh with `POST /v1/transactions/refresh`.  Nothing about a listing that is inactive in Repull (not billed) is served — no rows, no counts, no totals: rows on inactive listings are left out; a payout whose lines are all on inactive listings is left out; a payout that also paid active listings shows only those lines, and its `amount` / `payout.paidOutAmount` are their sum, not the bank transfer. A row tied to no listing (an account-level adjustment) is served only when its account has an active listing. A payout statement that lists a booking not served is not linked (`payout.statementUnavailableReason: \"covers_inactive_listings\"`), and an Expedia property that sells an inactive listing is not served (its statements cannot be redacted). Activate the listings to see their rows.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :platform Filter to one channel: &#x60;airbnb&#x60;, &#x60;booking&#x60; (Booking.com, however connected), &#x60;vrbo&#x60; or &#x60;expedia&#x60;. Omit for all channels.
    # @option opts [String] :account One connected account, &#x60;provider:externalAccountId&#x60; — as in &#x60;account&#x60; on each row: &#x60;airbnb:&lt;host id&gt;&#x60;, &#x60;booking:&lt;hotel id&gt;&#x60;, &#x60;booking_extranet:&lt;account id&gt;&#x60;, &#x60;vrbo:&lt;account id&gt;&#x60;, &#x60;expedia:&lt;property id&gt;&#x60;. Implies its platform.
    # @option opts [String] :account_id The same as &#x60;account&#x60;. A bare id (e.g. an Airbnb host id, as &#x60;/v1/channels/airbnb/transactions&#x60; took it) needs &#x60;platform&#x60;.
    # @option opts [Date] :start_date Inclusive lower bound on the row&#39;s filed date — its payout&#39;s date when settled, its own date otherwise. YYYY-MM-DD.
    # @option opts [Date] :end_date Inclusive upper bound, as &#x60;start_date&#x60;.
    # @option opts [String] :status &#x60;COMPLETED&#x60;, &#x60;RELEASED&#x60; or &#x60;UPCOMING&#x60; (any case). Any other value matches the stored status exactly, as this filter did before.
    # @option opts [String] :type Transaction type, any case — e.g. &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Adjustment&#x60;, &#x60;Resolution Payout&#x60;, &#x60;Refund&#x60;, &#x60;Invoice&#x60;.
    # @option opts [Boolean] :is_payout When &#x60;true&#x60;, only payout rows (money that reached the host); &#x60;false&#x60; leaves them out.
    # @option opts [String] :payout_id One payout: its payout row and every line it paid.
    # @option opts [String] :confirmation_code Every row for one reservation — each installment, adjustment and resolution — by the channel&#39;s confirmation code.
    # @option opts [Integer] :limit Page size (default 100, max 500).
    # @option opts [String] :cursor Opaque pagination cursor from a previous &#x60;pagination.nextCursor&#x60;.
    # @option opts [Boolean] :include_total &#x60;false&#x60; skips counting &#x60;pagination.total&#x60;. Default &#x60;true&#x60;. (default to true)
    # @return [ListTransactions200Response]
    def list_transactions(opts = {})
      data, _status_code, _headers = list_transactions_with_http_info(opts)
      data
    end

    # List transactions &amp; payments (unified ledger)
    # Every channel&#39;s money in one ledger: payouts that reached the host, the lines each payout paid (reservations, adjustments, resolutions, cancellation fees), reservation charges, refunds, unpaid lines and Expedia invoices — across Airbnb, Booking.com, Vrbo and Expedia. This is the one transactions read: the per-channel &#x60;/v1/channels/{airbnb,booking,vrbo,expedia}/transactions&#x60; endpoints are deprecated and return the same rows in their old shapes.  **Platform.** Each row carries a normalized &#x60;platform&#x60; — &#x60;booking&#x60; always means Booking.com however the account was connected (official API or extranet); there is no &#x60;booking_extranet&#x60;, and &#x60;?platform&#x3D;booking&#x60; matches all of them. A property on the official connection only (no Extranet login) has one row per booking payout as Booking.com&#39;s Payments API reports it — &#x60;transactionId&#x60; &#x60;booking_api_&lt;reservation number&gt;&#x60;, &#x60;type: \&quot;Payout\&quot;&#x60;, &#x60;amount&#x60; the net payout, &#x60;grossAmount&#x60;, &#x60;fees.commission&#x60;, &#x60;fees.serviceFee&#x60; (payment charge), &#x60;payout.payoutId&#x60; the bank-transfer reference, status &#x60;COMPLETED&#x60; (paid) or &#x60;UPCOMING&#x60; (scheduled); cancelled bookings and bookings the guest pays at the property have no payout row. With the Extranet login connected, the Extranet payout import keeps the booking and carries the same Payments API numbers in &#x60;bookingPaymentsApi&#x60;.  **Channel fields.** Every row carries &#x60;details&#x60; with one block per channel — &#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;vrbo&#x60;, &#x60;expedia&#x60; — and only the row&#39;s own channel is set (the others are &#x60;null&#x60;): Airbnb&#39;s host service fee, cleaning fee, guest, nights and line position; Booking.com&#39;s commission, payments service fee, statement and Payments API breakdown; Vrbo&#39;s property number, guest and bank account; Expedia&#39;s payment method and invoice balance. &#x60;account&#x60; is the connected account the row belongs to, the same block as on reservations and webhooks.  **Payouts.** A payout row&#39;s &#x60;amount&#x60; is the net the host received; the lines it paid share its &#x60;payout.payoutId&#x60; (group on it to reconcile a deposit). Airbnb and Vrbo lines sum to their payout exactly. &#x60;status&#x60;: &#x60;COMPLETED&#x60; (paid out), &#x60;RELEASED&#x60; (Airbnb released it, not paid out yet — the payout is held or accumulating) or &#x60;UPCOMING&#x60; (not released yet).  **Order and paging.** Newest first by the row&#39;s filed date (its payout&#39;s date when settled), then by channel, each payout followed by its lines. Cursor-paginated; &#x60;pagination.total&#x60; counts every row the filters match (&#x60;include_total&#x3D;false&#x60; to skip it). &#x60;dataFreshness&#x60; says when each connected account&#39;s ledger was last refreshed; refresh with &#x60;POST /v1/transactions/refresh&#x60;.  Nothing about a listing that is inactive in Repull (not billed) is served — no rows, no counts, no totals: rows on inactive listings are left out; a payout whose lines are all on inactive listings is left out; a payout that also paid active listings shows only those lines, and its &#x60;amount&#x60; / &#x60;payout.paidOutAmount&#x60; are their sum, not the bank transfer. A row tied to no listing (an account-level adjustment) is served only when its account has an active listing. A payout statement that lists a booking not served is not linked (&#x60;payout.statementUnavailableReason: \&quot;covers_inactive_listings\&quot;&#x60;), and an Expedia property that sells an inactive listing is not served (its statements cannot be redacted). Activate the listings to see their rows.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :platform Filter to one channel: &#x60;airbnb&#x60;, &#x60;booking&#x60; (Booking.com, however connected), &#x60;vrbo&#x60; or &#x60;expedia&#x60;. Omit for all channels.
    # @option opts [String] :account One connected account, &#x60;provider:externalAccountId&#x60; — as in &#x60;account&#x60; on each row: &#x60;airbnb:&lt;host id&gt;&#x60;, &#x60;booking:&lt;hotel id&gt;&#x60;, &#x60;booking_extranet:&lt;account id&gt;&#x60;, &#x60;vrbo:&lt;account id&gt;&#x60;, &#x60;expedia:&lt;property id&gt;&#x60;. Implies its platform.
    # @option opts [String] :account_id The same as &#x60;account&#x60;. A bare id (e.g. an Airbnb host id, as &#x60;/v1/channels/airbnb/transactions&#x60; took it) needs &#x60;platform&#x60;.
    # @option opts [Date] :start_date Inclusive lower bound on the row&#39;s filed date — its payout&#39;s date when settled, its own date otherwise. YYYY-MM-DD.
    # @option opts [Date] :end_date Inclusive upper bound, as &#x60;start_date&#x60;.
    # @option opts [String] :status &#x60;COMPLETED&#x60;, &#x60;RELEASED&#x60; or &#x60;UPCOMING&#x60; (any case). Any other value matches the stored status exactly, as this filter did before.
    # @option opts [String] :type Transaction type, any case — e.g. &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Adjustment&#x60;, &#x60;Resolution Payout&#x60;, &#x60;Refund&#x60;, &#x60;Invoice&#x60;.
    # @option opts [Boolean] :is_payout When &#x60;true&#x60;, only payout rows (money that reached the host); &#x60;false&#x60; leaves them out.
    # @option opts [String] :payout_id One payout: its payout row and every line it paid.
    # @option opts [String] :confirmation_code Every row for one reservation — each installment, adjustment and resolution — by the channel&#39;s confirmation code.
    # @option opts [Integer] :limit Page size (default 100, max 500).
    # @option opts [String] :cursor Opaque pagination cursor from a previous &#x60;pagination.nextCursor&#x60;.
    # @option opts [Boolean] :include_total &#x60;false&#x60; skips counting &#x60;pagination.total&#x60;. Default &#x60;true&#x60;. (default to true)
    # @return [Array<(ListTransactions200Response, Integer, Hash)>] ListTransactions200Response data, response status code and response headers
    def list_transactions_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: TransactionsApi.list_transactions ...'
      end
      allowable_values = ["airbnb", "booking", "vrbo", "expedia"]
      if @api_client.config.client_side_validation && opts[:'platform'] && !allowable_values.include?(opts[:'platform'])
        fail ArgumentError, "invalid value for \"platform\", must be one of #{allowable_values}"
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 500
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling TransactionsApi.list_transactions, must be smaller than or equal to 500.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling TransactionsApi.list_transactions, must be greater than or equal to 1.'
      end

      # resource path
      local_var_path = '/v1/transactions'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'platform'] = opts[:'platform'] if !opts[:'platform'].nil?
      query_params[:'account'] = opts[:'account'] if !opts[:'account'].nil?
      query_params[:'account_id'] = opts[:'account_id'] if !opts[:'account_id'].nil?
      query_params[:'start_date'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'end_date'] = opts[:'end_date'] if !opts[:'end_date'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?
      query_params[:'is_payout'] = opts[:'is_payout'] if !opts[:'is_payout'].nil?
      query_params[:'payout_id'] = opts[:'payout_id'] if !opts[:'payout_id'].nil?
      query_params[:'confirmation_code'] = opts[:'confirmation_code'] if !opts[:'confirmation_code'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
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
      return_type = opts[:debug_return_type] || 'ListTransactions200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"TransactionsApi.list_transactions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: TransactionsApi#list_transactions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Refresh the transactions ledger from the channels
    # Read every connected account's transactions again from its channel — or one channel (`platform`) or one account (`account` / `account_id`) — and say per account what happened. The ledger `GET /v1/transactions` serves is kept up to date automatically (Airbnb hourly, Vrbo daily, Booking.com as payouts arrive); call this after a payout you expect has not shown up yet.  Each account reports one `status`:  - `refreshed` — read now, the ledger is current (Airbnb: its transactions API, inside this request). - `queued` — a browser read of the channel's payout pages was started and takes minutes (Vrbo, Booking.com Extranet, Expedia; Expedia returns its `jobId`). Read `GET /v1/transactions` again later; `dataFreshness` moves when it lands. - `skipped` — nothing to do, with the `reason`: `updated_by_booking` (Booking.com connectivity-API hotels: Booking.com sends payout changes as they happen), `reconnect_required` (the account's connection needs to be renewed), `listing_inactive` (an Expedia property that sells a listing inactive in Repull — its statements cannot be redacted), `no_mapped_hotels`, or `time_budget` (this request ran out of time before reaching the account — refresh it alone). - `failed` — the channel refused, with its `error` (`connection_reauth_required`, `airbnb_rate_limited`, …). One account failing never stops the others.  Body and query take the same fields; all are optional. `start_date` / `end_date` bound what is read (default: the last 12 months, and every unpaid line).
    # @param [Hash] opts the optional parameters
    # @option opts [RefreshTransactionsRequest] :refresh_transactions_request 
    # @return [RefreshTransactions200Response]
    def refresh_transactions(opts = {})
      data, _status_code, _headers = refresh_transactions_with_http_info(opts)
      data
    end

    # Refresh the transactions ledger from the channels
    # Read every connected account&#39;s transactions again from its channel — or one channel (&#x60;platform&#x60;) or one account (&#x60;account&#x60; / &#x60;account_id&#x60;) — and say per account what happened. The ledger &#x60;GET /v1/transactions&#x60; serves is kept up to date automatically (Airbnb hourly, Vrbo daily, Booking.com as payouts arrive); call this after a payout you expect has not shown up yet.  Each account reports one &#x60;status&#x60;:  - &#x60;refreshed&#x60; — read now, the ledger is current (Airbnb: its transactions API, inside this request). - &#x60;queued&#x60; — a browser read of the channel&#39;s payout pages was started and takes minutes (Vrbo, Booking.com Extranet, Expedia; Expedia returns its &#x60;jobId&#x60;). Read &#x60;GET /v1/transactions&#x60; again later; &#x60;dataFreshness&#x60; moves when it lands. - &#x60;skipped&#x60; — nothing to do, with the &#x60;reason&#x60;: &#x60;updated_by_booking&#x60; (Booking.com connectivity-API hotels: Booking.com sends payout changes as they happen), &#x60;reconnect_required&#x60; (the account&#39;s connection needs to be renewed), &#x60;listing_inactive&#x60; (an Expedia property that sells a listing inactive in Repull — its statements cannot be redacted), &#x60;no_mapped_hotels&#x60;, or &#x60;time_budget&#x60; (this request ran out of time before reaching the account — refresh it alone). - &#x60;failed&#x60; — the channel refused, with its &#x60;error&#x60; (&#x60;connection_reauth_required&#x60;, &#x60;airbnb_rate_limited&#x60;, …). One account failing never stops the others.  Body and query take the same fields; all are optional. &#x60;start_date&#x60; / &#x60;end_date&#x60; bound what is read (default: the last 12 months, and every unpaid line).
    # @param [Hash] opts the optional parameters
    # @option opts [RefreshTransactionsRequest] :refresh_transactions_request 
    # @return [Array<(RefreshTransactions200Response, Integer, Hash)>] RefreshTransactions200Response data, response status code and response headers
    def refresh_transactions_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: TransactionsApi.refresh_transactions ...'
      end
      # resource path
      local_var_path = '/v1/transactions/refresh'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'refresh_transactions_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'RefreshTransactions200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"TransactionsApi.refresh_transactions",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: TransactionsApi#refresh_transactions\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
