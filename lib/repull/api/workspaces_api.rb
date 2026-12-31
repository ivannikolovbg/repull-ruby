=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class WorkspacesApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Open a demo sandbox
    # Opens a demo sandbox for this workspace, so you (or your coding agent) can build before connecting a real account: three listings with a year of calendar, about 190 reservations with guests, conversations and messages, reviews, inquiries and payouts, all made up. Returns the existing sandbox when there is one (200), so calling it again is safe; a new one is 201. Read it with your own API key plus `X-Workspace-Id: <workspaceId>`. It is read-only: every write is refused with `403 sandbox_read_only`, which names the real connect step, and every response from it carries `isDemo: true` and the `X-Repull-Demo: true` header. A sandbox is not a sub-workspace: it is not on your plan and its listings are never billed.
    # @param [Hash] opts the optional parameters
    # @return [CreateSandbox200Response]
    def create_sandbox(opts = {})
      data, _status_code, _headers = create_sandbox_with_http_info(opts)
      data
    end

    # Open a demo sandbox
    # Opens a demo sandbox for this workspace, so you (or your coding agent) can build before connecting a real account: three listings with a year of calendar, about 190 reservations with guests, conversations and messages, reviews, inquiries and payouts, all made up. Returns the existing sandbox when there is one (200), so calling it again is safe; a new one is 201. Read it with your own API key plus &#x60;X-Workspace-Id: &lt;workspaceId&gt;&#x60;. It is read-only: every write is refused with &#x60;403 sandbox_read_only&#x60;, which names the real connect step, and every response from it carries &#x60;isDemo: true&#x60; and the &#x60;X-Repull-Demo: true&#x60; header. A sandbox is not a sub-workspace: it is not on your plan and its listings are never billed.
    # @param [Hash] opts the optional parameters
    # @return [Array<(CreateSandbox200Response, Integer, Hash)>] CreateSandbox200Response data, response status code and response headers
    def create_sandbox_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: WorkspacesApi.create_sandbox ...'
      end
      # resource path
      local_var_path = '/v1/sandbox'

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
      return_type = opts[:debug_return_type] || 'CreateSandbox200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"WorkspacesApi.create_sandbox",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: WorkspacesApi#create_sandbox\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Deactivate a workspace
    # Offboard one of your customers. Disconnects every account still connected in the sub-workspace (Airbnb hosts, Booking.com properties, Booking.com Extranet logins, Vrbo sign-ins, Expedia logins, PMSs), deactivates its listings so they stop counting toward your plan, and marks the workspace inactive. Nothing is deleted: its listings, reservations and conversations are kept, and it stays in `GET /v1/workspaces` with `active: false` and `deactivatedAt`. Nothing else is changed on the channels themselves, except that each Airbnb listing is released on Airbnb, as `DELETE /v1/connect/airbnb` does: Airbnb stops syncing it with Repull, and the listing stays live there. Calling it again is safe. Undo it with `POST /v1/workspaces/{workspaceId}/reactivate`. Workspace names don't have to be unique; the `workspaceId` (or your own `externalRef`) identifies a workspace.
    # @param workspace_id [String] A &#x60;workspaceId&#x60; from &#x60;GET /v1/workspaces&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [DeactivateWorkspace200Response]
    def deactivate_workspace(workspace_id, opts = {})
      data, _status_code, _headers = deactivate_workspace_with_http_info(workspace_id, opts)
      data
    end

    # Deactivate a workspace
    # Offboard one of your customers. Disconnects every account still connected in the sub-workspace (Airbnb hosts, Booking.com properties, Booking.com Extranet logins, Vrbo sign-ins, Expedia logins, PMSs), deactivates its listings so they stop counting toward your plan, and marks the workspace inactive. Nothing is deleted: its listings, reservations and conversations are kept, and it stays in &#x60;GET /v1/workspaces&#x60; with &#x60;active: false&#x60; and &#x60;deactivatedAt&#x60;. Nothing else is changed on the channels themselves, except that each Airbnb listing is released on Airbnb, as &#x60;DELETE /v1/connect/airbnb&#x60; does: Airbnb stops syncing it with Repull, and the listing stays live there. Calling it again is safe. Undo it with &#x60;POST /v1/workspaces/{workspaceId}/reactivate&#x60;. Workspace names don&#39;t have to be unique; the &#x60;workspaceId&#x60; (or your own &#x60;externalRef&#x60;) identifies a workspace.
    # @param workspace_id [String] A &#x60;workspaceId&#x60; from &#x60;GET /v1/workspaces&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [Array<(DeactivateWorkspace200Response, Integer, Hash)>] DeactivateWorkspace200Response data, response status code and response headers
    def deactivate_workspace_with_http_info(workspace_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: WorkspacesApi.deactivate_workspace ...'
      end
      # verify the required parameter 'workspace_id' is set
      if @api_client.config.client_side_validation && workspace_id.nil?
        fail ArgumentError, "Missing the required parameter 'workspace_id' when calling WorkspacesApi.deactivate_workspace"
      end
      # resource path
      local_var_path = '/v1/workspaces/{workspaceId}/deactivate'.sub('{workspaceId}', CGI.escape(workspace_id.to_s))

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
      return_type = opts[:debug_return_type] || 'DeactivateWorkspace200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"WorkspacesApi.deactivate_workspace",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: WorkspacesApi#deactivate_workspace\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get the demo sandbox
    # The demo sandbox this workspace opened with `POST /v1/sandbox`, or `404` when it has none. Call it on your own workspace (no `X-Workspace-Id`).
    # @param [Hash] opts the optional parameters
    # @return [GetSandbox200Response]
    def get_sandbox(opts = {})
      data, _status_code, _headers = get_sandbox_with_http_info(opts)
      data
    end

    # Get the demo sandbox
    # The demo sandbox this workspace opened with &#x60;POST /v1/sandbox&#x60;, or &#x60;404&#x60; when it has none. Call it on your own workspace (no &#x60;X-Workspace-Id&#x60;).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetSandbox200Response, Integer, Hash)>] GetSandbox200Response data, response status code and response headers
    def get_sandbox_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: WorkspacesApi.get_sandbox ...'
      end
      # resource path
      local_var_path = '/v1/sandbox'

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
      return_type = opts[:debug_return_type] || 'GetSandbox200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"WorkspacesApi.get_sandbox",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: WorkspacesApi#get_sandbox\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List workspaces
    # Every sub-workspace your workspace has opened, newest first: one per customer of yours, created by `POST /v1/connect` with `workspace` (or by Repull Migrate). Read or write a workspace's data by sending its `workspaceId` as `X-Workspace-Id`. Its webhook events arrive on your own webhook endpoints, tagged with `workspaceId`. Page with `pagination.nextCursor`.  **Deactivated workspaces are hidden by default** (changed 2026-12-15; before then every workspace was listed). Pass `?active=false` to list only deactivated workspaces, or `?active=all` to list both. A lookup by `externalRef` without `active` still finds a deactivated workspace. The filter applies before paging, so `pagination.total` and `nextCursor` count only the workspaces that match.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :limit  (default to 25)
    # @option opts [String] :cursor &#x60;pagination.nextCursor&#x60; from the previous page.
    # @option opts [String] :external_ref Only the workspace you tagged with this &#x60;externalRef&#x60; (your own id for the customer). Without &#x60;active&#x60;, this finds the workspace even when it is deactivated; pass &#x60;active&#x60; to filter the lookup too.
    # @option opts [String] :active &#x60;true&#x60; lists active workspaces only, &#x60;false&#x60; only deactivated ones, &#x60;all&#x60; both. Left out, it works as &#x60;true&#x60;, except with &#x60;externalRef&#x60;, which then finds the workspace whether it is active or not. The default changed on 2026-12-15: before then deactivated workspaces were always listed. Any other value returns 422 &#x60;invalid_params&#x60; with &#x60;field: active&#x60;.
    # @return [ListWorkspaces200Response]
    def list_workspaces(opts = {})
      data, _status_code, _headers = list_workspaces_with_http_info(opts)
      data
    end

    # List workspaces
    # Every sub-workspace your workspace has opened, newest first: one per customer of yours, created by &#x60;POST /v1/connect&#x60; with &#x60;workspace&#x60; (or by Repull Migrate). Read or write a workspace&#39;s data by sending its &#x60;workspaceId&#x60; as &#x60;X-Workspace-Id&#x60;. Its webhook events arrive on your own webhook endpoints, tagged with &#x60;workspaceId&#x60;. Page with &#x60;pagination.nextCursor&#x60;.  **Deactivated workspaces are hidden by default** (changed 2026-12-15; before then every workspace was listed). Pass &#x60;?active&#x3D;false&#x60; to list only deactivated workspaces, or &#x60;?active&#x3D;all&#x60; to list both. A lookup by &#x60;externalRef&#x60; without &#x60;active&#x60; still finds a deactivated workspace. The filter applies before paging, so &#x60;pagination.total&#x60; and &#x60;nextCursor&#x60; count only the workspaces that match.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :limit  (default to 25)
    # @option opts [String] :cursor &#x60;pagination.nextCursor&#x60; from the previous page.
    # @option opts [String] :external_ref Only the workspace you tagged with this &#x60;externalRef&#x60; (your own id for the customer). Without &#x60;active&#x60;, this finds the workspace even when it is deactivated; pass &#x60;active&#x60; to filter the lookup too.
    # @option opts [String] :active &#x60;true&#x60; lists active workspaces only, &#x60;false&#x60; only deactivated ones, &#x60;all&#x60; both. Left out, it works as &#x60;true&#x60;, except with &#x60;externalRef&#x60;, which then finds the workspace whether it is active or not. The default changed on 2026-12-15: before then deactivated workspaces were always listed. Any other value returns 422 &#x60;invalid_params&#x60; with &#x60;field: active&#x60;.
    # @return [Array<(ListWorkspaces200Response, Integer, Hash)>] ListWorkspaces200Response data, response status code and response headers
    def list_workspaces_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: WorkspacesApi.list_workspaces ...'
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 100
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling WorkspacesApi.list_workspaces, must be smaller than or equal to 100.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling WorkspacesApi.list_workspaces, must be greater than or equal to 1.'
      end

      allowable_values = ["true", "false", "all"]
      if @api_client.config.client_side_validation && opts[:'active'] && !allowable_values.include?(opts[:'active'])
        fail ArgumentError, "invalid value for \"active\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/workspaces'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
      query_params[:'externalRef'] = opts[:'external_ref'] if !opts[:'external_ref'].nil?
      query_params[:'active'] = opts[:'active'] if !opts[:'active'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListWorkspaces200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"WorkspacesApi.list_workspaces",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: WorkspacesApi#list_workspaces\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Reactivate a workspace
    # Undo `POST /v1/workspaces/{workspaceId}/deactivate`. The workspace is active again and the listings the deactivation switched off are switched back on; listings that were already inactive before it stay inactive. Reactivated listings count toward your plan again, so a reactivation that would exceed your plan's listing cap is refused with `402 listings_limit_exceeded` and nothing changes. Accounts stay disconnected: have your customer reconnect each one through Connect (`POST /v1/connect` with `X-Workspace-Id` set to this workspace). Calling it on an active workspace changes nothing.
    # @param workspace_id [String] A &#x60;workspaceId&#x60; from &#x60;GET /v1/workspaces&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [ReactivateWorkspace200Response]
    def reactivate_workspace(workspace_id, opts = {})
      data, _status_code, _headers = reactivate_workspace_with_http_info(workspace_id, opts)
      data
    end

    # Reactivate a workspace
    # Undo &#x60;POST /v1/workspaces/{workspaceId}/deactivate&#x60;. The workspace is active again and the listings the deactivation switched off are switched back on; listings that were already inactive before it stay inactive. Reactivated listings count toward your plan again, so a reactivation that would exceed your plan&#39;s listing cap is refused with &#x60;402 listings_limit_exceeded&#x60; and nothing changes. Accounts stay disconnected: have your customer reconnect each one through Connect (&#x60;POST /v1/connect&#x60; with &#x60;X-Workspace-Id&#x60; set to this workspace). Calling it on an active workspace changes nothing.
    # @param workspace_id [String] A &#x60;workspaceId&#x60; from &#x60;GET /v1/workspaces&#x60;.
    # @param [Hash] opts the optional parameters
    # @return [Array<(ReactivateWorkspace200Response, Integer, Hash)>] ReactivateWorkspace200Response data, response status code and response headers
    def reactivate_workspace_with_http_info(workspace_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: WorkspacesApi.reactivate_workspace ...'
      end
      # verify the required parameter 'workspace_id' is set
      if @api_client.config.client_side_validation && workspace_id.nil?
        fail ArgumentError, "Missing the required parameter 'workspace_id' when calling WorkspacesApi.reactivate_workspace"
      end
      # resource path
      local_var_path = '/v1/workspaces/{workspaceId}/reactivate'.sub('{workspaceId}', CGI.escape(workspace_id.to_s))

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
      return_type = opts[:debug_return_type] || 'ReactivateWorkspace200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"WorkspacesApi.reactivate_workspace",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: WorkspacesApi#reactivate_workspace\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
