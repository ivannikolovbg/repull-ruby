=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class CardVaultApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Delete a vaulted card
    # Wipes the card's number and security code from storage. The masked card stays (`status: \"deleted\"`), the reservation's `card.status` becomes `deleted`, and `reservation.card.deleted` fires. Reveal links already issued stop working. A second delete answers `410 card_deleted`. Free. Cards are also deleted automatically `deleteAfterDays` after check-out (`PATCH /v1/workspace/settings`).
    # @param token [String] The card token: &#x60;card.token&#x60; on &#x60;GET /v1/reservations/{id}&#x60;, or from &#x60;GET /v1/cards&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [ListCards200ResponseDataInner]
    def delete_card(token, opts = {})
      data, _status_code, _headers = delete_card_with_http_info(token, opts)
      data
    end

    # Delete a vaulted card
    # Wipes the card&#39;s number and security code from storage. The masked card stays (&#x60;status: \&quot;deleted\&quot;&#x60;), the reservation&#39;s &#x60;card.status&#x60; becomes &#x60;deleted&#x60;, and &#x60;reservation.card.deleted&#x60; fires. Reveal links already issued stop working. A second delete answers &#x60;410 card_deleted&#x60;. Free. Cards are also deleted automatically &#x60;deleteAfterDays&#x60; after check-out (&#x60;PATCH /v1/workspace/settings&#x60;).
    # @param token [String] The card token: &#x60;card.token&#x60; on &#x60;GET /v1/reservations/{id}&#x60;, or from &#x60;GET /v1/cards&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListCards200ResponseDataInner, Integer, Hash)>] ListCards200ResponseDataInner data, response status code and response headers
    def delete_card_with_http_info(token, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: CardVaultApi.delete_card ...'
      end
      # verify the required parameter 'token' is set
      if @api_client.config.client_side_validation && token.nil?
        fail ArgumentError, "Missing the required parameter 'token' when calling CardVaultApi.delete_card"
      end
      pattern = Regexp.new(/^card_[0-9A-Za-z]{24}$/)
      if @api_client.config.client_side_validation && token !~ pattern
        fail ArgumentError, "invalid value for 'token' when calling CardVaultApi.delete_card, must conform to the pattern #{pattern}."
      end

      # resource path
      local_var_path = '/v1/cards/{token}'.sub('{token}', CGI.escape(token.to_s))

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
      return_type = opts[:debug_return_type] || 'ListCards200ResponseDataInner'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"CardVaultApi.delete_card",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: CardVaultApi#delete_card\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a vaulted card
    # One card from the card vault, masked, with its reveal history (who asked for a reveal link, when, and when and from where it was opened). Never the number or security code.
    # @param token [String] The card token: &#x60;card.token&#x60; on &#x60;GET /v1/reservations/{id}&#x60;, or from &#x60;GET /v1/cards&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [GetCard200Response]
    def get_card(token, opts = {})
      data, _status_code, _headers = get_card_with_http_info(token, opts)
      data
    end

    # Get a vaulted card
    # One card from the card vault, masked, with its reveal history (who asked for a reveal link, when, and when and from where it was opened). Never the number or security code.
    # @param token [String] The card token: &#x60;card.token&#x60; on &#x60;GET /v1/reservations/{id}&#x60;, or from &#x60;GET /v1/cards&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetCard200Response, Integer, Hash)>] GetCard200Response data, response status code and response headers
    def get_card_with_http_info(token, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: CardVaultApi.get_card ...'
      end
      # verify the required parameter 'token' is set
      if @api_client.config.client_side_validation && token.nil?
        fail ArgumentError, "Missing the required parameter 'token' when calling CardVaultApi.get_card"
      end
      pattern = Regexp.new(/^card_[0-9A-Za-z]{24}$/)
      if @api_client.config.client_side_validation && token !~ pattern
        fail ArgumentError, "invalid value for 'token' when calling CardVaultApi.get_card, must conform to the pattern #{pattern}."
      end

      # resource path
      local_var_path = '/v1/cards/{token}'.sub('{token}', CGI.escape(token.to_s))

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
      return_type = opts[:debug_return_type] || 'GetCard200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"CardVaultApi.get_card",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: CardVaultApi#get_card\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get workspace settings
    # The workspace's settings. Today: the card vault (`cardVault`) — whether it is on, its status, the auto-delete window, its price and usage. A sub-workspace (`X-Workspace-Id`) reads its parent's setting.
    # @param [Hash] opts the optional parameters
    # @return [GetWorkspaceSettings200Response]
    def get_workspace_settings(opts = {})
      data, _status_code, _headers = get_workspace_settings_with_http_info(opts)
      data
    end

    # Get workspace settings
    # The workspace&#39;s settings. Today: the card vault (&#x60;cardVault&#x60;) — whether it is on, its status, the auto-delete window, its price and usage. A sub-workspace (&#x60;X-Workspace-Id&#x60;) reads its parent&#39;s setting.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetWorkspaceSettings200Response, Integer, Hash)>] GetWorkspaceSettings200Response data, response status code and response headers
    def get_workspace_settings_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: CardVaultApi.get_workspace_settings ...'
      end
      # resource path
      local_var_path = '/v1/workspace/settings'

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
      return_type = opts[:debug_return_type] || 'GetWorkspaceSettings200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"CardVaultApi.get_workspace_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: CardVaultApi#get_workspace_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List vaulted cards
    # The cards in this workspace's card vault, newest first, masked (never a number or security code). Filter by `reservationId` or `status`. Every reservation also carries its card as `card`. Needs the card vault on (`403 card_vault_disabled` otherwise).
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :reservation_id Only the cards of this reservation.
    # @option opts [String] :status Only cards in this state.
    # @option opts [Integer] :limit  (default to 50)
    # @option opts [String] :cursor The cursor from the previous page (&#x60;pagination&#x60;).
    # @return [ListCards200Response]
    def list_cards(opts = {})
      data, _status_code, _headers = list_cards_with_http_info(opts)
      data
    end

    # List vaulted cards
    # The cards in this workspace&#39;s card vault, newest first, masked (never a number or security code). Filter by &#x60;reservationId&#x60; or &#x60;status&#x60;. Every reservation also carries its card as &#x60;card&#x60;. Needs the card vault on (&#x60;403 card_vault_disabled&#x60; otherwise).
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :reservation_id Only the cards of this reservation.
    # @option opts [String] :status Only cards in this state.
    # @option opts [Integer] :limit  (default to 50)
    # @option opts [String] :cursor The cursor from the previous page (&#x60;pagination&#x60;).
    # @return [Array<(ListCards200Response, Integer, Hash)>] ListCards200Response data, response status code and response headers
    def list_cards_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: CardVaultApi.list_cards ...'
      end
      allowable_values = ["active", "deleted", "expired"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 100
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling CardVaultApi.list_cards, must be smaller than or equal to 100.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling CardVaultApi.list_cards, must be greater than or equal to 1.'
      end

      # resource path
      local_var_path = '/v1/cards'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'reservationId'] = opts[:'reservation_id'] if !opts[:'reservation_id'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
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
      return_type = opts[:debug_return_type] || 'ListCards200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"CardVaultApi.list_cards",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: CardVaultApi#list_cards\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create a one-time reveal link
    # A single-use link, valid 10 minutes, to a page on `vault.repull.dev` that shows the card number, expiry, holder and — once per card — the security code. Open it in a browser (or an iframe) and press **Show card**; after that the link answers `410`. The API never returns the card number itself. Every reveal is logged (`GET /v1/cards/{token}` → `reveals`). Free. Optional body `{ \"show\": [\"card\"] }` to leave the security code out (default `[\"card\", \"cvc\"]`).
    # @param token [String] The card token: &#x60;card.token&#x60; on &#x60;GET /v1/reservations/{id}&#x60;, or from &#x60;GET /v1/cards&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [RevealCardRequest] :reveal_card_request 
    # @return [RevealCard201Response]
    def reveal_card(token, opts = {})
      data, _status_code, _headers = reveal_card_with_http_info(token, opts)
      data
    end

    # Create a one-time reveal link
    # A single-use link, valid 10 minutes, to a page on &#x60;vault.repull.dev&#x60; that shows the card number, expiry, holder and — once per card — the security code. Open it in a browser (or an iframe) and press **Show card**; after that the link answers &#x60;410&#x60;. The API never returns the card number itself. Every reveal is logged (&#x60;GET /v1/cards/{token}&#x60; → &#x60;reveals&#x60;). Free. Optional body &#x60;{ \&quot;show\&quot;: [\&quot;card\&quot;] }&#x60; to leave the security code out (default &#x60;[\&quot;card\&quot;, \&quot;cvc\&quot;]&#x60;).
    # @param token [String] The card token: &#x60;card.token&#x60; on &#x60;GET /v1/reservations/{id}&#x60;, or from &#x60;GET /v1/cards&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [RevealCardRequest] :reveal_card_request 
    # @return [Array<(RevealCard201Response, Integer, Hash)>] RevealCard201Response data, response status code and response headers
    def reveal_card_with_http_info(token, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: CardVaultApi.reveal_card ...'
      end
      # verify the required parameter 'token' is set
      if @api_client.config.client_side_validation && token.nil?
        fail ArgumentError, "Missing the required parameter 'token' when calling CardVaultApi.reveal_card"
      end
      pattern = Regexp.new(/^card_[0-9A-Za-z]{24}$/)
      if @api_client.config.client_side_validation && token !~ pattern
        fail ArgumentError, "invalid value for 'token' when calling CardVaultApi.reveal_card, must conform to the pattern #{pattern}."
      end

      # resource path
      local_var_path = '/v1/cards/{token}/reveal'.sub('{token}', CGI.escape(token.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'reveal_card_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'RevealCard201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"CardVaultApi.reveal_card",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: CardVaultApi#reveal_card\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update workspace settings
    # Turn the card vault on or off, or set how long cards are kept after check-out.  `{ \"cardVault\": { \"enabled\": true } }` turns it on: every card that arrives on this workspace's (and its sub-workspaces') reservations from then on is tokenized, and the stored cards for current and future stays are tokenized at once (`tokenizedNow`; `GET` shows `cardsToTokenize` beforehand). **$0.03 per tokenized card**, once, on the monthly Repull invoice; reveals and deletes are free. It needs a paid Repull plan (`409 plan_required`) with a saved payment method (`409 payment_method_required`); nothing is created or billed when refused. `{ \"cardVault\": { \"enabled\": false } }` stops new tokens and charges; existing tokens stay and can still be deleted. `deleteAfterDays`: days after check-out before a card is deleted automatically (default 30, `null` = keep). Set on the parent workspace: a sub-workspace answers `403 forbidden`.
    # @param update_workspace_settings_request [UpdateWorkspaceSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [GetWorkspaceSettings200Response]
    def update_workspace_settings(update_workspace_settings_request, opts = {})
      data, _status_code, _headers = update_workspace_settings_with_http_info(update_workspace_settings_request, opts)
      data
    end

    # Update workspace settings
    # Turn the card vault on or off, or set how long cards are kept after check-out.  &#x60;{ \&quot;cardVault\&quot;: { \&quot;enabled\&quot;: true } }&#x60; turns it on: every card that arrives on this workspace&#39;s (and its sub-workspaces&#39;) reservations from then on is tokenized, and the stored cards for current and future stays are tokenized at once (&#x60;tokenizedNow&#x60;; &#x60;GET&#x60; shows &#x60;cardsToTokenize&#x60; beforehand). **$0.03 per tokenized card**, once, on the monthly Repull invoice; reveals and deletes are free. It needs a paid Repull plan (&#x60;409 plan_required&#x60;) with a saved payment method (&#x60;409 payment_method_required&#x60;); nothing is created or billed when refused. &#x60;{ \&quot;cardVault\&quot;: { \&quot;enabled\&quot;: false } }&#x60; stops new tokens and charges; existing tokens stay and can still be deleted. &#x60;deleteAfterDays&#x60;: days after check-out before a card is deleted automatically (default 30, &#x60;null&#x60; &#x3D; keep). Set on the parent workspace: a sub-workspace answers &#x60;403 forbidden&#x60;.
    # @param update_workspace_settings_request [UpdateWorkspaceSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetWorkspaceSettings200Response, Integer, Hash)>] GetWorkspaceSettings200Response data, response status code and response headers
    def update_workspace_settings_with_http_info(update_workspace_settings_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: CardVaultApi.update_workspace_settings ...'
      end
      # verify the required parameter 'update_workspace_settings_request' is set
      if @api_client.config.client_side_validation && update_workspace_settings_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_workspace_settings_request' when calling CardVaultApi.update_workspace_settings"
      end
      # resource path
      local_var_path = '/v1/workspace/settings'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_workspace_settings_request)

      # return_type
      return_type = opts[:debug_return_type] || 'GetWorkspaceSettings200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"CardVaultApi.update_workspace_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: CardVaultApi#update_workspace_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
