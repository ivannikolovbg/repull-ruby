=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class ConnectApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Booking.com connectivity callback
    # Receives Booking.com's asynchronous confirmation that a property has designated Repull as its connectivity provider, and advances the Connect session. Called by Booking.com, not by integrators.
    # @param request_body [Hash<String, Object>] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def booking_connect_callback(request_body, opts = {})
      booking_connect_callback_with_http_info(request_body, opts)
      nil
    end

    # Booking.com connectivity callback
    # Receives Booking.com&#39;s asynchronous confirmation that a property has designated Repull as its connectivity provider, and advances the Connect session. Called by Booking.com, not by integrators.
    # @param request_body [Hash<String, Object>] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def booking_connect_callback_with_http_info(request_body, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.booking_connect_callback ...'
      end
      # verify the required parameter 'request_body' is set
      if @api_client.config.client_side_validation && request_body.nil?
        fail ArgumentError, "Missing the required parameter 'request_body' when calling ConnectApi.booking_connect_callback"
      end
      # resource path
      local_var_path = '/v1/connect/booking/callback'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(request_body)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.booking_connect_callback",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#booking_connect_callback\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create a multi-channel Connect picker session
    # Mints a session that lands the user on the channel picker at `connect.repull.dev/{sessionId}` instead of jumping straight to a single provider. The user picks a channel from the registry, the picker page POSTs `selectConnectProvider` to bind the choice, and the per-provider flow takes over.  Use this when you want one entry point for all 13 channels. Use `POST /v1/connect/{provider}` instead when your UI already knows which channel to connect.
    # @param create_connect_session_request [CreateConnectSessionRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ConnectSession]
    def create_connect_session(create_connect_session_request, opts = {})
      data, _status_code, _headers = create_connect_session_with_http_info(create_connect_session_request, opts)
      data
    end

    # Create a multi-channel Connect picker session
    # Mints a session that lands the user on the channel picker at &#x60;connect.repull.dev/{sessionId}&#x60; instead of jumping straight to a single provider. The user picks a channel from the registry, the picker page POSTs &#x60;selectConnectProvider&#x60; to bind the choice, and the per-provider flow takes over.  Use this when you want one entry point for all 13 channels. Use &#x60;POST /v1/connect/{provider}&#x60; instead when your UI already knows which channel to connect.
    # @param create_connect_session_request [CreateConnectSessionRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ConnectSession, Integer, Hash)>] ConnectSession data, response status code and response headers
    def create_connect_session_with_http_info(create_connect_session_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.create_connect_session ...'
      end
      # verify the required parameter 'create_connect_session_request' is set
      if @api_client.config.client_side_validation && create_connect_session_request.nil?
        fail ArgumentError, "Missing the required parameter 'create_connect_session_request' when calling ConnectApi.create_connect_session"
      end
      # resource path
      local_var_path = '/v1/connect'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(create_connect_session_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ConnectSession'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.create_connect_session",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#create_connect_session\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Connect to PMS/OTA provider
    # Establish a connection to a PMS or OTA platform. Credentials vary by provider — see docs for each provider.  Airbnb-specific: pass `redirectUrl` (where to send the user after consent) and optionally `accessType`. Three tiers: `read_only` grants read-only scopes; `messaging` (shown to hosts as \"Messaging & reviews\") grants read scopes plus message read/send and review writes (reply to guest reviews, submit host reviews — Airbnb's `reviews_write`) but NOT property management, so it can coexist with another app (e.g. an existing PMS) that already holds property management on the same Airbnb account; `full_access` — the default — grants full host scopes including the exclusive property management (only one app per Airbnb account can hold it). The response returns a hosted `url` to redirect the user to.  Booking.com: pass `redirectUrl` (no `accessType`). The response returns a hosted `url` — send the user there to select our connectivity provider in their Booking.com Extranet and paste their Hotel ID. Same response shape as Airbnb (`url`, `sessionId`, `expiresAt`, `state`).  **Returning to your app.** Every return to `redirectUrl` carries `status`, `sessionId` and your `state`, whether the host connected, cancelled, hit an error or let the session expire, so you can always tie it back to the call that started it.  PMS providers are not connected by this call: send their credentials to `POST /v1/connect/{provider}/credentials`, or start a hosted session with `POST /v1/connect`.  **PriceLabs (an app).** Pass `redirectUrl` (and optionally `state`, `locale`, `workspace`). The response returns a hosted `url` for the session's workspace: yours, the one `X-Workspace-Id` names, or a new sub-workspace when you send `workspace.name` (its id comes back as `workspaceId`). The page shows the host a key for **every listing of that workspace, including listings added later**, with the steps to paste it into PriceLabs, then waits for PriceLabs' first call and completes like every provider: redirect to `redirectUrl` (`status=connected&connectionId=…`) or the `repull:connect:completed` popup message, and `connect.session.completed`. When PriceLabs first uses the key, `account.created` is sent. To keep PriceLabs away from the rest of an account, put the listings it should price in a sub-workspace and connect PriceLabs there. To issue the key yourself (no hosted page, or only some listings) use `POST /v1/connect/pricelabs/key`.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param [Hash] opts the optional parameters
    # @option opts [CreateConnectionRequest] :create_connection_request 
    # @return [ConnectProviderSession]
    def create_connection(provider, opts = {})
      data, _status_code, _headers = create_connection_with_http_info(provider, opts)
      data
    end

    # Connect to PMS/OTA provider
    # Establish a connection to a PMS or OTA platform. Credentials vary by provider — see docs for each provider.  Airbnb-specific: pass &#x60;redirectUrl&#x60; (where to send the user after consent) and optionally &#x60;accessType&#x60;. Three tiers: &#x60;read_only&#x60; grants read-only scopes; &#x60;messaging&#x60; (shown to hosts as \&quot;Messaging &amp; reviews\&quot;) grants read scopes plus message read/send and review writes (reply to guest reviews, submit host reviews — Airbnb&#39;s &#x60;reviews_write&#x60;) but NOT property management, so it can coexist with another app (e.g. an existing PMS) that already holds property management on the same Airbnb account; &#x60;full_access&#x60; — the default — grants full host scopes including the exclusive property management (only one app per Airbnb account can hold it). The response returns a hosted &#x60;url&#x60; to redirect the user to.  Booking.com: pass &#x60;redirectUrl&#x60; (no &#x60;accessType&#x60;). The response returns a hosted &#x60;url&#x60; — send the user there to select our connectivity provider in their Booking.com Extranet and paste their Hotel ID. Same response shape as Airbnb (&#x60;url&#x60;, &#x60;sessionId&#x60;, &#x60;expiresAt&#x60;, &#x60;state&#x60;).  **Returning to your app.** Every return to &#x60;redirectUrl&#x60; carries &#x60;status&#x60;, &#x60;sessionId&#x60; and your &#x60;state&#x60;, whether the host connected, cancelled, hit an error or let the session expire, so you can always tie it back to the call that started it.  PMS providers are not connected by this call: send their credentials to &#x60;POST /v1/connect/{provider}/credentials&#x60;, or start a hosted session with &#x60;POST /v1/connect&#x60;.  **PriceLabs (an app).** Pass &#x60;redirectUrl&#x60; (and optionally &#x60;state&#x60;, &#x60;locale&#x60;, &#x60;workspace&#x60;). The response returns a hosted &#x60;url&#x60; for the session&#39;s workspace: yours, the one &#x60;X-Workspace-Id&#x60; names, or a new sub-workspace when you send &#x60;workspace.name&#x60; (its id comes back as &#x60;workspaceId&#x60;). The page shows the host a key for **every listing of that workspace, including listings added later**, with the steps to paste it into PriceLabs, then waits for PriceLabs&#39; first call and completes like every provider: redirect to &#x60;redirectUrl&#x60; (&#x60;status&#x3D;connected&amp;connectionId&#x3D;…&#x60;) or the &#x60;repull:connect:completed&#x60; popup message, and &#x60;connect.session.completed&#x60;. When PriceLabs first uses the key, &#x60;account.created&#x60; is sent. To keep PriceLabs away from the rest of an account, put the listings it should price in a sub-workspace and connect PriceLabs there. To issue the key yourself (no hosted page, or only some listings) use &#x60;POST /v1/connect/pricelabs/key&#x60;.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param [Hash] opts the optional parameters
    # @option opts [CreateConnectionRequest] :create_connection_request 
    # @return [Array<(ConnectProviderSession, Integer, Hash)>] ConnectProviderSession data, response status code and response headers
    def create_connection_with_http_info(provider, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.create_connection ...'
      end
      # verify the required parameter 'provider' is set
      if @api_client.config.client_side_validation && provider.nil?
        fail ArgumentError, "Missing the required parameter 'provider' when calling ConnectApi.create_connection"
      end
      # resource path
      local_var_path = '/v1/connect/{provider}'.sub('{provider}', CGI.escape(provider.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'create_connection_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ConnectProviderSession'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.create_connection",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#create_connection\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create a PriceLabs key (headless)
    # Issue a PriceLabs key without the hosted page, for platforms that show it in their own app. The key is for this workspace, or the one `X-Workspace-Id` names; it is returned once, in `key`, and the host pastes it into PriceLabs (add an integration, choose Repull).  - No `listingIds`: every listing of the workspace, including listings added later. Recommended, with the listings PriceLabs should price in their own sub-workspace. - `listingIds`: only those listings (they must belong to the workspace). Listings added later are not included.  The key works only inside PriceLabs; it is refused on every Repull API endpoint. The connection appears on `GET /v1/connect/pricelabs` with its `health`; `account.created` is sent when PriceLabs first uses the key. Revoke it with `DELETE /v1/connect/pricelabs?id=`.
    # @param [Hash] opts the optional parameters
    # @option opts [CreatePriceLabsKeyRequest] :create_price_labs_key_request 
    # @return [CreatePriceLabsKey201Response]
    def create_price_labs_key(opts = {})
      data, _status_code, _headers = create_price_labs_key_with_http_info(opts)
      data
    end

    # Create a PriceLabs key (headless)
    # Issue a PriceLabs key without the hosted page, for platforms that show it in their own app. The key is for this workspace, or the one &#x60;X-Workspace-Id&#x60; names; it is returned once, in &#x60;key&#x60;, and the host pastes it into PriceLabs (add an integration, choose Repull).  - No &#x60;listingIds&#x60;: every listing of the workspace, including listings added later. Recommended, with the listings PriceLabs should price in their own sub-workspace. - &#x60;listingIds&#x60;: only those listings (they must belong to the workspace). Listings added later are not included.  The key works only inside PriceLabs; it is refused on every Repull API endpoint. The connection appears on &#x60;GET /v1/connect/pricelabs&#x60; with its &#x60;health&#x60;; &#x60;account.created&#x60; is sent when PriceLabs first uses the key. Revoke it with &#x60;DELETE /v1/connect/pricelabs?id&#x3D;&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [CreatePriceLabsKeyRequest] :create_price_labs_key_request 
    # @return [Array<(CreatePriceLabsKey201Response, Integer, Hash)>] CreatePriceLabsKey201Response data, response status code and response headers
    def create_price_labs_key_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.create_price_labs_key ...'
      end
      # resource path
      local_var_path = '/v1/connect/pricelabs/key'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'create_price_labs_key_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'CreatePriceLabsKey201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.create_price_labs_key",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#create_price_labs_key\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Disconnect provider
    # Disconnect ONE connected account of a provider from this workspace. Supported for `airbnb`, `booking`, `booking-extranet-login`, `vrbo-login` and every PMS (`guesty`, `hostaway`, `hospitable`, …). `vrbo` works the same as `vrbo-login` when the workspace's Vrbo connection is a Vrbo login (sign-in); the official Vrbo connection answers `501`.  **Which account.** Pass `accountId` — for Airbnb the host id (`accounts[].externalAccountId` from `GET /v1/connect/airbnb`), for Booking.com the hotel id, for `booking-extranet-login` the login's Booking.com account id (`accounts[].externalAccountId` from `GET /v1/connect/booking-extranet-login`), for `vrbo-login` the sign-in's Vrbo account id (`accounts[].externalAccountId` from `GET /v1/connect/vrbo-login`; the old sign-in id still works until 2027-02-12). It is optional only when the workspace has exactly one account for the provider. With several and no `accountId`, the call returns `422` with the account ids in `valid_values` instead of guessing. An `accountId` that is not connected to this workspace returns `404`. Disconnecting one account leaves the others connected.  **What happens.** The account's stored authorization is removed and it stops syncing. Its listings are **deactivated**, not deleted: they stop counting toward your plan's listing limit, their data is kept, and they are returned in `listingsDeactivated`. A listing that is still connected through another account or channel stays active.  **Reconnecting.** Reconnect the same account through Connect — the same Airbnb host, Booking.com property or PMS account, in the same workspace — and the listings this disconnect deactivated are switched back on automatically. Only those: a listing that was already inactive before the disconnect (held back by your plan, unlisted on Airbnb, or switched off by you) stays inactive, and so does one you activated and deactivated again in between. Your plan's listing limit still applies: listings past it stay inactive with `inactiveReason: plan_limit`. Connecting a different account restores nothing. For a Vrbo login or a Booking.com Extranet login, activate the listings after reconnecting with `POST /v1/listings/status`.  The change is all or nothing. For Airbnb, the host can also revoke access on Airbnb's side (Account → Privacy & sharing → Connected apps); that alone does not update this workspace, so call this endpoint as well.  **Airbnb listings are released on Airbnb.** Disconnecting an Airbnb account also tells Airbnb to stop syncing each of its listings with Repull (the listing's sync setting on Airbnb goes back to unconnected), so Airbnb no longer lists Repull as the software managing them; the listings stay live on Airbnb and the host manages them there. A listing that another of your workspaces still uses through the same connected Airbnb account is left connected. Reconnecting the account connects the listings again.  **Booking.com Extranet login.** The login stops syncing, its hotels are kept but made inactive, and its listings are deactivated as above. Its connection record stays, with status `disconnected`; the response carries its `connectionId`. Sends `account.disconnected` with reason `manual_disconnect`. Nothing changes on Booking.com: the user the host invited stays in their Extranet until the host removes it there (Account → Users). To connect again, start a new Connect session.  **PMS.** A workspace has one connection per PMS, so no `accountId` is needed. Disconnecting stops syncing, clears the stored credentials and deactivates the connection's listings; nothing is deleted, and reservations and messages stay. The response also carries `connectionId`. The PMS's own webhook subscription is left in place, because the same PMS account can be connected to another workspace (such as a Repull Migrate workspace). Reconnect with a new Connect session.  Other providers return `501 not_implemented` with instructions for disconnecting on the provider's side. That answer depends only on the provider, not on your workspace: an unsupported provider returns `501` whether or not you have a connection to it. `404 not_found` on a supported provider means this workspace has no connection to it (or, with `accountId`, that the account is not connected here).  **PriceLabs (an app).** Revokes one PriceLabs connection (its key): PriceLabs loses access at once; nothing it already pushed changes and no listing is deactivated. Pass `id` (an `accounts[].id` from `GET /v1/connect/pricelabs`); it is optional only when the workspace has one connected. Sends `account.disconnected` with reason `manual_disconnect`.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id The account to disconnect: the Airbnb host id (&#x60;accounts[].externalAccountId&#x60; on &#x60;GET /v1/connect/airbnb&#x60;), the Booking.com hotel id, or for &#x60;booking-extranet-login&#x60; and &#x60;vrbo-login&#x60; the platform&#39;s account id (&#x60;accounts[].externalAccountId&#x60; on &#x60;GET /v1/connect/{provider}&#x60;). Required when the workspace has more than one connected account for the provider. Not the same as the &#x60;X-Account-Id&#x60; header.
    # @option opts [String] :id PriceLabs only: the connection to revoke (&#x60;accounts[].id&#x60; on &#x60;GET /v1/connect/pricelabs&#x60;). Required when the workspace has more than one.
    # @return [DeleteConnection200Response]
    def delete_connection(provider, opts = {})
      data, _status_code, _headers = delete_connection_with_http_info(provider, opts)
      data
    end

    # Disconnect provider
    # Disconnect ONE connected account of a provider from this workspace. Supported for &#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;booking-extranet-login&#x60;, &#x60;vrbo-login&#x60; and every PMS (&#x60;guesty&#x60;, &#x60;hostaway&#x60;, &#x60;hospitable&#x60;, …). &#x60;vrbo&#x60; works the same as &#x60;vrbo-login&#x60; when the workspace&#39;s Vrbo connection is a Vrbo login (sign-in); the official Vrbo connection answers &#x60;501&#x60;.  **Which account.** Pass &#x60;accountId&#x60; — for Airbnb the host id (&#x60;accounts[].externalAccountId&#x60; from &#x60;GET /v1/connect/airbnb&#x60;), for Booking.com the hotel id, for &#x60;booking-extranet-login&#x60; the login&#39;s Booking.com account id (&#x60;accounts[].externalAccountId&#x60; from &#x60;GET /v1/connect/booking-extranet-login&#x60;), for &#x60;vrbo-login&#x60; the sign-in&#39;s Vrbo account id (&#x60;accounts[].externalAccountId&#x60; from &#x60;GET /v1/connect/vrbo-login&#x60;; the old sign-in id still works until 2027-02-12). It is optional only when the workspace has exactly one account for the provider. With several and no &#x60;accountId&#x60;, the call returns &#x60;422&#x60; with the account ids in &#x60;valid_values&#x60; instead of guessing. An &#x60;accountId&#x60; that is not connected to this workspace returns &#x60;404&#x60;. Disconnecting one account leaves the others connected.  **What happens.** The account&#39;s stored authorization is removed and it stops syncing. Its listings are **deactivated**, not deleted: they stop counting toward your plan&#39;s listing limit, their data is kept, and they are returned in &#x60;listingsDeactivated&#x60;. A listing that is still connected through another account or channel stays active.  **Reconnecting.** Reconnect the same account through Connect — the same Airbnb host, Booking.com property or PMS account, in the same workspace — and the listings this disconnect deactivated are switched back on automatically. Only those: a listing that was already inactive before the disconnect (held back by your plan, unlisted on Airbnb, or switched off by you) stays inactive, and so does one you activated and deactivated again in between. Your plan&#39;s listing limit still applies: listings past it stay inactive with &#x60;inactiveReason: plan_limit&#x60;. Connecting a different account restores nothing. For a Vrbo login or a Booking.com Extranet login, activate the listings after reconnecting with &#x60;POST /v1/listings/status&#x60;.  The change is all or nothing. For Airbnb, the host can also revoke access on Airbnb&#39;s side (Account → Privacy &amp; sharing → Connected apps); that alone does not update this workspace, so call this endpoint as well.  **Airbnb listings are released on Airbnb.** Disconnecting an Airbnb account also tells Airbnb to stop syncing each of its listings with Repull (the listing&#39;s sync setting on Airbnb goes back to unconnected), so Airbnb no longer lists Repull as the software managing them; the listings stay live on Airbnb and the host manages them there. A listing that another of your workspaces still uses through the same connected Airbnb account is left connected. Reconnecting the account connects the listings again.  **Booking.com Extranet login.** The login stops syncing, its hotels are kept but made inactive, and its listings are deactivated as above. Its connection record stays, with status &#x60;disconnected&#x60;; the response carries its &#x60;connectionId&#x60;. Sends &#x60;account.disconnected&#x60; with reason &#x60;manual_disconnect&#x60;. Nothing changes on Booking.com: the user the host invited stays in their Extranet until the host removes it there (Account → Users). To connect again, start a new Connect session.  **PMS.** A workspace has one connection per PMS, so no &#x60;accountId&#x60; is needed. Disconnecting stops syncing, clears the stored credentials and deactivates the connection&#39;s listings; nothing is deleted, and reservations and messages stay. The response also carries &#x60;connectionId&#x60;. The PMS&#39;s own webhook subscription is left in place, because the same PMS account can be connected to another workspace (such as a Repull Migrate workspace). Reconnect with a new Connect session.  Other providers return &#x60;501 not_implemented&#x60; with instructions for disconnecting on the provider&#39;s side. That answer depends only on the provider, not on your workspace: an unsupported provider returns &#x60;501&#x60; whether or not you have a connection to it. &#x60;404 not_found&#x60; on a supported provider means this workspace has no connection to it (or, with &#x60;accountId&#x60;, that the account is not connected here).  **PriceLabs (an app).** Revokes one PriceLabs connection (its key): PriceLabs loses access at once; nothing it already pushed changes and no listing is deactivated. Pass &#x60;id&#x60; (an &#x60;accounts[].id&#x60; from &#x60;GET /v1/connect/pricelabs&#x60;); it is optional only when the workspace has one connected. Sends &#x60;account.disconnected&#x60; with reason &#x60;manual_disconnect&#x60;.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account_id The account to disconnect: the Airbnb host id (&#x60;accounts[].externalAccountId&#x60; on &#x60;GET /v1/connect/airbnb&#x60;), the Booking.com hotel id, or for &#x60;booking-extranet-login&#x60; and &#x60;vrbo-login&#x60; the platform&#39;s account id (&#x60;accounts[].externalAccountId&#x60; on &#x60;GET /v1/connect/{provider}&#x60;). Required when the workspace has more than one connected account for the provider. Not the same as the &#x60;X-Account-Id&#x60; header.
    # @option opts [String] :id PriceLabs only: the connection to revoke (&#x60;accounts[].id&#x60; on &#x60;GET /v1/connect/pricelabs&#x60;). Required when the workspace has more than one.
    # @return [Array<(DeleteConnection200Response, Integer, Hash)>] DeleteConnection200Response data, response status code and response headers
    def delete_connection_with_http_info(provider, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.delete_connection ...'
      end
      # verify the required parameter 'provider' is set
      if @api_client.config.client_side_validation && provider.nil?
        fail ArgumentError, "Missing the required parameter 'provider' when calling ConnectApi.delete_connection"
      end
      # resource path
      local_var_path = '/v1/connect/{provider}'.sub('{provider}', CGI.escape(provider.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'accountId'] = opts[:'account_id'] if !opts[:'account_id'].nil?
      query_params[:'id'] = opts[:'id'] if !opts[:'id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'DeleteConnection200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.delete_connection",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#delete_connection\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Booking.com direct-login config
    # Returns the 2FA number the host adds to their Extranet user.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] The Connect session ID (capability token).
    # @param [Hash] opts the optional parameters
    # @return [GetBookingExtranetLoginConfig200Response]
    def get_booking_extranet_login_config(session_id, opts = {})
      data, _status_code, _headers = get_booking_extranet_login_config_with_http_info(session_id, opts)
      data
    end

    # Booking.com direct-login config
    # Returns the 2FA number the host adds to their Extranet user.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] The Connect session ID (capability token).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetBookingExtranetLoginConfig200Response, Integer, Hash)>] GetBookingExtranetLoginConfig200Response data, response status code and response headers
    def get_booking_extranet_login_config_with_http_info(session_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.get_booking_extranet_login_config ...'
      end
      # verify the required parameter 'session_id' is set
      if @api_client.config.client_side_validation && session_id.nil?
        fail ArgumentError, "Missing the required parameter 'session_id' when calling ConnectApi.get_booking_extranet_login_config"
      end
      # resource path
      local_var_path = '/v1/connect/booking-extranet-login/session'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'sessionId'] = session_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetBookingExtranetLoginConfig200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.get_booking_extranet_login_config",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#get_booking_extranet_login_config\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Booking.com direct-login status
    # Live sign-in status, polled by the hosted page.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] The Connect session ID (capability token).
    # @param account_id [Integer] 
    # @param [Hash] opts the optional parameters
    # @return [GetBookingExtranetLoginStatus200Response]
    def get_booking_extranet_login_status(session_id, account_id, opts = {})
      data, _status_code, _headers = get_booking_extranet_login_status_with_http_info(session_id, account_id, opts)
      data
    end

    # Booking.com direct-login status
    # Live sign-in status, polled by the hosted page.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] The Connect session ID (capability token).
    # @param account_id [Integer] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetBookingExtranetLoginStatus200Response, Integer, Hash)>] GetBookingExtranetLoginStatus200Response data, response status code and response headers
    def get_booking_extranet_login_status_with_http_info(session_id, account_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.get_booking_extranet_login_status ...'
      end
      # verify the required parameter 'session_id' is set
      if @api_client.config.client_side_validation && session_id.nil?
        fail ArgumentError, "Missing the required parameter 'session_id' when calling ConnectApi.get_booking_extranet_login_status"
      end
      # verify the required parameter 'account_id' is set
      if @api_client.config.client_side_validation && account_id.nil?
        fail ArgumentError, "Missing the required parameter 'account_id' when calling ConnectApi.get_booking_extranet_login_status"
      end
      # resource path
      local_var_path = '/v1/connect/booking-extranet-login/status'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'sessionId'] = session_id
      query_params[:'accountId'] = account_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetBookingExtranetLoginStatus200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.get_booking_extranet_login_status",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#get_booking_extranet_login_status\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get connection status
    # Returns the current connection status for a provider, including host metadata (display name + avatar) for Airbnb so clients can render an account-level confirmation UI.  **Access level.** `accessType` says what the connection may do: `read_only`, `messaging` or `full_access` (`null` when unknown). Airbnb reports it per host on `accounts[]` (the tier each host's token was granted with) and at the top level for the host in `externalAccountId`; Vrbo per account on `GET /v1/connect/vrbo-login`, and at the top level of `GET /v1/connect/vrbo` the tier of the connection's sign-in (a Vrbo login) or of its official connection; Booking.com is always `full_access`, the Booking.com Extranet always `messaging`; a PMS is `read_only` when every `writePolicy` switch is off, else `full_access`. See the `ConnectionAccessType` schema for the meaning per provider.  **PriceLabs (an app).** `accounts[]` lists every PriceLabs connection of the workspace (each one key), with `scope`, `listingCount`, `keyMasked` and `health`: `status` (`active`, `idle`, `failing`, `never_connected`), last request, last successful price push, pushes per day for 7 days, error rates and the latest errors. Revoked ones stay listed as `disconnected` with `health: null`. `externalAccountId` is `null` (PriceLabs has no account id to give us); `id` is the connection.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param [Hash] opts the optional parameters
    # @return [ConnectStatus]
    def get_connect_status(provider, opts = {})
      data, _status_code, _headers = get_connect_status_with_http_info(provider, opts)
      data
    end

    # Get connection status
    # Returns the current connection status for a provider, including host metadata (display name + avatar) for Airbnb so clients can render an account-level confirmation UI.  **Access level.** &#x60;accessType&#x60; says what the connection may do: &#x60;read_only&#x60;, &#x60;messaging&#x60; or &#x60;full_access&#x60; (&#x60;null&#x60; when unknown). Airbnb reports it per host on &#x60;accounts[]&#x60; (the tier each host&#39;s token was granted with) and at the top level for the host in &#x60;externalAccountId&#x60;; Vrbo per account on &#x60;GET /v1/connect/vrbo-login&#x60;, and at the top level of &#x60;GET /v1/connect/vrbo&#x60; the tier of the connection&#39;s sign-in (a Vrbo login) or of its official connection; Booking.com is always &#x60;full_access&#x60;, the Booking.com Extranet always &#x60;messaging&#x60;; a PMS is &#x60;read_only&#x60; when every &#x60;writePolicy&#x60; switch is off, else &#x60;full_access&#x60;. See the &#x60;ConnectionAccessType&#x60; schema for the meaning per provider.  **PriceLabs (an app).** &#x60;accounts[]&#x60; lists every PriceLabs connection of the workspace (each one key), with &#x60;scope&#x60;, &#x60;listingCount&#x60;, &#x60;keyMasked&#x60; and &#x60;health&#x60;: &#x60;status&#x60; (&#x60;active&#x60;, &#x60;idle&#x60;, &#x60;failing&#x60;, &#x60;never_connected&#x60;), last request, last successful price push, pushes per day for 7 days, error rates and the latest errors. Revoked ones stay listed as &#x60;disconnected&#x60; with &#x60;health: null&#x60;. &#x60;externalAccountId&#x60; is &#x60;null&#x60; (PriceLabs has no account id to give us); &#x60;id&#x60; is the connection.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param [Hash] opts the optional parameters
    # @return [Array<(ConnectStatus, Integer, Hash)>] ConnectStatus data, response status code and response headers
    def get_connect_status_with_http_info(provider, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.get_connect_status ...'
      end
      # verify the required parameter 'provider' is set
      if @api_client.config.client_side_validation && provider.nil?
        fail ArgumentError, "Missing the required parameter 'provider' when calling ConnectApi.get_connect_status"
      end
      # resource path
      local_var_path = '/v1/connect/{provider}'.sub('{provider}', CGI.escape(provider.to_s))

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
      return_type = opts[:debug_return_type] || 'ConnectStatus'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.get_connect_status",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#get_connect_status\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get what the app may change in a PMS
    # Returns the connection's write policy: whether the app may open and close nights, change prices and minimum stay in the PMS, and whether bookings may be created or changed there from the booking website, the dashboard or the reservations API.  Hotel PMSs (Cloudbeds, Mews) start with every calendar switch off — the PMS owns its room inventory. Every other PMS starts with everything on. PMS connections only.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param [Hash] opts the optional parameters
    # @return [GetConnectWritePolicy200Response]
    def get_connect_write_policy(provider, opts = {})
      data, _status_code, _headers = get_connect_write_policy_with_http_info(provider, opts)
      data
    end

    # Get what the app may change in a PMS
    # Returns the connection&#39;s write policy: whether the app may open and close nights, change prices and minimum stay in the PMS, and whether bookings may be created or changed there from the booking website, the dashboard or the reservations API.  Hotel PMSs (Cloudbeds, Mews) start with every calendar switch off — the PMS owns its room inventory. Every other PMS starts with everything on. PMS connections only.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetConnectWritePolicy200Response, Integer, Hash)>] GetConnectWritePolicy200Response data, response status code and response headers
    def get_connect_write_policy_with_http_info(provider, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.get_connect_write_policy ...'
      end
      # verify the required parameter 'provider' is set
      if @api_client.config.client_side_validation && provider.nil?
        fail ArgumentError, "Missing the required parameter 'provider' when calling ConnectApi.get_connect_write_policy"
      end
      # resource path
      local_var_path = '/v1/connect/{provider}/write-policy'.sub('{provider}', CGI.escape(provider.to_s))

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
      return_type = opts[:debug_return_type] || 'GetConnectWritePolicy200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.get_connect_write_policy",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#get_connect_write_policy\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Expedia sign-in status
    # Live state of an Expedia sign-in started with `POST /v1/connect/expedia-login/session`. `needsCode: true` means Expedia sent a code: the sign-in code it emails to the login (`codeKind: sign_in`, status `awaiting_otp`), or a step-up verification code by text or email (`codeKind: mfa`, status `awaiting_mfa`, `codeSentTo` / `codeChannel` say where). Send it to `POST /v1/connect/expedia-login/code`. On `active` the session moves to unit mapping (`awaitingMapping: true`), or completes when it was opened with `mapping: api` (`completed: true`); the connection is then `expedia:{accountId}` on `GET /v1/connect`.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] The Connect session ID (capability token).
    # @param account_id [Integer] 
    # @param [Hash] opts the optional parameters
    # @return [GetExpediaLoginStatus200Response]
    def get_expedia_login_status(session_id, account_id, opts = {})
      data, _status_code, _headers = get_expedia_login_status_with_http_info(session_id, account_id, opts)
      data
    end

    # Expedia sign-in status
    # Live state of an Expedia sign-in started with &#x60;POST /v1/connect/expedia-login/session&#x60;. &#x60;needsCode: true&#x60; means Expedia sent a code: the sign-in code it emails to the login (&#x60;codeKind: sign_in&#x60;, status &#x60;awaiting_otp&#x60;), or a step-up verification code by text or email (&#x60;codeKind: mfa&#x60;, status &#x60;awaiting_mfa&#x60;, &#x60;codeSentTo&#x60; / &#x60;codeChannel&#x60; say where). Send it to &#x60;POST /v1/connect/expedia-login/code&#x60;. On &#x60;active&#x60; the session moves to unit mapping (&#x60;awaitingMapping: true&#x60;), or completes when it was opened with &#x60;mapping: api&#x60; (&#x60;completed: true&#x60;); the connection is then &#x60;expedia:{accountId}&#x60; on &#x60;GET /v1/connect&#x60;.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] The Connect session ID (capability token).
    # @param account_id [Integer] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetExpediaLoginStatus200Response, Integer, Hash)>] GetExpediaLoginStatus200Response data, response status code and response headers
    def get_expedia_login_status_with_http_info(session_id, account_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.get_expedia_login_status ...'
      end
      # verify the required parameter 'session_id' is set
      if @api_client.config.client_side_validation && session_id.nil?
        fail ArgumentError, "Missing the required parameter 'session_id' when calling ConnectApi.get_expedia_login_status"
      end
      # verify the required parameter 'account_id' is set
      if @api_client.config.client_side_validation && account_id.nil?
        fail ArgumentError, "Missing the required parameter 'account_id' when calling ConnectApi.get_expedia_login_status"
      end
      # resource path
      local_var_path = '/v1/connect/expedia-login/status'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'sessionId'] = session_id
      query_params[:'accountId'] = account_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetExpediaLoginStatus200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.get_expedia_login_status",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#get_expedia_login_status\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # PriceLabs session status
    # Where a hosted PriceLabs session stands: `pending` (no key issued yet), `waiting` (the key is shown, PriceLabs has not called yet), `connected` (PriceLabs has called with the key; the session is complete) or `expired`. Called by the hosted Connect page while it waits. No API key — the session ID is the capability token.
    # @param session_id [String] 
    # @param [Hash] opts the optional parameters
    # @return [GetPriceLabsSessionStatus200Response]
    def get_price_labs_session_status(session_id, opts = {})
      data, _status_code, _headers = get_price_labs_session_status_with_http_info(session_id, opts)
      data
    end

    # PriceLabs session status
    # Where a hosted PriceLabs session stands: &#x60;pending&#x60; (no key issued yet), &#x60;waiting&#x60; (the key is shown, PriceLabs has not called yet), &#x60;connected&#x60; (PriceLabs has called with the key; the session is complete) or &#x60;expired&#x60;. Called by the hosted Connect page while it waits. No API key — the session ID is the capability token.
    # @param session_id [String] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetPriceLabsSessionStatus200Response, Integer, Hash)>] GetPriceLabsSessionStatus200Response data, response status code and response headers
    def get_price_labs_session_status_with_http_info(session_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.get_price_labs_session_status ...'
      end
      # verify the required parameter 'session_id' is set
      if @api_client.config.client_side_validation && session_id.nil?
        fail ArgumentError, "Missing the required parameter 'session_id' when calling ConnectApi.get_price_labs_session_status"
      end
      # resource path
      local_var_path = '/v1/connect/pricelabs/session'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'sessionId'] = session_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetPriceLabsSessionStatus200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.get_price_labs_session_status",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#get_price_labs_session_status\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Import progress of the session's Vrbo account
    # After the mapping is confirmed: `importing` (upcoming bookings and the last 30 days of messages) → `importing_history` (the rest of the account, in the background) → `imported`.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] 
    # @param [Hash] opts the optional parameters
    # @return [VrboImportStatus]
    def get_vrbo_connect_import(session_id, opts = {})
      data, _status_code, _headers = get_vrbo_connect_import_with_http_info(session_id, opts)
      data
    end

    # Import progress of the session&#39;s Vrbo account
    # After the mapping is confirmed: &#x60;importing&#x60; (upcoming bookings and the last 30 days of messages) → &#x60;importing_history&#x60; (the rest of the account, in the background) → &#x60;imported&#x60;.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(VrboImportStatus, Integer, Hash)>] VrboImportStatus data, response status code and response headers
    def get_vrbo_connect_import_with_http_info(session_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.get_vrbo_connect_import ...'
      end
      # verify the required parameter 'session_id' is set
      if @api_client.config.client_side_validation && session_id.nil?
        fail ArgumentError, "Missing the required parameter 'session_id' when calling ConnectApi.get_vrbo_connect_import"
      end
      # resource path
      local_var_path = '/v1/connect/vrbo-login/session'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'sessionId'] = session_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'VrboImportStatus'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.get_vrbo_connect_import",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#get_vrbo_connect_import\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Connect Booking.com by inviting a user
    # Generates the user the host invites in their Extranet; progress is read from the status route.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param invite_booking_extranet_user_request [InviteBookingExtranetUserRequest] 
    # @param [Hash] opts the optional parameters
    # @return [InviteBookingExtranetUser200Response]
    def invite_booking_extranet_user(invite_booking_extranet_user_request, opts = {})
      data, _status_code, _headers = invite_booking_extranet_user_with_http_info(invite_booking_extranet_user_request, opts)
      data
    end

    # Connect Booking.com by inviting a user
    # Generates the user the host invites in their Extranet; progress is read from the status route.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param invite_booking_extranet_user_request [InviteBookingExtranetUserRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(InviteBookingExtranetUser200Response, Integer, Hash)>] InviteBookingExtranetUser200Response data, response status code and response headers
    def invite_booking_extranet_user_with_http_info(invite_booking_extranet_user_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.invite_booking_extranet_user ...'
      end
      # verify the required parameter 'invite_booking_extranet_user_request' is set
      if @api_client.config.client_side_validation && invite_booking_extranet_user_request.nil?
        fail ArgumentError, "Missing the required parameter 'invite_booking_extranet_user_request' when calling ConnectApi.invite_booking_extranet_user"
      end
      # resource path
      local_var_path = '/v1/connect/booking-extranet-login/invite'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(invite_booking_extranet_user_request)

      # return_type
      return_type = opts[:debug_return_type] || 'InviteBookingExtranetUser200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.invite_booking_extranet_user",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#invite_booking_extranet_user\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Booking.com rooms imported for a Connect session
    # Returns the rooms imported from the Booking.com hotel claimed in this Connect session, plus the customer's listing options for the mapping dropdowns. Hosted-picker pages poll this endpoint every ~2s after `verifyBookingHotel` succeeds; once rooms appear the page transitions to the mapping UI.  No API key required — the `sessionId` query param is the capability token.
    # @param session_id [String] The Connect session ID returned by &#x60;createConnectSession&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [BookingConnectRoomsResponse]
    def list_connect_booking_rooms(session_id, opts = {})
      data, _status_code, _headers = list_connect_booking_rooms_with_http_info(session_id, opts)
      data
    end

    # List Booking.com rooms imported for a Connect session
    # Returns the rooms imported from the Booking.com hotel claimed in this Connect session, plus the customer&#39;s listing options for the mapping dropdowns. Hosted-picker pages poll this endpoint every ~2s after &#x60;verifyBookingHotel&#x60; succeeds; once rooms appear the page transitions to the mapping UI.  No API key required — the &#x60;sessionId&#x60; query param is the capability token.
    # @param session_id [String] The Connect session ID returned by &#x60;createConnectSession&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [Array<(BookingConnectRoomsResponse, Integer, Hash)>] BookingConnectRoomsResponse data, response status code and response headers
    def list_connect_booking_rooms_with_http_info(session_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.list_connect_booking_rooms ...'
      end
      # verify the required parameter 'session_id' is set
      if @api_client.config.client_side_validation && session_id.nil?
        fail ArgumentError, "Missing the required parameter 'session_id' when calling ConnectApi.list_connect_booking_rooms"
      end
      # resource path
      local_var_path = '/v1/connect/booking/rooms'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'sessionId'] = session_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'BookingConnectRoomsResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.list_connect_booking_rooms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#list_connect_booking_rooms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List Connect channels
    # Returns the public registry of every channel the picker supports. No customer-specific data — display metadata only. Cached for 5 minutes at the edge.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :include_request_only Also return the PMSes Repull doesn&#39;t connect yet (&#x60;status: request-only&#x60;), for a picker you render yourself for a session created with &#x60;includeRequestOnly&#x60;. (default to false)
    # @return [ConnectProviderListResponse]
    def list_connect_providers(opts = {})
      data, _status_code, _headers = list_connect_providers_with_http_info(opts)
      data
    end

    # List Connect channels
    # Returns the public registry of every channel the picker supports. No customer-specific data — display metadata only. Cached for 5 minutes at the edge.
    # @param [Hash] opts the optional parameters
    # @option opts [Boolean] :include_request_only Also return the PMSes Repull doesn&#39;t connect yet (&#x60;status: request-only&#x60;), for a picker you render yourself for a session created with &#x60;includeRequestOnly&#x60;. (default to false)
    # @return [Array<(ConnectProviderListResponse, Integer, Hash)>] ConnectProviderListResponse data, response status code and response headers
    def list_connect_providers_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.list_connect_providers ...'
      end
      # resource path
      local_var_path = '/v1/connect/providers'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'includeRequestOnly'] = opts[:'include_request_only'] if !opts[:'include_request_only'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ConnectProviderListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.list_connect_providers",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#list_connect_providers\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List PMS/OTA connections
    # Returns every PMS and OTA connection in the workspace, each with its `status`.  **Account ids.** `externalAccountId` is the platform's own account id (Airbnb host id, Booking.com hotel id, the Booking.com account id behind an Extranet login, the PMS account id; `null` when the platform does not give us one) and `id` is our connection record, the `X-Account-Id`.  **Access level.** Every connection carries `accessType`: `read_only`, `messaging` or `full_access`, or `null` when unknown. Airbnb: the tier the host's token was granted with. Vrbo: bookings and messages only (`messaging`) or with the calendar push (`full_access`). Booking.com: always `full_access`. Booking.com Extranet: always `messaging` (reads reservations, messages and reviews and replies; never writes rates or availability). PMS: `read_only` when every write-policy switch is off, else `full_access`. See the `ConnectionAccessType` schema.  **One entry per Booking.com Extranet login.** Each Booking.com account that invites the Repull user connects as its own login, with its own `externalAccountId` — the Booking.com account id (handle `booking_extranet:{externalAccountId}`). A new login adds an entry next to the existing ones and never replaces them. Each login is its own connection with its own `id` (the `X-Account-Id`, and `account.id` in webhooks), and each login's listings, reservations, conversations and reviews stay under its own account (filter them with `?account=booking_extranet:{externalAccountId}`).  **Spot connections that need attention.** A connection whose `status` is not `active` may need the host to do something before it works — most commonly a Booking.com Extranet connection where the invited user was granted only partial access (`status: \"needs_permissions\"`). A Smoobu connection still on a legacy single API key carries `action.reason: \"reauth_required\"` while its `status` is `active`: Smoobu stops accepting those keys on October 31, 2026, and `fixUrl` opens the form for a new API key + secret (the connection id stays the same). A Booking.com Extranet login whose rooms are imported but none matched to a listing carries `action.reason: \"needs_mapping\"` while its `status` is `active`: nothing syncs until the host maps the rooms, and `fixUrl` opens the room-mapping step. A Booking.com Extranet or Vrbo login that is signed in but whose latest import stopped (completed `partial`, `failed`, or no progress for an hour) carries `action.reason: \"import_incomplete\"`: resume it with `POST /v1/connections/{id}/imports`, or send the host to `fixUrl`, which opens a Resume import screen. Neither needs a new sign-in or invite. A Booking.com Extranet login whose sign-in Booking.com refuses (\"Sign in failed, please try again later\") carries `action.reason: \"reconnect_required\"`: `fixUrl` opens a screen with the user's login, where the host signs in once at Booking.com (this often unblocks it, and then the connection continues on its own) or invites a new user if Booking.com refuses them too. These connections carry two extra fields:  - `action` — `{ required: true, reason, message }`. `reason` is a stable machine code (`needs_permissions`, `needs_mapping`, `reauth_required`, `reconnect_required`, `import_incomplete`); `message` is a host-facing one-liner describing what to do. - `fixUrl` — a durable link that reopens the hosted Connect flow **bound to that account, on the fix screen** (e.g. \"grant full access\" + a Re-check button). It is safe to store and show in your own dashboard.  **Self-serve repair:** when `action.required` is true, surface a \"Fix\" button that opens `fixUrl` in a new tab (or embed it). The host resolves the issue (e.g. grants the user full access in Booking.com) and clicks Re-check; the import finishes on its own and the connection flips back to `active` — no re-invite, no support ticket. Poll this endpoint (or read it after the host returns) to confirm `action` has cleared.
    # @param [Hash] opts the optional parameters
    # @return [ConnectionListResponse]
    def list_connections(opts = {})
      data, _status_code, _headers = list_connections_with_http_info(opts)
      data
    end

    # List PMS/OTA connections
    # Returns every PMS and OTA connection in the workspace, each with its &#x60;status&#x60;.  **Account ids.** &#x60;externalAccountId&#x60; is the platform&#39;s own account id (Airbnb host id, Booking.com hotel id, the Booking.com account id behind an Extranet login, the PMS account id; &#x60;null&#x60; when the platform does not give us one) and &#x60;id&#x60; is our connection record, the &#x60;X-Account-Id&#x60;.  **Access level.** Every connection carries &#x60;accessType&#x60;: &#x60;read_only&#x60;, &#x60;messaging&#x60; or &#x60;full_access&#x60;, or &#x60;null&#x60; when unknown. Airbnb: the tier the host&#39;s token was granted with. Vrbo: bookings and messages only (&#x60;messaging&#x60;) or with the calendar push (&#x60;full_access&#x60;). Booking.com: always &#x60;full_access&#x60;. Booking.com Extranet: always &#x60;messaging&#x60; (reads reservations, messages and reviews and replies; never writes rates or availability). PMS: &#x60;read_only&#x60; when every write-policy switch is off, else &#x60;full_access&#x60;. See the &#x60;ConnectionAccessType&#x60; schema.  **One entry per Booking.com Extranet login.** Each Booking.com account that invites the Repull user connects as its own login, with its own &#x60;externalAccountId&#x60; — the Booking.com account id (handle &#x60;booking_extranet:{externalAccountId}&#x60;). A new login adds an entry next to the existing ones and never replaces them. Each login is its own connection with its own &#x60;id&#x60; (the &#x60;X-Account-Id&#x60;, and &#x60;account.id&#x60; in webhooks), and each login&#39;s listings, reservations, conversations and reviews stay under its own account (filter them with &#x60;?account&#x3D;booking_extranet:{externalAccountId}&#x60;).  **Spot connections that need attention.** A connection whose &#x60;status&#x60; is not &#x60;active&#x60; may need the host to do something before it works — most commonly a Booking.com Extranet connection where the invited user was granted only partial access (&#x60;status: \&quot;needs_permissions\&quot;&#x60;). A Smoobu connection still on a legacy single API key carries &#x60;action.reason: \&quot;reauth_required\&quot;&#x60; while its &#x60;status&#x60; is &#x60;active&#x60;: Smoobu stops accepting those keys on October 31, 2026, and &#x60;fixUrl&#x60; opens the form for a new API key + secret (the connection id stays the same). A Booking.com Extranet login whose rooms are imported but none matched to a listing carries &#x60;action.reason: \&quot;needs_mapping\&quot;&#x60; while its &#x60;status&#x60; is &#x60;active&#x60;: nothing syncs until the host maps the rooms, and &#x60;fixUrl&#x60; opens the room-mapping step. A Booking.com Extranet or Vrbo login that is signed in but whose latest import stopped (completed &#x60;partial&#x60;, &#x60;failed&#x60;, or no progress for an hour) carries &#x60;action.reason: \&quot;import_incomplete\&quot;&#x60;: resume it with &#x60;POST /v1/connections/{id}/imports&#x60;, or send the host to &#x60;fixUrl&#x60;, which opens a Resume import screen. Neither needs a new sign-in or invite. A Booking.com Extranet login whose sign-in Booking.com refuses (\&quot;Sign in failed, please try again later\&quot;) carries &#x60;action.reason: \&quot;reconnect_required\&quot;&#x60;: &#x60;fixUrl&#x60; opens a screen with the user&#39;s login, where the host signs in once at Booking.com (this often unblocks it, and then the connection continues on its own) or invites a new user if Booking.com refuses them too. These connections carry two extra fields:  - &#x60;action&#x60; — &#x60;{ required: true, reason, message }&#x60;. &#x60;reason&#x60; is a stable machine code (&#x60;needs_permissions&#x60;, &#x60;needs_mapping&#x60;, &#x60;reauth_required&#x60;, &#x60;reconnect_required&#x60;, &#x60;import_incomplete&#x60;); &#x60;message&#x60; is a host-facing one-liner describing what to do. - &#x60;fixUrl&#x60; — a durable link that reopens the hosted Connect flow **bound to that account, on the fix screen** (e.g. \&quot;grant full access\&quot; + a Re-check button). It is safe to store and show in your own dashboard.  **Self-serve repair:** when &#x60;action.required&#x60; is true, surface a \&quot;Fix\&quot; button that opens &#x60;fixUrl&#x60; in a new tab (or embed it). The host resolves the issue (e.g. grants the user full access in Booking.com) and clicks Re-check; the import finishes on its own and the connection flips back to &#x60;active&#x60; — no re-invite, no support ticket. Poll this endpoint (or read it after the host returns) to confirm &#x60;action&#x60; has cleared.
    # @param [Hash] opts the optional parameters
    # @return [Array<(ConnectionListResponse, Integer, Hash)>] ConnectionListResponse data, response status code and response headers
    def list_connections_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.list_connections ...'
      end
      # resource path
      local_var_path = '/v1/connect'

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
      return_type = opts[:debug_return_type] || 'ConnectionListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.list_connections",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#list_connections\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List the room types of the tiket.com property in a Connect session
    # Called by the hosted Connect page and authorized by the Connect session id, not an API key. Start the session with `POST /v1/connect` (`allowedProviders: [\"tiket\"]`) and send the host to its `url`.  The room types of the property claimed in the session, for the mapping screen. Same shape as `GET /v1/connect/booking/rooms`. `425 not_ready` means the claim is still being saved; retry in a moment.
    # @param session_id [String] Connect session id.
    # @param [Hash] opts the optional parameters
    # @return [TiketConnectRoomsResponse]
    def list_tiket_connect_rooms(session_id, opts = {})
      data, _status_code, _headers = list_tiket_connect_rooms_with_http_info(session_id, opts)
      data
    end

    # List the room types of the tiket.com property in a Connect session
    # Called by the hosted Connect page and authorized by the Connect session id, not an API key. Start the session with &#x60;POST /v1/connect&#x60; (&#x60;allowedProviders: [\&quot;tiket\&quot;]&#x60;) and send the host to its &#x60;url&#x60;.  The room types of the property claimed in the session, for the mapping screen. Same shape as &#x60;GET /v1/connect/booking/rooms&#x60;. &#x60;425 not_ready&#x60; means the claim is still being saved; retry in a moment.
    # @param session_id [String] Connect session id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(TiketConnectRoomsResponse, Integer, Hash)>] TiketConnectRoomsResponse data, response status code and response headers
    def list_tiket_connect_rooms_with_http_info(session_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.list_tiket_connect_rooms ...'
      end
      # verify the required parameter 'session_id' is set
      if @api_client.config.client_side_validation && session_id.nil?
        fail ArgumentError, "Missing the required parameter 'session_id' when calling ConnectApi.list_tiket_connect_rooms"
      end
      # resource path
      local_var_path = '/v1/connect/tiket/rooms'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'sessionId'] = session_id

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'TiketConnectRoomsResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.list_tiket_connect_rooms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#list_tiket_connect_rooms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit room→listing mappings for a Booking.com Connect session
    # Submits the customer's room→listing mapping choices in one transaction. For each mapping, updates `listings_booking_rooms.listing_id` and replaces the corresponding `listing_platform_links` row. Pass `listingId: null` to explicitly unmap a room.  On success the Connect session is marked `completed` and the hosted picker page emits a `repull:connect:completed` postMessage to the embedding window.  No API key required — the `sessionId` in the body is the capability token. Each mapping's `roomId` must belong to the customer's claimed hotel; mismatched IDs are rejected with 403.
    # @param map_connect_booking_rooms_request [MapConnectBookingRoomsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [MapConnectBookingRoomsResponse]
    def map_connect_booking_rooms(map_connect_booking_rooms_request, opts = {})
      data, _status_code, _headers = map_connect_booking_rooms_with_http_info(map_connect_booking_rooms_request, opts)
      data
    end

    # Submit room→listing mappings for a Booking.com Connect session
    # Submits the customer&#39;s room→listing mapping choices in one transaction. For each mapping, updates &#x60;listings_booking_rooms.listing_id&#x60; and replaces the corresponding &#x60;listing_platform_links&#x60; row. Pass &#x60;listingId: null&#x60; to explicitly unmap a room.  On success the Connect session is marked &#x60;completed&#x60; and the hosted picker page emits a &#x60;repull:connect:completed&#x60; postMessage to the embedding window.  No API key required — the &#x60;sessionId&#x60; in the body is the capability token. Each mapping&#39;s &#x60;roomId&#x60; must belong to the customer&#39;s claimed hotel; mismatched IDs are rejected with 403.
    # @param map_connect_booking_rooms_request [MapConnectBookingRoomsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(MapConnectBookingRoomsResponse, Integer, Hash)>] MapConnectBookingRoomsResponse data, response status code and response headers
    def map_connect_booking_rooms_with_http_info(map_connect_booking_rooms_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.map_connect_booking_rooms ...'
      end
      # verify the required parameter 'map_connect_booking_rooms_request' is set
      if @api_client.config.client_side_validation && map_connect_booking_rooms_request.nil?
        fail ArgumentError, "Missing the required parameter 'map_connect_booking_rooms_request' when calling ConnectApi.map_connect_booking_rooms"
      end
      # resource path
      local_var_path = '/v1/connect/booking/map-rooms'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(map_connect_booking_rooms_request)

      # return_type
      return_type = opts[:debug_return_type] || 'MapConnectBookingRoomsResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.map_connect_booking_rooms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#map_connect_booking_rooms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Map tiket.com room types to listings in a Connect session
    # Called by the hosted Connect page and authorized by the Connect session id, not an API key. Start the session with `POST /v1/connect` (`allowedProviders: [\"tiket\"]`) and send the host to its `url`.  Submits the host's room mapping for the property claimed in the session and completes the session. Each mapping is `{ roomId, listingId }` (`listingId: null` leaves the room unmapped) or `{ roomId, create: true }`, which creates a listing from the room with tiket.com's calendar. Bookings tiket.com delivered before the rooms were mapped are recorded (`replayedReservations`). Same flow as `POST /v1/connect/booking/map-rooms`.
    # @param map_tiket_connect_rooms_request [MapTiketConnectRoomsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [TiketConnectMapRoomsResponse]
    def map_tiket_connect_rooms(map_tiket_connect_rooms_request, opts = {})
      data, _status_code, _headers = map_tiket_connect_rooms_with_http_info(map_tiket_connect_rooms_request, opts)
      data
    end

    # Map tiket.com room types to listings in a Connect session
    # Called by the hosted Connect page and authorized by the Connect session id, not an API key. Start the session with &#x60;POST /v1/connect&#x60; (&#x60;allowedProviders: [\&quot;tiket\&quot;]&#x60;) and send the host to its &#x60;url&#x60;.  Submits the host&#39;s room mapping for the property claimed in the session and completes the session. Each mapping is &#x60;{ roomId, listingId }&#x60; (&#x60;listingId: null&#x60; leaves the room unmapped) or &#x60;{ roomId, create: true }&#x60;, which creates a listing from the room with tiket.com&#39;s calendar. Bookings tiket.com delivered before the rooms were mapped are recorded (&#x60;replayedReservations&#x60;). Same flow as &#x60;POST /v1/connect/booking/map-rooms&#x60;.
    # @param map_tiket_connect_rooms_request [MapTiketConnectRoomsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(TiketConnectMapRoomsResponse, Integer, Hash)>] TiketConnectMapRoomsResponse data, response status code and response headers
    def map_tiket_connect_rooms_with_http_info(map_tiket_connect_rooms_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.map_tiket_connect_rooms ...'
      end
      # verify the required parameter 'map_tiket_connect_rooms_request' is set
      if @api_client.config.client_side_validation && map_tiket_connect_rooms_request.nil?
        fail ArgumentError, "Missing the required parameter 'map_tiket_connect_rooms_request' when calling ConnectApi.map_tiket_connect_rooms"
      end
      # resource path
      local_var_path = '/v1/connect/tiket/map-rooms'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(map_tiket_connect_rooms_request)

      # return_type
      return_type = opts[:debug_return_type] || 'TiketConnectMapRoomsResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.map_tiket_connect_rooms",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#map_tiket_connect_rooms\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Re-check Booking.com direct-login permissions
    # Re-runs the account import for a Booking.com direct-login connection after the host has granted the invited user full access in the Booking.com extranet (the `needs_permissions` state). Permissions are probed again and, once full access is in place, the connection continues to property details and room mapping — no new invitation is sent. Poll `GET /v1/connect/booking-extranet-login/status` for the result.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param recheck_booking_extranet_login_request [RecheckBookingExtranetLoginRequest] 
    # @param [Hash] opts the optional parameters
    # @return [RecheckBookingExtranetLogin200Response]
    def recheck_booking_extranet_login(recheck_booking_extranet_login_request, opts = {})
      data, _status_code, _headers = recheck_booking_extranet_login_with_http_info(recheck_booking_extranet_login_request, opts)
      data
    end

    # Re-check Booking.com direct-login permissions
    # Re-runs the account import for a Booking.com direct-login connection after the host has granted the invited user full access in the Booking.com extranet (the &#x60;needs_permissions&#x60; state). Permissions are probed again and, once full access is in place, the connection continues to property details and room mapping — no new invitation is sent. Poll &#x60;GET /v1/connect/booking-extranet-login/status&#x60; for the result.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param recheck_booking_extranet_login_request [RecheckBookingExtranetLoginRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(RecheckBookingExtranetLogin200Response, Integer, Hash)>] RecheckBookingExtranetLogin200Response data, response status code and response headers
    def recheck_booking_extranet_login_with_http_info(recheck_booking_extranet_login_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.recheck_booking_extranet_login ...'
      end
      # verify the required parameter 'recheck_booking_extranet_login_request' is set
      if @api_client.config.client_side_validation && recheck_booking_extranet_login_request.nil?
        fail ArgumentError, "Missing the required parameter 'recheck_booking_extranet_login_request' when calling ConnectApi.recheck_booking_extranet_login"
      end
      # resource path
      local_var_path = '/v1/connect/booking-extranet-login/recheck'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(recheck_booking_extranet_login_request)

      # return_type
      return_type = opts[:debug_return_type] || 'RecheckBookingExtranetLogin200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.recheck_booking_extranet_login",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#recheck_booking_extranet_login\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # RentalReady OAuth callback
    # RentalReady's OAuth redirect after the host allows or denies access on RentalReady's consent screen. It finishes the Connect session and redirects the host to the hosted Connect page. Called by the host's browser, not by integrators.
    # @param state [String] The signed Connect state Repull sent to RentalReady.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :code Authorization code from RentalReady.
    # @option opts [String] :error Set by RentalReady when the host denied access (&#x60;access_denied&#x60;).
    # @return [nil]
    def rental_ready_connect_callback(state, opts = {})
      rental_ready_connect_callback_with_http_info(state, opts)
      nil
    end

    # RentalReady OAuth callback
    # RentalReady&#39;s OAuth redirect after the host allows or denies access on RentalReady&#39;s consent screen. It finishes the Connect session and redirects the host to the hosted Connect page. Called by the host&#39;s browser, not by integrators.
    # @param state [String] The signed Connect state Repull sent to RentalReady.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :code Authorization code from RentalReady.
    # @option opts [String] :error Set by RentalReady when the host denied access (&#x60;access_denied&#x60;).
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def rental_ready_connect_callback_with_http_info(state, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.rental_ready_connect_callback ...'
      end
      # verify the required parameter 'state' is set
      if @api_client.config.client_side_validation && state.nil?
        fail ArgumentError, "Missing the required parameter 'state' when calling ConnectApi.rental_ready_connect_callback"
      end
      # resource path
      local_var_path = '/v1/connect/rentalready/callback'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'state'] = state
      query_params[:'code'] = opts[:'code'] if !opts[:'code'].nil?
      query_params[:'error'] = opts[:'error'] if !opts[:'error'].nil?

      # header parameters
      header_params = opts[:header_params] || {}

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.rental_ready_connect_callback",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#rental_ready_connect_callback\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Open a connection's fix link
    # The target of a connection's `fixUrl`. Open it in the host's browser to send them back into Connect for an EXISTING connection — for example to grant the Booking.com extranet user full access after a `needs_permissions` state, or to reconnect a Smoobu account that still uses a legacy single API key with an API key + secret.  Each open starts a fresh, short-lived Connect session bound to that connection and redirects (302) to the hosted Connect page, which shows the connection's current state. The link itself does not expire on its own schedule — store `fixUrl` and open it whenever the connection needs attention.  No API key — the signed `t` token is the capability. Supported for Booking.com extranet login and Smoobu connections.
    # @param t [String] The signed resume token, exactly as it appears in the connection&#39;s &#x60;fixUrl&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def resume_connect(t, opts = {})
      resume_connect_with_http_info(t, opts)
      nil
    end

    # Open a connection&#39;s fix link
    # The target of a connection&#39;s &#x60;fixUrl&#x60;. Open it in the host&#39;s browser to send them back into Connect for an EXISTING connection — for example to grant the Booking.com extranet user full access after a &#x60;needs_permissions&#x60; state, or to reconnect a Smoobu account that still uses a legacy single API key with an API key + secret.  Each open starts a fresh, short-lived Connect session bound to that connection and redirects (302) to the hosted Connect page, which shows the connection&#39;s current state. The link itself does not expire on its own schedule — store &#x60;fixUrl&#x60; and open it whenever the connection needs attention.  No API key — the signed &#x60;t&#x60; token is the capability. Supported for Booking.com extranet login and Smoobu connections.
    # @param t [String] The signed resume token, exactly as it appears in the connection&#39;s &#x60;fixUrl&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def resume_connect_with_http_info(t, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.resume_connect ...'
      end
      # verify the required parameter 't' is set
      if @api_client.config.client_side_validation && t.nil?
        fail ArgumentError, "Missing the required parameter 't' when calling ConnectApi.resume_connect"
      end
      # resource path
      local_var_path = '/v1/connect/resume'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'t'] = t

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
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.resume_connect",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#resume_connect\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Search listings for a Connect mapping picker
    # The hosted Connect pages' listing search for their mapping pickers: the session workspace's active listings by name, city or id, `limit` at a time.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :q 
    # @option opts [Integer] :limit  (default to 20)
    # @return [SearchConnectSessionListingOptions200Response]
    def search_connect_session_listing_options(session_id, opts = {})
      data, _status_code, _headers = search_connect_session_listing_options_with_http_info(session_id, opts)
      data
    end

    # Search listings for a Connect mapping picker
    # The hosted Connect pages&#39; listing search for their mapping pickers: the session workspace&#39;s active listings by name, city or id, &#x60;limit&#x60; at a time.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param session_id [String] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :q 
    # @option opts [Integer] :limit  (default to 20)
    # @return [Array<(SearchConnectSessionListingOptions200Response, Integer, Hash)>] SearchConnectSessionListingOptions200Response data, response status code and response headers
    def search_connect_session_listing_options_with_http_info(session_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.search_connect_session_listing_options ...'
      end
      # verify the required parameter 'session_id' is set
      if @api_client.config.client_side_validation && session_id.nil?
        fail ArgumentError, "Missing the required parameter 'session_id' when calling ConnectApi.search_connect_session_listing_options"
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 50
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling ConnectApi.search_connect_session_listing_options, must be smaller than or equal to 50.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling ConnectApi.search_connect_session_listing_options, must be greater than or equal to 1.'
      end

      # resource path
      local_var_path = '/v1/connect/sessions/{sessionId}/listing-options'.sub('{sessionId}', CGI.escape(session_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'q'] = opts[:'q'] if !opts[:'q'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'SearchConnectSessionListingOptions200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.search_connect_session_listing_options",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#search_connect_session_listing_options\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Bind a picker session to a provider
    # Called by the hosted picker page once the user clicks a channel card. Validates the provider exists and is permitted by the session's `allowedProviders` whitelist (if any), then returns the next-step URL the picker should navigate to.  No API key required — the session ID is the capability token. The session must still be pending and unexpired.
    # @param session_id [String] The picker session ID returned by &#x60;createConnectSession&#x60;.
    # @param select_connect_provider_request [SelectConnectProviderRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SelectProviderResponse]
    def select_connect_provider(session_id, select_connect_provider_request, opts = {})
      data, _status_code, _headers = select_connect_provider_with_http_info(session_id, select_connect_provider_request, opts)
      data
    end

    # Bind a picker session to a provider
    # Called by the hosted picker page once the user clicks a channel card. Validates the provider exists and is permitted by the session&#39;s &#x60;allowedProviders&#x60; whitelist (if any), then returns the next-step URL the picker should navigate to.  No API key required — the session ID is the capability token. The session must still be pending and unexpired.
    # @param session_id [String] The picker session ID returned by &#x60;createConnectSession&#x60;.
    # @param select_connect_provider_request [SelectConnectProviderRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SelectProviderResponse, Integer, Hash)>] SelectProviderResponse data, response status code and response headers
    def select_connect_provider_with_http_info(session_id, select_connect_provider_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.select_connect_provider ...'
      end
      # verify the required parameter 'session_id' is set
      if @api_client.config.client_side_validation && session_id.nil?
        fail ArgumentError, "Missing the required parameter 'session_id' when calling ConnectApi.select_connect_provider"
      end
      # verify the required parameter 'select_connect_provider_request' is set
      if @api_client.config.client_side_validation && select_connect_provider_request.nil?
        fail ArgumentError, "Missing the required parameter 'select_connect_provider_request' when calling ConnectApi.select_connect_provider"
      end
      # resource path
      local_var_path = '/v1/connect/sessions/{sessionId}/select-provider'.sub('{sessionId}', CGI.escape(session_id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(select_connect_provider_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SelectProviderResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.select_connect_provider",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#select_connect_provider\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Sign in with a Booking.com Extranet user
    # Starts the sign-in with the host's Extranet credentials.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param start_booking_extranet_login_request [StartBookingExtranetLoginRequest] 
    # @param [Hash] opts the optional parameters
    # @return [StartBookingExtranetLogin200Response]
    def start_booking_extranet_login(start_booking_extranet_login_request, opts = {})
      data, _status_code, _headers = start_booking_extranet_login_with_http_info(start_booking_extranet_login_request, opts)
      data
    end

    # Sign in with a Booking.com Extranet user
    # Starts the sign-in with the host&#39;s Extranet credentials.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param start_booking_extranet_login_request [StartBookingExtranetLoginRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(StartBookingExtranetLogin200Response, Integer, Hash)>] StartBookingExtranetLogin200Response data, response status code and response headers
    def start_booking_extranet_login_with_http_info(start_booking_extranet_login_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.start_booking_extranet_login ...'
      end
      # verify the required parameter 'start_booking_extranet_login_request' is set
      if @api_client.config.client_side_validation && start_booking_extranet_login_request.nil?
        fail ArgumentError, "Missing the required parameter 'start_booking_extranet_login_request' when calling ConnectApi.start_booking_extranet_login"
      end
      # resource path
      local_var_path = '/v1/connect/booking-extranet-login/session'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(start_booking_extranet_login_request)

      # return_type
      return_type = opts[:debug_return_type] || 'StartBookingExtranetLogin200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.start_booking_extranet_login",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#start_booking_extranet_login\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Sign in with an Expedia Partner Central login
    # Starts the sign-in with the host's Expedia Partner Central email and password. The login is kept encrypted and Repull signs in to Partner Central; poll `GET /v1/connect/expedia-login/status`. If Expedia emails a code, post it to `POST /v1/connect/expedia-login/code`.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param start_expedia_login_request [StartExpediaLoginRequest] 
    # @param [Hash] opts the optional parameters
    # @return [StartExpediaLogin201Response]
    def start_expedia_login(start_expedia_login_request, opts = {})
      data, _status_code, _headers = start_expedia_login_with_http_info(start_expedia_login_request, opts)
      data
    end

    # Sign in with an Expedia Partner Central login
    # Starts the sign-in with the host&#39;s Expedia Partner Central email and password. The login is kept encrypted and Repull signs in to Partner Central; poll &#x60;GET /v1/connect/expedia-login/status&#x60;. If Expedia emails a code, post it to &#x60;POST /v1/connect/expedia-login/code&#x60;.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param start_expedia_login_request [StartExpediaLoginRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(StartExpediaLogin201Response, Integer, Hash)>] StartExpediaLogin201Response data, response status code and response headers
    def start_expedia_login_with_http_info(start_expedia_login_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.start_expedia_login ...'
      end
      # verify the required parameter 'start_expedia_login_request' is set
      if @api_client.config.client_side_validation && start_expedia_login_request.nil?
        fail ArgumentError, "Missing the required parameter 'start_expedia_login_request' when calling ConnectApi.start_expedia_login"
      end
      # resource path
      local_var_path = '/v1/connect/expedia-login/session'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(start_expedia_login_request)

      # return_type
      return_type = opts[:debug_return_type] || 'StartExpediaLogin201Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.start_expedia_login",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#start_expedia_login\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Beds24 credentials for a Connect session
    # Completes a credentials-pattern connection for Beds24. API key + prop key from Beds24 → Settings → Apps & Integrations.  The credentials are validated against Beds24 before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_beds24_credentials_request [SubmitBeds24CredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitBeds24Credentials200Response]
    def submit_beds24_credentials(submit_beds24_credentials_request, opts = {})
      data, _status_code, _headers = submit_beds24_credentials_with_http_info(submit_beds24_credentials_request, opts)
      data
    end

    # Submit Beds24 credentials for a Connect session
    # Completes a credentials-pattern connection for Beds24. API key + prop key from Beds24 → Settings → Apps &amp; Integrations.  The credentials are validated against Beds24 before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_beds24_credentials_request [SubmitBeds24CredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitBeds24Credentials200Response, Integer, Hash)>] SubmitBeds24Credentials200Response data, response status code and response headers
    def submit_beds24_credentials_with_http_info(submit_beds24_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_beds24_credentials ...'
      end
      # verify the required parameter 'submit_beds24_credentials_request' is set
      if @api_client.config.client_side_validation && submit_beds24_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_beds24_credentials_request' when calling ConnectApi.submit_beds24_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/beds24/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_beds24_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitBeds24Credentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_beds24_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_beds24_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit BookingSync credentials for a Connect session
    # Completes a credentials-pattern connection for BookingSync. OAuth client credentials issued by BookingSync.  The credentials are validated against BookingSync before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_bookingsync_credentials_request [SubmitBookingsyncCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitBeds24Credentials200Response]
    def submit_bookingsync_credentials(submit_bookingsync_credentials_request, opts = {})
      data, _status_code, _headers = submit_bookingsync_credentials_with_http_info(submit_bookingsync_credentials_request, opts)
      data
    end

    # Submit BookingSync credentials for a Connect session
    # Completes a credentials-pattern connection for BookingSync. OAuth client credentials issued by BookingSync.  The credentials are validated against BookingSync before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_bookingsync_credentials_request [SubmitBookingsyncCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitBeds24Credentials200Response, Integer, Hash)>] SubmitBeds24Credentials200Response data, response status code and response headers
    def submit_bookingsync_credentials_with_http_info(submit_bookingsync_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_bookingsync_credentials ...'
      end
      # verify the required parameter 'submit_bookingsync_credentials_request' is set
      if @api_client.config.client_side_validation && submit_bookingsync_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_bookingsync_credentials_request' when calling ConnectApi.submit_bookingsync_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/bookingsync/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_bookingsync_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitBeds24Credentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_bookingsync_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_bookingsync_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit CiiRUS credentials for a Connect session
    # Completes a credentials-pattern connection for CiiRUS with the property manager's CiiRUS API username and password.  **What syncs.** Units become listings (with descriptions, photos, amenities, rooms and house rules); reservations (with their charge and tax breakdown and payments) and reviews are imported, then polled for changes. Bookings can be created, quoted, changed and cancelled in CiiRUS — see `capabilities.reservations` on `GET /v1/connect/ciirus`. Guest messages are not available through CiiRUS's API.  **Where the credentials come from.** The CiiRUS API Explorer gives the API username and password after signing in with the CiiRUS MC username and company password; CiiRUS support can also issue them. Credentials that see several suppliers (management companies) also need `managementCompanyUserId`.  **IP whitelist.** CiiRUS only accepts calls from whitelisted IP addresses, and answers a wrong password and a non-whitelisted address the same way. When this returns `invalid_credentials` with correct credentials, ask CiiRUS support to whitelist Repull for the API user.  The credentials are validated against CiiRUS before anything is stored, so invalid ones return `invalid_credentials` rather than creating a dead connection. On success only the credential fields below are stored, and the first sync of listings and reservations is queued.  CiiRUS has no webhooks: after the first sync, reservation changes are picked up by polling about once a minute.  Reconnecting replaces the stored credentials on the workspace's existing CiiRUS connection — the `pmsConnectionId` stays the same.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_ciirus_credentials_request [SubmitCiirusCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitCiirusCredentials200Response]
    def submit_ciirus_credentials(submit_ciirus_credentials_request, opts = {})
      data, _status_code, _headers = submit_ciirus_credentials_with_http_info(submit_ciirus_credentials_request, opts)
      data
    end

    # Submit CiiRUS credentials for a Connect session
    # Completes a credentials-pattern connection for CiiRUS with the property manager&#39;s CiiRUS API username and password.  **What syncs.** Units become listings (with descriptions, photos, amenities, rooms and house rules); reservations (with their charge and tax breakdown and payments) and reviews are imported, then polled for changes. Bookings can be created, quoted, changed and cancelled in CiiRUS — see &#x60;capabilities.reservations&#x60; on &#x60;GET /v1/connect/ciirus&#x60;. Guest messages are not available through CiiRUS&#39;s API.  **Where the credentials come from.** The CiiRUS API Explorer gives the API username and password after signing in with the CiiRUS MC username and company password; CiiRUS support can also issue them. Credentials that see several suppliers (management companies) also need &#x60;managementCompanyUserId&#x60;.  **IP whitelist.** CiiRUS only accepts calls from whitelisted IP addresses, and answers a wrong password and a non-whitelisted address the same way. When this returns &#x60;invalid_credentials&#x60; with correct credentials, ask CiiRUS support to whitelist Repull for the API user.  The credentials are validated against CiiRUS before anything is stored, so invalid ones return &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success only the credential fields below are stored, and the first sync of listings and reservations is queued.  CiiRUS has no webhooks: after the first sync, reservation changes are picked up by polling about once a minute.  Reconnecting replaces the stored credentials on the workspace&#39;s existing CiiRUS connection — the &#x60;pmsConnectionId&#x60; stays the same.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_ciirus_credentials_request [SubmitCiirusCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitCiirusCredentials200Response, Integer, Hash)>] SubmitCiirusCredentials200Response data, response status code and response headers
    def submit_ciirus_credentials_with_http_info(submit_ciirus_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_ciirus_credentials ...'
      end
      # verify the required parameter 'submit_ciirus_credentials_request' is set
      if @api_client.config.client_side_validation && submit_ciirus_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_ciirus_credentials_request' when calling ConnectApi.submit_ciirus_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/ciirus/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_ciirus_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitCiirusCredentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_ciirus_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_ciirus_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Cloudbeds credentials for a Connect session
    # Completes a credentials-pattern connection for Cloudbeds with a property (or organization) API key, created in Cloudbeds under Apps & Marketplace → API Credentials.  In Cloudbeds a listing is a room type and its rooms are units. A booking with several rooms becomes one reservation per room.  The key is validated and the properties it can see are read before anything is stored. On success Repull subscribes to the property's Cloudbeds webhooks (reservations, guests, room blocks) and queues the first sync.  Cloudbeds keys expire if unused for 30 days; the connection's regular sync keeps them alive.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_cloudbeds_credentials_request [SubmitCloudbedsCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitCloudbedsCredentials200Response]
    def submit_cloudbeds_credentials(submit_cloudbeds_credentials_request, opts = {})
      data, _status_code, _headers = submit_cloudbeds_credentials_with_http_info(submit_cloudbeds_credentials_request, opts)
      data
    end

    # Submit Cloudbeds credentials for a Connect session
    # Completes a credentials-pattern connection for Cloudbeds with a property (or organization) API key, created in Cloudbeds under Apps &amp; Marketplace → API Credentials.  In Cloudbeds a listing is a room type and its rooms are units. A booking with several rooms becomes one reservation per room.  The key is validated and the properties it can see are read before anything is stored. On success Repull subscribes to the property&#39;s Cloudbeds webhooks (reservations, guests, room blocks) and queues the first sync.  Cloudbeds keys expire if unused for 30 days; the connection&#39;s regular sync keeps them alive.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_cloudbeds_credentials_request [SubmitCloudbedsCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitCloudbedsCredentials200Response, Integer, Hash)>] SubmitCloudbedsCredentials200Response data, response status code and response headers
    def submit_cloudbeds_credentials_with_http_info(submit_cloudbeds_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_cloudbeds_credentials ...'
      end
      # verify the required parameter 'submit_cloudbeds_credentials_request' is set
      if @api_client.config.client_side_validation && submit_cloudbeds_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_cloudbeds_credentials_request' when calling ConnectApi.submit_cloudbeds_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/cloudbeds/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_cloudbeds_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitCloudbedsCredentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_cloudbeds_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_cloudbeds_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit the code Expedia sent
    # Partner Central emails a 6-digit code the first time Repull signs in from a new device (status `awaiting_otp`), and can ask for a step-up verification code by text or email (status `awaiting_mfa`; `codeSentTo` on the status says where). Post either here.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param submit_expedia_login_code_request [SubmitExpediaLoginCodeRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateListingPricingStrategy200Response]
    def submit_expedia_login_code(submit_expedia_login_code_request, opts = {})
      data, _status_code, _headers = submit_expedia_login_code_with_http_info(submit_expedia_login_code_request, opts)
      data
    end

    # Submit the code Expedia sent
    # Partner Central emails a 6-digit code the first time Repull signs in from a new device (status &#x60;awaiting_otp&#x60;), and can ask for a step-up verification code by text or email (status &#x60;awaiting_mfa&#x60;; &#x60;codeSentTo&#x60; on the status says where). Post either here.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param submit_expedia_login_code_request [SubmitExpediaLoginCodeRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateListingPricingStrategy200Response, Integer, Hash)>] UpdateListingPricingStrategy200Response data, response status code and response headers
    def submit_expedia_login_code_with_http_info(submit_expedia_login_code_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_expedia_login_code ...'
      end
      # verify the required parameter 'submit_expedia_login_code_request' is set
      if @api_client.config.client_side_validation && submit_expedia_login_code_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_expedia_login_code_request' when calling ConnectApi.submit_expedia_login_code"
      end
      # resource path
      local_var_path = '/v1/connect/expedia-login/code'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_expedia_login_code_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateListingPricingStrategy200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_expedia_login_code",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_expedia_login_code\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Guesty credentials for a Connect session
    # Completes a credentials-pattern connection for Guesty. Client ID + secret from Guesty → Integrations → Open API.  The credentials are validated against Guesty before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_guesty_credentials_request [SubmitGuestyCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitBeds24Credentials200Response]
    def submit_guesty_credentials(submit_guesty_credentials_request, opts = {})
      data, _status_code, _headers = submit_guesty_credentials_with_http_info(submit_guesty_credentials_request, opts)
      data
    end

    # Submit Guesty credentials for a Connect session
    # Completes a credentials-pattern connection for Guesty. Client ID + secret from Guesty → Integrations → Open API.  The credentials are validated against Guesty before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_guesty_credentials_request [SubmitGuestyCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitBeds24Credentials200Response, Integer, Hash)>] SubmitBeds24Credentials200Response data, response status code and response headers
    def submit_guesty_credentials_with_http_info(submit_guesty_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_guesty_credentials ...'
      end
      # verify the required parameter 'submit_guesty_credentials_request' is set
      if @api_client.config.client_side_validation && submit_guesty_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_guesty_credentials_request' when calling ConnectApi.submit_guesty_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/guesty/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_guesty_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitBeds24Credentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_guesty_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_guesty_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Hospitable credentials for a Connect session
    # Completes a credentials-pattern connection for Hospitable. Personal access token from Hospitable → Apps → API access → Access tokens.  The credentials are validated against Hospitable before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state. The response carries the connection's `webhook` URL: Hospitable has no API to subscribe webhooks, so show it to the host, who adds it in Hospitable (Apps → Webhooks → + Add new) for instant updates.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_hospitable_credentials_request [SubmitHospitableCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitHospitableCredentials200Response]
    def submit_hospitable_credentials(submit_hospitable_credentials_request, opts = {})
      data, _status_code, _headers = submit_hospitable_credentials_with_http_info(submit_hospitable_credentials_request, opts)
      data
    end

    # Submit Hospitable credentials for a Connect session
    # Completes a credentials-pattern connection for Hospitable. Personal access token from Hospitable → Apps → API access → Access tokens.  The credentials are validated against Hospitable before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state. The response carries the connection&#39;s &#x60;webhook&#x60; URL: Hospitable has no API to subscribe webhooks, so show it to the host, who adds it in Hospitable (Apps → Webhooks → + Add new) for instant updates.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_hospitable_credentials_request [SubmitHospitableCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitHospitableCredentials200Response, Integer, Hash)>] SubmitHospitableCredentials200Response data, response status code and response headers
    def submit_hospitable_credentials_with_http_info(submit_hospitable_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_hospitable_credentials ...'
      end
      # verify the required parameter 'submit_hospitable_credentials_request' is set
      if @api_client.config.client_side_validation && submit_hospitable_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_hospitable_credentials_request' when calling ConnectApi.submit_hospitable_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/hospitable/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_hospitable_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitHospitableCredentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_hospitable_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_hospitable_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Hostaway credentials for a Connect session
    # Completes a credentials-pattern connection for Hostaway. Account ID + API key from Hostaway → Settings → Public API.  The credentials are validated against Hostaway before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_hostaway_credentials_request [SubmitHostawayCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitBeds24Credentials200Response]
    def submit_hostaway_credentials(submit_hostaway_credentials_request, opts = {})
      data, _status_code, _headers = submit_hostaway_credentials_with_http_info(submit_hostaway_credentials_request, opts)
      data
    end

    # Submit Hostaway credentials for a Connect session
    # Completes a credentials-pattern connection for Hostaway. Account ID + API key from Hostaway → Settings → Public API.  The credentials are validated against Hostaway before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_hostaway_credentials_request [SubmitHostawayCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitBeds24Credentials200Response, Integer, Hash)>] SubmitBeds24Credentials200Response data, response status code and response headers
    def submit_hostaway_credentials_with_http_info(submit_hostaway_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_hostaway_credentials ...'
      end
      # verify the required parameter 'submit_hostaway_credentials_request' is set
      if @api_client.config.client_side_validation && submit_hostaway_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_hostaway_credentials_request' when calling ConnectApi.submit_hostaway_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/hostaway/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_hostaway_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitBeds24Credentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_hostaway_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_hostaway_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit iGMS credentials for a Connect session
    # Completes a credentials-pattern connection for iGMS. API token from iGMS → Settings → Integrations.  The credentials are validated against iGMS before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_igms_credentials_request [SubmitIgmsCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitBeds24Credentials200Response]
    def submit_igms_credentials(submit_igms_credentials_request, opts = {})
      data, _status_code, _headers = submit_igms_credentials_with_http_info(submit_igms_credentials_request, opts)
      data
    end

    # Submit iGMS credentials for a Connect session
    # Completes a credentials-pattern connection for iGMS. API token from iGMS → Settings → Integrations.  The credentials are validated against iGMS before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_igms_credentials_request [SubmitIgmsCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitBeds24Credentials200Response, Integer, Hash)>] SubmitBeds24Credentials200Response data, response status code and response headers
    def submit_igms_credentials_with_http_info(submit_igms_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_igms_credentials ...'
      end
      # verify the required parameter 'submit_igms_credentials_request' is set
      if @api_client.config.client_side_validation && submit_igms_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_igms_credentials_request' when calling ConnectApi.submit_igms_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/igms/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_igms_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitBeds24Credentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_igms_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_igms_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Lodgify credentials for a Connect session
    # Completes a credentials-pattern connection for Lodgify. API key from Lodgify → Settings → Public API.  The credentials are validated against Lodgify before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_lodgify_credentials_request [SubmitLodgifyCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitBeds24Credentials200Response]
    def submit_lodgify_credentials(submit_lodgify_credentials_request, opts = {})
      data, _status_code, _headers = submit_lodgify_credentials_with_http_info(submit_lodgify_credentials_request, opts)
      data
    end

    # Submit Lodgify credentials for a Connect session
    # Completes a credentials-pattern connection for Lodgify. API key from Lodgify → Settings → Public API.  The credentials are validated against Lodgify before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_lodgify_credentials_request [SubmitLodgifyCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitBeds24Credentials200Response, Integer, Hash)>] SubmitBeds24Credentials200Response data, response status code and response headers
    def submit_lodgify_credentials_with_http_info(submit_lodgify_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_lodgify_credentials ...'
      end
      # verify the required parameter 'submit_lodgify_credentials_request' is set
      if @api_client.config.client_side_validation && submit_lodgify_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_lodgify_credentials_request' when calling ConnectApi.submit_lodgify_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/lodgify/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_lodgify_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitBeds24Credentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_lodgify_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_lodgify_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Mews credentials for a Connect session
    # Completes a credentials-pattern connection for Mews. The property enables Repull in Mews and shares its Connector API access token.  In Mews a listing is a room type and its rooms are units: rates, restrictions and availability live on the room type, and each reservation names the room it was assigned.  The token is validated against Mews and the property it belongs to is read before anything is stored, so a bad token returns `invalid_credentials` rather than a dead connection. The first sync (listings, rooms, reservations) is queued on success.  To try it without a Mews customer, send the demo access token from Mews's documentation with `environment: \"demo\"`.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_mews_credentials_request [SubmitMewsCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitMewsCredentials200Response]
    def submit_mews_credentials(submit_mews_credentials_request, opts = {})
      data, _status_code, _headers = submit_mews_credentials_with_http_info(submit_mews_credentials_request, opts)
      data
    end

    # Submit Mews credentials for a Connect session
    # Completes a credentials-pattern connection for Mews. The property enables Repull in Mews and shares its Connector API access token.  In Mews a listing is a room type and its rooms are units: rates, restrictions and availability live on the room type, and each reservation names the room it was assigned.  The token is validated against Mews and the property it belongs to is read before anything is stored, so a bad token returns &#x60;invalid_credentials&#x60; rather than a dead connection. The first sync (listings, rooms, reservations) is queued on success.  To try it without a Mews customer, send the demo access token from Mews&#39;s documentation with &#x60;environment: \&quot;demo\&quot;&#x60;.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_mews_credentials_request [SubmitMewsCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitMewsCredentials200Response, Integer, Hash)>] SubmitMewsCredentials200Response data, response status code and response headers
    def submit_mews_credentials_with_http_info(submit_mews_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_mews_credentials ...'
      end
      # verify the required parameter 'submit_mews_credentials_request' is set
      if @api_client.config.client_side_validation && submit_mews_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_mews_credentials_request' when calling ConnectApi.submit_mews_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/mews/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_mews_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitMewsCredentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_mews_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_mews_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit OwnerRez credentials for a Connect session
    # Completes a credentials-pattern connection for OwnerRez. Username + API token from OwnerRez → Settings → API.  The credentials are validated against OwnerRez before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_ownerrez_credentials_request [SubmitOwnerrezCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitBeds24Credentials200Response]
    def submit_ownerrez_credentials(submit_ownerrez_credentials_request, opts = {})
      data, _status_code, _headers = submit_ownerrez_credentials_with_http_info(submit_ownerrez_credentials_request, opts)
      data
    end

    # Submit OwnerRez credentials for a Connect session
    # Completes a credentials-pattern connection for OwnerRez. Username + API token from OwnerRez → Settings → API.  The credentials are validated against OwnerRez before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_ownerrez_credentials_request [SubmitOwnerrezCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitBeds24Credentials200Response, Integer, Hash)>] SubmitBeds24Credentials200Response data, response status code and response headers
    def submit_ownerrez_credentials_with_http_info(submit_ownerrez_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_ownerrez_credentials ...'
      end
      # verify the required parameter 'submit_ownerrez_credentials_request' is set
      if @api_client.config.client_side_validation && submit_ownerrez_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_ownerrez_credentials_request' when calling ConnectApi.submit_ownerrez_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/ownerrez/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_ownerrez_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitBeds24Credentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_ownerrez_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_ownerrez_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Smoobu credentials for a Connect session
    # Completes a credentials-pattern connection for Smoobu with an HMAC API key + API secret, created in Smoobu → Settings → Advanced → API Keys (Create API Key, then Generate Secret — the secret is shown only once). Smoobu retires single legacy API keys on October 31, 2026, so `apiSecret` is required; a request with only `apiKey` returns `invalid_params`.  Reconnecting replaces the stored credentials on the workspace's existing Smoobu connection — the `pmsConnectionId` stays the same.  The credentials are validated against Smoobu before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_smoobu_credentials_request [SubmitSmoobuCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitBeds24Credentials200Response]
    def submit_smoobu_credentials(submit_smoobu_credentials_request, opts = {})
      data, _status_code, _headers = submit_smoobu_credentials_with_http_info(submit_smoobu_credentials_request, opts)
      data
    end

    # Submit Smoobu credentials for a Connect session
    # Completes a credentials-pattern connection for Smoobu with an HMAC API key + API secret, created in Smoobu → Settings → Advanced → API Keys (Create API Key, then Generate Secret — the secret is shown only once). Smoobu retires single legacy API keys on October 31, 2026, so &#x60;apiSecret&#x60; is required; a request with only &#x60;apiKey&#x60; returns &#x60;invalid_params&#x60;.  Reconnecting replaces the stored credentials on the workspace&#39;s existing Smoobu connection — the &#x60;pmsConnectionId&#x60; stays the same.  The credentials are validated against Smoobu before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_smoobu_credentials_request [SubmitSmoobuCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitBeds24Credentials200Response, Integer, Hash)>] SubmitBeds24Credentials200Response data, response status code and response headers
    def submit_smoobu_credentials_with_http_info(submit_smoobu_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_smoobu_credentials ...'
      end
      # verify the required parameter 'submit_smoobu_credentials_request' is set
      if @api_client.config.client_side_validation && submit_smoobu_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_smoobu_credentials_request' when calling ConnectApi.submit_smoobu_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/smoobu/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_smoobu_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitBeds24Credentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_smoobu_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_smoobu_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Streamline VRS credentials for a Connect session
    # Completes a credentials-pattern connection for Streamline VRS (Partner OLB) with the property manager's Streamline token pair and the distributor code they created for Repull.  **Before connecting.** The property manager finishes Streamline's onboarding wizard for Repull, which opts their units in to Repull and makes Streamline email them a **token key** and **token secret**. They also create a **distributor code** for Repull in Streamline → Distribution Manager → Distributors. `advertiserId` is only needed when Repull asks for it.  **What syncs.** Units opted in to Repull become listings (with descriptions, photos, amenities, rooms, house rules, fees and taxes) with their availability, rates and stay rules. Reservations are the bookings made through Repull's distributor code. Quotes come live from Streamline. Creating bookings in Streamline through Repull is not switched on yet; Streamline's API has no change or cancel, and no guest messaging.  **Tokens.** A Streamline token pair lasts 90 days; Repull renews it before it expires. A token renewed or revoked outside Repull stops working — connect again with the new pair.  The credentials are validated against Streamline before anything is stored, so a refused token returns `invalid_credentials` rather than creating a dead connection. On success only the credential fields below (plus the resolved `advertiserId` and the token's expiry date) are stored, and the first sync of listings and reservations is queued.  Reconnecting replaces the stored credentials on the workspace's existing Streamline connection — the `pmsConnectionId` stays the same.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_streamline_credentials_request [SubmitStreamlineCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitStreamlineCredentials200Response]
    def submit_streamline_credentials(submit_streamline_credentials_request, opts = {})
      data, _status_code, _headers = submit_streamline_credentials_with_http_info(submit_streamline_credentials_request, opts)
      data
    end

    # Submit Streamline VRS credentials for a Connect session
    # Completes a credentials-pattern connection for Streamline VRS (Partner OLB) with the property manager&#39;s Streamline token pair and the distributor code they created for Repull.  **Before connecting.** The property manager finishes Streamline&#39;s onboarding wizard for Repull, which opts their units in to Repull and makes Streamline email them a **token key** and **token secret**. They also create a **distributor code** for Repull in Streamline → Distribution Manager → Distributors. &#x60;advertiserId&#x60; is only needed when Repull asks for it.  **What syncs.** Units opted in to Repull become listings (with descriptions, photos, amenities, rooms, house rules, fees and taxes) with their availability, rates and stay rules. Reservations are the bookings made through Repull&#39;s distributor code. Quotes come live from Streamline. Creating bookings in Streamline through Repull is not switched on yet; Streamline&#39;s API has no change or cancel, and no guest messaging.  **Tokens.** A Streamline token pair lasts 90 days; Repull renews it before it expires. A token renewed or revoked outside Repull stops working — connect again with the new pair.  The credentials are validated against Streamline before anything is stored, so a refused token returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success only the credential fields below (plus the resolved &#x60;advertiserId&#x60; and the token&#39;s expiry date) are stored, and the first sync of listings and reservations is queued.  Reconnecting replaces the stored credentials on the workspace&#39;s existing Streamline connection — the &#x60;pmsConnectionId&#x60; stays the same.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_streamline_credentials_request [SubmitStreamlineCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitStreamlineCredentials200Response, Integer, Hash)>] SubmitStreamlineCredentials200Response data, response status code and response headers
    def submit_streamline_credentials_with_http_info(submit_streamline_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_streamline_credentials ...'
      end
      # verify the required parameter 'submit_streamline_credentials_request' is set
      if @api_client.config.client_side_validation && submit_streamline_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_streamline_credentials_request' when calling ConnectApi.submit_streamline_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/streamline/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_streamline_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitStreamlineCredentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_streamline_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_streamline_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Track credentials for a Connect session
    # Completes a credentials-pattern connection for Track (TRACK Hospitality Software) with the property manager's Track domain and an API key + secret.  **What syncs.** Units become listings; reservations (with their fee and tax breakdown) and guest message threads are imported, then polled for changes. Bookings can be created, quoted, changed and cancelled in Track — see `capabilities.reservations` on `GET /v1/connect/track`.  **Which key.** A **Server Key** — created in Track under Configuration → Company Setup → API Keys — has full access and is recommended. A **Channel Key** — under Configuration → PMS Setup → Distribution Channels — only allows booking. `keyType` defaults to `server`.  The key is validated against Track before anything is stored, so an invalid key returns `invalid_credentials` rather than creating a dead connection. On success only the credential fields below are stored, and the first sync of listings and reservations is queued.  Track has no webhooks: after the first sync, reservation and message changes are picked up by polling about once a minute.  Reconnecting replaces the stored credentials on the workspace's existing Track connection — the `pmsConnectionId` stays the same.  No API key required when called with a `sessionId` — the session is the capability token.
    # @param submit_track_credentials_request [SubmitTrackCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitTrackCredentials200Response]
    def submit_track_credentials(submit_track_credentials_request, opts = {})
      data, _status_code, _headers = submit_track_credentials_with_http_info(submit_track_credentials_request, opts)
      data
    end

    # Submit Track credentials for a Connect session
    # Completes a credentials-pattern connection for Track (TRACK Hospitality Software) with the property manager&#39;s Track domain and an API key + secret.  **What syncs.** Units become listings; reservations (with their fee and tax breakdown) and guest message threads are imported, then polled for changes. Bookings can be created, quoted, changed and cancelled in Track — see &#x60;capabilities.reservations&#x60; on &#x60;GET /v1/connect/track&#x60;.  **Which key.** A **Server Key** — created in Track under Configuration → Company Setup → API Keys — has full access and is recommended. A **Channel Key** — under Configuration → PMS Setup → Distribution Channels — only allows booking. &#x60;keyType&#x60; defaults to &#x60;server&#x60;.  The key is validated against Track before anything is stored, so an invalid key returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success only the credential fields below are stored, and the first sync of listings and reservations is queued.  Track has no webhooks: after the first sync, reservation and message changes are picked up by polling about once a minute.  Reconnecting replaces the stored credentials on the workspace&#39;s existing Track connection — the &#x60;pmsConnectionId&#x60; stays the same.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.
    # @param submit_track_credentials_request [SubmitTrackCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitTrackCredentials200Response, Integer, Hash)>] SubmitTrackCredentials200Response data, response status code and response headers
    def submit_track_credentials_with_http_info(submit_track_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_track_credentials ...'
      end
      # verify the required parameter 'submit_track_credentials_request' is set
      if @api_client.config.client_side_validation && submit_track_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_track_credentials_request' when calling ConnectApi.submit_track_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/track/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_track_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitTrackCredentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_track_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_track_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Submit Vrbo credentials for a Connect session
    # Completes a credentials-pattern connection for Vrbo. Activation handshake — Repull mints the Basic-Auth pair the host pastes into Vrbo Partner Central.  The credentials are validated against Vrbo before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.  **Lost the password?** It is returned once. Send the same request with `\"rotate\": true` to replace it and get the new one back; the old password stops working, so paste the new one into Vrbo. Without `rotate`, a second request for the same advertiser returns `409 credentials_already_provisioned`.
    # @param submit_vrbo_credentials_request [SubmitVrboCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [SubmitBeds24Credentials200Response]
    def submit_vrbo_credentials(submit_vrbo_credentials_request, opts = {})
      data, _status_code, _headers = submit_vrbo_credentials_with_http_info(submit_vrbo_credentials_request, opts)
      data
    end

    # Submit Vrbo credentials for a Connect session
    # Completes a credentials-pattern connection for Vrbo. Activation handshake — Repull mints the Basic-Auth pair the host pastes into Vrbo Partner Central.  The credentials are validated against Vrbo before anything is persisted, so an invalid pair returns &#x60;invalid_credentials&#x60; rather than creating a dead connection. On success the &#x60;pms_connections&#x60; row is written and the Connect session moves to its terminal state.  No API key required when called with a &#x60;sessionId&#x60; — the session is the capability token.  **Lost the password?** It is returned once. Send the same request with &#x60;\&quot;rotate\&quot;: true&#x60; to replace it and get the new one back; the old password stops working, so paste the new one into Vrbo. Without &#x60;rotate&#x60;, a second request for the same advertiser returns &#x60;409 credentials_already_provisioned&#x60;.
    # @param submit_vrbo_credentials_request [SubmitVrboCredentialsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(SubmitBeds24Credentials200Response, Integer, Hash)>] SubmitBeds24Credentials200Response data, response status code and response headers
    def submit_vrbo_credentials_with_http_info(submit_vrbo_credentials_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.submit_vrbo_credentials ...'
      end
      # verify the required parameter 'submit_vrbo_credentials_request' is set
      if @api_client.config.client_side_validation && submit_vrbo_credentials_request.nil?
        fail ArgumentError, "Missing the required parameter 'submit_vrbo_credentials_request' when calling ConnectApi.submit_vrbo_credentials"
      end
      # resource path
      local_var_path = '/v1/connect/vrbo/credentials'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(submit_vrbo_credentials_request)

      # return_type
      return_type = opts[:debug_return_type] || 'SubmitBeds24Credentials200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.submit_vrbo_credentials",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#submit_vrbo_credentials\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Tokeet OAuth callback
    # Tokeet's OAuth redirect after the host allows or denies access on Tokeet's consent screen. It finishes the Connect session and redirects the host to the hosted Connect page. Called by the host's browser, not by integrators.
    # @param state [String] The signed Connect state Repull sent to Tokeet.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :code Authorization code from Tokeet.
    # @option opts [String] :error Set by Tokeet when the host denied access (&#x60;access_denied&#x60;).
    # @return [nil]
    def tokeet_connect_callback(state, opts = {})
      tokeet_connect_callback_with_http_info(state, opts)
      nil
    end

    # Tokeet OAuth callback
    # Tokeet&#39;s OAuth redirect after the host allows or denies access on Tokeet&#39;s consent screen. It finishes the Connect session and redirects the host to the hosted Connect page. Called by the host&#39;s browser, not by integrators.
    # @param state [String] The signed Connect state Repull sent to Tokeet.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :code Authorization code from Tokeet.
    # @option opts [String] :error Set by Tokeet when the host denied access (&#x60;access_denied&#x60;).
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def tokeet_connect_callback_with_http_info(state, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.tokeet_connect_callback ...'
      end
      # verify the required parameter 'state' is set
      if @api_client.config.client_side_validation && state.nil?
        fail ArgumentError, "Missing the required parameter 'state' when calling ConnectApi.tokeet_connect_callback"
      end
      # resource path
      local_var_path = '/v1/connect/tokeet/callback'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'state'] = state
      query_params[:'code'] = opts[:'code'] if !opts[:'code'].nil?
      query_params[:'error'] = opts[:'error'] if !opts[:'error'].nil?

      # header parameters
      header_params = opts[:header_params] || {}

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.tokeet_connect_callback",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#tokeet_connect_callback\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Change what the app may change in a PMS
    # Turns individual write switches on or off for the connection. Only the switches you send change. Takes effect on the next write — nothing already sent to the PMS is undone. The policy is kept when the PMS is reconnected.  With `reservations.api` off, the reservations API returns `409 pms_writes_off` for bookings on this PMS. With `reservations.website` off, booking sites stop taking bookings for it before the guest is charged.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param update_connect_write_policy_request [UpdateConnectWritePolicyRequest] 
    # @param [Hash] opts the optional parameters
    # @return [GetConnectWritePolicy200Response]
    def update_connect_write_policy(provider, update_connect_write_policy_request, opts = {})
      data, _status_code, _headers = update_connect_write_policy_with_http_info(provider, update_connect_write_policy_request, opts)
      data
    end

    # Change what the app may change in a PMS
    # Turns individual write switches on or off for the connection. Only the switches you send change. Takes effect on the next write — nothing already sent to the PMS is undone. The policy is kept when the PMS is reconnected.  With &#x60;reservations.api&#x60; off, the reservations API returns &#x60;409 pms_writes_off&#x60; for bookings on this PMS. With &#x60;reservations.website&#x60; off, booking sites stop taking bookings for it before the guest is charged.
    # @param provider [String] PMS provider slug (e.g., hostaway, guesty, ownerrez)
    # @param update_connect_write_policy_request [UpdateConnectWritePolicyRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetConnectWritePolicy200Response, Integer, Hash)>] GetConnectWritePolicy200Response data, response status code and response headers
    def update_connect_write_policy_with_http_info(provider, update_connect_write_policy_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.update_connect_write_policy ...'
      end
      # verify the required parameter 'provider' is set
      if @api_client.config.client_side_validation && provider.nil?
        fail ArgumentError, "Missing the required parameter 'provider' when calling ConnectApi.update_connect_write_policy"
      end
      # verify the required parameter 'update_connect_write_policy_request' is set
      if @api_client.config.client_side_validation && update_connect_write_policy_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_connect_write_policy_request' when calling ConnectApi.update_connect_write_policy"
      end
      # resource path
      local_var_path = '/v1/connect/{provider}/write-policy'.sub('{provider}', CGI.escape(provider.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_connect_write_policy_request)

      # return_type
      return_type = opts[:debug_return_type] || 'GetConnectWritePolicy200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.update_connect_write_policy",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#update_connect_write_policy\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Verify Booking.com Hotel IDs: one in a Connect session, or many with an API key
    # Two ways to call it.  **One Hotel ID in a Connect session** (`{ sessionId, hotelId }`, no API key): the manual-paste fallback that closes the hosted Booking.com claim flow. Call this after the customer completes Stage 1 designation in their Booking Extranet (selecting our connectivity provider, named on the hosted Connect page) and pastes their Hotel ID into the hosted picker. Validates the hotel against Booking's property API, persists the connection, kicks off the room import, and transitions the Connect session to `awaiting_room_mapping`. The `sessionId` is the capability token. Sessions in any terminal state are rejected.  **Many Hotel IDs with an API key** (`{ hotelIds: [...] }`, up to 25 per call): claims each property for the API key's workspace and answers `200` with one result per Hotel ID: `claimed`, `awaiting_designation`, `property_already_connected`, `not_found`, `invalid_format` or `error`. Each Hotel ID goes through the same two checks as the hosted claim: Booking.com has authorised us for the property, and no other workspace holds it. A property this workspace already holds answers `claimed` again (its rooms are re-imported). Each Hotel ID runs under its own Connect session (`sessionId` in its result), so its rooms are read and mapped with `GET /v1/connect/booking/rooms?sessionId=` and `POST /v1/connect/booking/map-rooms` exactly like a hosted claim. A Hotel ID still `awaiting_designation` is kept for 48 hours and connected automatically once Booking.com approves it.
    # @param verify_booking_hotel_request [VerifyBookingHotelRequest] 
    # @param [Hash] opts the optional parameters
    # @return [VerifyBookingHotel200Response]
    def verify_booking_hotel(verify_booking_hotel_request, opts = {})
      data, _status_code, _headers = verify_booking_hotel_with_http_info(verify_booking_hotel_request, opts)
      data
    end

    # Verify Booking.com Hotel IDs: one in a Connect session, or many with an API key
    # Two ways to call it.  **One Hotel ID in a Connect session** (&#x60;{ sessionId, hotelId }&#x60;, no API key): the manual-paste fallback that closes the hosted Booking.com claim flow. Call this after the customer completes Stage 1 designation in their Booking Extranet (selecting our connectivity provider, named on the hosted Connect page) and pastes their Hotel ID into the hosted picker. Validates the hotel against Booking&#39;s property API, persists the connection, kicks off the room import, and transitions the Connect session to &#x60;awaiting_room_mapping&#x60;. The &#x60;sessionId&#x60; is the capability token. Sessions in any terminal state are rejected.  **Many Hotel IDs with an API key** (&#x60;{ hotelIds: [...] }&#x60;, up to 25 per call): claims each property for the API key&#39;s workspace and answers &#x60;200&#x60; with one result per Hotel ID: &#x60;claimed&#x60;, &#x60;awaiting_designation&#x60;, &#x60;property_already_connected&#x60;, &#x60;not_found&#x60;, &#x60;invalid_format&#x60; or &#x60;error&#x60;. Each Hotel ID goes through the same two checks as the hosted claim: Booking.com has authorised us for the property, and no other workspace holds it. A property this workspace already holds answers &#x60;claimed&#x60; again (its rooms are re-imported). Each Hotel ID runs under its own Connect session (&#x60;sessionId&#x60; in its result), so its rooms are read and mapped with &#x60;GET /v1/connect/booking/rooms?sessionId&#x3D;&#x60; and &#x60;POST /v1/connect/booking/map-rooms&#x60; exactly like a hosted claim. A Hotel ID still &#x60;awaiting_designation&#x60; is kept for 48 hours and connected automatically once Booking.com approves it.
    # @param verify_booking_hotel_request [VerifyBookingHotelRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(VerifyBookingHotel200Response, Integer, Hash)>] VerifyBookingHotel200Response data, response status code and response headers
    def verify_booking_hotel_with_http_info(verify_booking_hotel_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.verify_booking_hotel ...'
      end
      # verify the required parameter 'verify_booking_hotel_request' is set
      if @api_client.config.client_side_validation && verify_booking_hotel_request.nil?
        fail ArgumentError, "Missing the required parameter 'verify_booking_hotel_request' when calling ConnectApi.verify_booking_hotel"
      end
      # resource path
      local_var_path = '/v1/connect/booking/verify'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(verify_booking_hotel_request)

      # return_type
      return_type = opts[:debug_return_type] || 'VerifyBookingHotel200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ConnectApi.verify_booking_hotel",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#verify_booking_hotel\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Claim a tiket.com property in a Connect session
    # Called by the hosted Connect page and authorized by the Connect session id, not an API key. Start the session with `POST /v1/connect` (`allowedProviders: [\"tiket\"]`) and send the host to its `url`.  The host activates Repull as their channel manager in the tiket.com extranet, then enters their tiket.com Hotel ID (a number). Repull checks with tiket.com, then imports the property's room types and rate plans and maps rooms to listings with the same name (`autoMapped`).  `412 awaiting_activation` means tiket.com has not activated Repull for that Hotel ID yet, or the id is wrong. tiket.com does not announce activations, so the hosted page offers to try again and Repull keeps checking in the background. A property already connected to another workspace returns `409 property_already_connected`.
    # @param verify_tiket_claim_request [VerifyTiketClaimRequest] 
    # @param [Hash] opts the optional parameters
    # @return [TiketConnectClaimResponse]
    def verify_tiket_claim(verify_tiket_claim_request, opts = {})
      data, _status_code, _headers = verify_tiket_claim_with_http_info(verify_tiket_claim_request, opts)
      data
    end

    # Claim a tiket.com property in a Connect session
    # Called by the hosted Connect page and authorized by the Connect session id, not an API key. Start the session with &#x60;POST /v1/connect&#x60; (&#x60;allowedProviders: [\&quot;tiket\&quot;]&#x60;) and send the host to its &#x60;url&#x60;.  The host activates Repull as their channel manager in the tiket.com extranet, then enters their tiket.com Hotel ID (a number). Repull checks with tiket.com, then imports the property&#39;s room types and rate plans and maps rooms to listings with the same name (&#x60;autoMapped&#x60;).  &#x60;412 awaiting_activation&#x60; means tiket.com has not activated Repull for that Hotel ID yet, or the id is wrong. tiket.com does not announce activations, so the hosted page offers to try again and Repull keeps checking in the background. A property already connected to another workspace returns &#x60;409 property_already_connected&#x60;.
    # @param verify_tiket_claim_request [VerifyTiketClaimRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(TiketConnectClaimResponse, Integer, Hash)>] TiketConnectClaimResponse data, response status code and response headers
    def verify_tiket_claim_with_http_info(verify_tiket_claim_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.verify_tiket_claim ...'
      end
      # verify the required parameter 'verify_tiket_claim_request' is set
      if @api_client.config.client_side_validation && verify_tiket_claim_request.nil?
        fail ArgumentError, "Missing the required parameter 'verify_tiket_claim_request' when calling ConnectApi.verify_tiket_claim"
      end
      # resource path
      local_var_path = '/v1/connect/tiket/verify'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(verify_tiket_claim_request)

      # return_type
      return_type = opts[:debug_return_type] || 'TiketConnectClaimResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.verify_tiket_claim",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#verify_tiket_claim\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Sign in with a Vrbo host account
    # `action: login` checks the email and password and answers in seconds: `connected`, `otp_required` (Vrbo sent a code to `destination`) or `failed` with a `reason` (`bad_credentials`, `blocked`, …). `action: otp` submits the code; a refused code comes back as `otp_required` with `reason: bad_code`. `action: resend` (with `accountId`) signs in again with the details already given, so Vrbo sends a new code. `phone_required` means Vrbo accepted the login and its \"complete your profile\" step wants a contact phone: `action: phone` (with `accountId` and `phone`, international format with the country code, any country) fills it in, then answers like the others (`otp_required` when Vrbo texts a code to that number; `phone_required` with `reason: bad_phone` when Vrbo refuses it). `phone_choice_required` means the Vrbo account has more than one phone: `phoneOptions` lists the masked numbers and `action: phone_choice` (with `accountId` and `option`, the chosen `index`) sends the code to that number, answering `otp_required`.  Signing in imports nothing. `accessType` (`full_access` or `messaging`, when the session did not lock it) is the host's choice of whether mapped listings push the calendar. The import starts when the mapping is confirmed.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param vrbo_login_request [VrboLoginRequest] 
    # @param [Hash] opts the optional parameters
    # @return [VrboLogin200Response]
    def vrbo_login(vrbo_login_request, opts = {})
      data, _status_code, _headers = vrbo_login_with_http_info(vrbo_login_request, opts)
      data
    end

    # Sign in with a Vrbo host account
    # &#x60;action: login&#x60; checks the email and password and answers in seconds: &#x60;connected&#x60;, &#x60;otp_required&#x60; (Vrbo sent a code to &#x60;destination&#x60;) or &#x60;failed&#x60; with a &#x60;reason&#x60; (&#x60;bad_credentials&#x60;, &#x60;blocked&#x60;, …). &#x60;action: otp&#x60; submits the code; a refused code comes back as &#x60;otp_required&#x60; with &#x60;reason: bad_code&#x60;. &#x60;action: resend&#x60; (with &#x60;accountId&#x60;) signs in again with the details already given, so Vrbo sends a new code. &#x60;phone_required&#x60; means Vrbo accepted the login and its \&quot;complete your profile\&quot; step wants a contact phone: &#x60;action: phone&#x60; (with &#x60;accountId&#x60; and &#x60;phone&#x60;, international format with the country code, any country) fills it in, then answers like the others (&#x60;otp_required&#x60; when Vrbo texts a code to that number; &#x60;phone_required&#x60; with &#x60;reason: bad_phone&#x60; when Vrbo refuses it). &#x60;phone_choice_required&#x60; means the Vrbo account has more than one phone: &#x60;phoneOptions&#x60; lists the masked numbers and &#x60;action: phone_choice&#x60; (with &#x60;accountId&#x60; and &#x60;option&#x60;, the chosen &#x60;index&#x60;) sends the code to that number, answering &#x60;otp_required&#x60;.  Signing in imports nothing. &#x60;accessType&#x60; (&#x60;full_access&#x60; or &#x60;messaging&#x60;, when the session did not lock it) is the host&#39;s choice of whether mapped listings push the calendar. The import starts when the mapping is confirmed.  Called by the hosted Connect page. No API key — the session ID is the capability token.
    # @param vrbo_login_request [VrboLoginRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(VrboLogin200Response, Integer, Hash)>] VrboLogin200Response data, response status code and response headers
    def vrbo_login_with_http_info(vrbo_login_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.vrbo_login ...'
      end
      # verify the required parameter 'vrbo_login_request' is set
      if @api_client.config.client_side_validation && vrbo_login_request.nil?
        fail ArgumentError, "Missing the required parameter 'vrbo_login_request' when calling ConnectApi.vrbo_login"
      end
      # resource path
      local_var_path = '/v1/connect/vrbo-login/session'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(vrbo_login_request)

      # return_type
      return_type = opts[:debug_return_type] || 'VrboLogin200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.vrbo_login",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#vrbo_login\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Zeevou OAuth callback
    # Zeevou's OAuth redirect after the host allows or denies access on Zeevou's consent screen. It finishes the Connect session and redirects the host to the hosted Connect page. Called by the host's browser, not by integrators.
    # @param state [String] The signed Connect state Repull sent to Zeevou.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :code Authorization code from Zeevou.
    # @option opts [String] :error Set by Zeevou when the host denied access (&#x60;access_denied&#x60;).
    # @return [nil]
    def zeevou_connect_callback(state, opts = {})
      zeevou_connect_callback_with_http_info(state, opts)
      nil
    end

    # Zeevou OAuth callback
    # Zeevou&#39;s OAuth redirect after the host allows or denies access on Zeevou&#39;s consent screen. It finishes the Connect session and redirects the host to the hosted Connect page. Called by the host&#39;s browser, not by integrators.
    # @param state [String] The signed Connect state Repull sent to Zeevou.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :code Authorization code from Zeevou.
    # @option opts [String] :error Set by Zeevou when the host denied access (&#x60;access_denied&#x60;).
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def zeevou_connect_callback_with_http_info(state, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ConnectApi.zeevou_connect_callback ...'
      end
      # verify the required parameter 'state' is set
      if @api_client.config.client_side_validation && state.nil?
        fail ArgumentError, "Missing the required parameter 'state' when calling ConnectApi.zeevou_connect_callback"
      end
      # resource path
      local_var_path = '/v1/connect/zeevou/callback'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'state'] = state
      query_params[:'code'] = opts[:'code'] if !opts[:'code'].nil?
      query_params[:'error'] = opts[:'error'] if !opts[:'error'].nil?

      # header parameters
      header_params = opts[:header_params] || {}

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || []

      new_options = opts.merge(
        :operation => :"ConnectApi.zeevou_connect_callback",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ConnectApi#zeevou_connect_callback\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
