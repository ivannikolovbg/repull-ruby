=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class HotelsApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Create a group hold
    # Holds `quantity` units of each listing (room type) for every night from `startDate` to the night before `endDate` (a line may narrow its own dates), in the property's PMS first, then here. `status`: `confirmed` (contracted), `tentative` (default) or `inquiry` (a lead). Book the group's rooms with `POST /v1/reservations` → `groupHoldId`; release what is left with `DELETE /v1/group-holds/{id}`.  ### Providers  | Provider | Group holds | |---|---| | Cloudbeds | ✓ (allotment blocks). Each hold belongs to a Cloudbeds group: send its `groupCode`, or one is created where the account allows it — otherwise `422 pms_rejected` says to create the group in Cloudbeds. | | Mews, Booking.com, tiket.com, vacation-rental PMSs | `422 pms_write_unsupported` |  `GET /v1/listings/{id}` → `capabilities.inventory.groupHolds` says what each listing supports.  The connection's write policy applies: with `reservations.api` off, `409 pms_writes_off`.
    # @param group_hold_create_request [GroupHoldCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [GroupHold]
    def create_group_hold(group_hold_create_request, opts = {})
      data, _status_code, _headers = create_group_hold_with_http_info(group_hold_create_request, opts)
      data
    end

    # Create a group hold
    # Holds &#x60;quantity&#x60; units of each listing (room type) for every night from &#x60;startDate&#x60; to the night before &#x60;endDate&#x60; (a line may narrow its own dates), in the property&#39;s PMS first, then here. &#x60;status&#x60;: &#x60;confirmed&#x60; (contracted), &#x60;tentative&#x60; (default) or &#x60;inquiry&#x60; (a lead). Book the group&#39;s rooms with &#x60;POST /v1/reservations&#x60; → &#x60;groupHoldId&#x60;; release what is left with &#x60;DELETE /v1/group-holds/{id}&#x60;.  ### Providers  | Provider | Group holds | |---|---| | Cloudbeds | ✓ (allotment blocks). Each hold belongs to a Cloudbeds group: send its &#x60;groupCode&#x60;, or one is created where the account allows it — otherwise &#x60;422 pms_rejected&#x60; says to create the group in Cloudbeds. | | Mews, Booking.com, tiket.com, vacation-rental PMSs | &#x60;422 pms_write_unsupported&#x60; |  &#x60;GET /v1/listings/{id}&#x60; → &#x60;capabilities.inventory.groupHolds&#x60; says what each listing supports.  The connection&#39;s write policy applies: with &#x60;reservations.api&#x60; off, &#x60;409 pms_writes_off&#x60;.
    # @param group_hold_create_request [GroupHoldCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(GroupHold, Integer, Hash)>] GroupHold data, response status code and response headers
    def create_group_hold_with_http_info(group_hold_create_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.create_group_hold ...'
      end
      # verify the required parameter 'group_hold_create_request' is set
      if @api_client.config.client_side_validation && group_hold_create_request.nil?
        fail ArgumentError, "Missing the required parameter 'group_hold_create_request' when calling HotelsApi.create_group_hold"
      end
      # resource path
      local_var_path = '/v1/group-holds'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(group_hold_create_request)

      # return_type
      return_type = opts[:debug_return_type] || 'GroupHold'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.create_group_hold",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#create_group_hold\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Block units
    # Takes units out of sale in the property's PMS, then records the block here. One block may cover units of several room types of one property.  - `blocked` — out of sale (owner stay, event). - `out_of_service` — out of order (maintenance). - `hold` — kept for a guest (`guest`) for `holdHours`; when it lapses the PMS releases the units.  `endDate` is exclusive, like a checkout date. Units come from `GET /v1/listings/{id}/units`.  ### Providers  | Provider | `blocked` / `out_of_service` | `hold` | |---|---|---| | Cloudbeds | ✓ (room blocks) | ✓ (courtesy hold; needs `guest.email` and `guest.phone`, up to 8,760 hours) | | Mews, Booking.com, tiket.com, vacation-rental PMSs | `422 pms_write_unsupported` | `422 pms_write_unsupported` |  `GET /v1/listings/{id}` → `capabilities.inventory` says what each listing supports.  The connection's write policy applies: with `reservations.api` off, `409 pms_writes_off`.
    # @param unit_block_create_request [UnitBlockCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UnitBlock]
    def create_unit_block(unit_block_create_request, opts = {})
      data, _status_code, _headers = create_unit_block_with_http_info(unit_block_create_request, opts)
      data
    end

    # Block units
    # Takes units out of sale in the property&#39;s PMS, then records the block here. One block may cover units of several room types of one property.  - &#x60;blocked&#x60; — out of sale (owner stay, event). - &#x60;out_of_service&#x60; — out of order (maintenance). - &#x60;hold&#x60; — kept for a guest (&#x60;guest&#x60;) for &#x60;holdHours&#x60;; when it lapses the PMS releases the units.  &#x60;endDate&#x60; is exclusive, like a checkout date. Units come from &#x60;GET /v1/listings/{id}/units&#x60;.  ### Providers  | Provider | &#x60;blocked&#x60; / &#x60;out_of_service&#x60; | &#x60;hold&#x60; | |---|---|---| | Cloudbeds | ✓ (room blocks) | ✓ (courtesy hold; needs &#x60;guest.email&#x60; and &#x60;guest.phone&#x60;, up to 8,760 hours) | | Mews, Booking.com, tiket.com, vacation-rental PMSs | &#x60;422 pms_write_unsupported&#x60; | &#x60;422 pms_write_unsupported&#x60; |  &#x60;GET /v1/listings/{id}&#x60; → &#x60;capabilities.inventory&#x60; says what each listing supports.  The connection&#39;s write policy applies: with &#x60;reservations.api&#x60; off, &#x60;409 pms_writes_off&#x60;.
    # @param unit_block_create_request [UnitBlockCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UnitBlock, Integer, Hash)>] UnitBlock data, response status code and response headers
    def create_unit_block_with_http_info(unit_block_create_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.create_unit_block ...'
      end
      # verify the required parameter 'unit_block_create_request' is set
      if @api_client.config.client_side_validation && unit_block_create_request.nil?
        fail ArgumentError, "Missing the required parameter 'unit_block_create_request' when calling HotelsApi.create_unit_block"
      end
      # resource path
      local_var_path = '/v1/unit-blocks'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(unit_block_create_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UnitBlock'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.create_unit_block",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#create_unit_block\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Release a group hold
    # Releases the hold's unbooked units back to sale: in the PMS first, then here. Bookings already made against it stay. Refused with `422 pms_write_unsupported` where the provider cannot, and `409 pms_writes_off` when the connection's write policy turns API writes off. Refused with `403 listing_inactive` while the hold covers a listing that is inactive in Repull.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [InventoryDeleted]
    def delete_group_hold(id, opts = {})
      data, _status_code, _headers = delete_group_hold_with_http_info(id, opts)
      data
    end

    # Release a group hold
    # Releases the hold&#39;s unbooked units back to sale: in the PMS first, then here. Bookings already made against it stay. Refused with &#x60;422 pms_write_unsupported&#x60; where the provider cannot, and &#x60;409 pms_writes_off&#x60; when the connection&#39;s write policy turns API writes off. Refused with &#x60;403 listing_inactive&#x60; while the hold covers a listing that is inactive in Repull.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(InventoryDeleted, Integer, Hash)>] InventoryDeleted data, response status code and response headers
    def delete_group_hold_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.delete_group_hold ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling HotelsApi.delete_group_hold"
      end
      # resource path
      local_var_path = '/v1/group-holds/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'InventoryDeleted'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.delete_group_hold",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#delete_group_hold\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Remove a unit block
    # Puts the block's units back on sale: removed in the PMS first, then here. A block the PMS no longer has is removed here too. Refused with `422 pms_write_unsupported` where the provider cannot remove blocks, and `409 pms_writes_off` when the connection's write policy turns API writes off. Refused with `403 listing_inactive` while the block covers a listing that is inactive in Repull.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [InventoryDeleted]
    def delete_unit_block(id, opts = {})
      data, _status_code, _headers = delete_unit_block_with_http_info(id, opts)
      data
    end

    # Remove a unit block
    # Puts the block&#39;s units back on sale: removed in the PMS first, then here. A block the PMS no longer has is removed here too. Refused with &#x60;422 pms_write_unsupported&#x60; where the provider cannot remove blocks, and &#x60;409 pms_writes_off&#x60; when the connection&#39;s write policy turns API writes off. Refused with &#x60;403 listing_inactive&#x60; while the block covers a listing that is inactive in Repull.
    # @param id [String] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(InventoryDeleted, Integer, Hash)>] InventoryDeleted data, response status code and response headers
    def delete_unit_block_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.delete_unit_block ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling HotelsApi.delete_unit_block"
      end
      # resource path
      local_var_path = '/v1/unit-blocks/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'InventoryDeleted'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.delete_unit_block",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#delete_unit_block\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a group hold
    # One hold with units held and booked per listing and night. Units on listings that are inactive in Repull are left out; a hold only on inactive listings answers `403 listing_inactive`.
    # @param id [String] The hold id — the code bookings reference (&#x60;groupHoldId&#x60;).
    # @param [Hash] opts the optional parameters
    # @return [GroupHold]
    def get_group_hold(id, opts = {})
      data, _status_code, _headers = get_group_hold_with_http_info(id, opts)
      data
    end

    # Get a group hold
    # One hold with units held and booked per listing and night. Units on listings that are inactive in Repull are left out; a hold only on inactive listings answers &#x60;403 listing_inactive&#x60;.
    # @param id [String] The hold id — the code bookings reference (&#x60;groupHoldId&#x60;).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GroupHold, Integer, Hash)>] GroupHold data, response status code and response headers
    def get_group_hold_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.get_group_hold ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling HotelsApi.get_group_hold"
      end
      # resource path
      local_var_path = '/v1/group-holds/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GroupHold'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.get_group_hold",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#get_group_hold\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a hotel
    # One hotel with its room types. `id` is from `GET /v1/hotels`, or a listing's `hotel.id`.
    # @param id [String] A hotel id from &#x60;GET /v1/hotels&#x60;, or a listing&#39;s &#x60;hotel.id&#x60;: a Repull hotel id (&#x60;30910&#x60;), &#x60;booking:&lt;hotelId&gt;&#x60; for a Booking.com property, or &#x60;airbnb:&lt;propertyId&gt;&#x60; for an Airbnb property.
    # @param [Hash] opts the optional parameters
    # @return [GetHotel200Response]
    def get_hotel(id, opts = {})
      data, _status_code, _headers = get_hotel_with_http_info(id, opts)
      data
    end

    # Get a hotel
    # One hotel with its room types. &#x60;id&#x60; is from &#x60;GET /v1/hotels&#x60;, or a listing&#39;s &#x60;hotel.id&#x60;.
    # @param id [String] A hotel id from &#x60;GET /v1/hotels&#x60;, or a listing&#39;s &#x60;hotel.id&#x60;: a Repull hotel id (&#x60;30910&#x60;), &#x60;booking:&lt;hotelId&gt;&#x60; for a Booking.com property, or &#x60;airbnb:&lt;propertyId&gt;&#x60; for an Airbnb property.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetHotel200Response, Integer, Hash)>] GetHotel200Response data, response status code and response headers
    def get_hotel_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.get_hotel ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling HotelsApi.get_hotel"
      end
      pattern = Regexp.new(/^(booking:|airbnb:)?\d+$/)
      if @api_client.config.client_side_validation && id !~ pattern
        fail ArgumentError, "invalid value for 'id' when calling HotelsApi.get_hotel, must conform to the pattern #{pattern}."
      end

      # resource path
      local_var_path = '/v1/hotels/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetHotel200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.get_hotel",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#get_hotel\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a unit block
    # One block with every unit it covers. Units on listings that are inactive in Repull are left out; a block only on inactive listings answers `403 listing_inactive`.
    # @param id [String] The block id (the PMS&#39;s id, e.g. a Cloudbeds room block id).
    # @param [Hash] opts the optional parameters
    # @return [UnitBlock]
    def get_unit_block(id, opts = {})
      data, _status_code, _headers = get_unit_block_with_http_info(id, opts)
      data
    end

    # Get a unit block
    # One block with every unit it covers. Units on listings that are inactive in Repull are left out; a block only on inactive listings answers &#x60;403 listing_inactive&#x60;.
    # @param id [String] The block id (the PMS&#39;s id, e.g. a Cloudbeds room block id).
    # @param [Hash] opts the optional parameters
    # @return [Array<(UnitBlock, Integer, Hash)>] UnitBlock data, response status code and response headers
    def get_unit_block_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.get_unit_block ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling HotelsApi.get_unit_block"
      end
      # resource path
      local_var_path = '/v1/unit-blocks/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'UnitBlock'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.get_unit_block",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#get_unit_block\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List group holds
    # Inventory held for groups (weddings, tours, events): per listing (room type) and night, how many units are held and how many are already booked against the hold. Holds made in the PMS appear too, refreshed on every sync. Book against a hold with `POST /v1/reservations` → `groupHoldId`. See the Multi-unit bookings, blocks & holds guide. Units on listings that are inactive in Repull are left out, and a hold only on inactive listings is not listed.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :listing_id Only holds on this listing (room type).
    # @option opts [String] :hotel_id Only holds on this hotel&#39;s room types (&#x60;GET /v1/hotels&#x60;).
    # @option opts [Date] :start_date Holds that end after this date.
    # @option opts [Date] :end_date Holds that start before this date.
    # @option opts [String] :status 
    # @option opts [Integer] :limit Max items per page (cap is 100; over-cap returns 422). (default to 25)
    # @option opts [String] :cursor Opaque base64 cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @return [ListGroupHolds200Response]
    def list_group_holds(opts = {})
      data, _status_code, _headers = list_group_holds_with_http_info(opts)
      data
    end

    # List group holds
    # Inventory held for groups (weddings, tours, events): per listing (room type) and night, how many units are held and how many are already booked against the hold. Holds made in the PMS appear too, refreshed on every sync. Book against a hold with &#x60;POST /v1/reservations&#x60; → &#x60;groupHoldId&#x60;. See the Multi-unit bookings, blocks &amp; holds guide. Units on listings that are inactive in Repull are left out, and a hold only on inactive listings is not listed.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :listing_id Only holds on this listing (room type).
    # @option opts [String] :hotel_id Only holds on this hotel&#39;s room types (&#x60;GET /v1/hotels&#x60;).
    # @option opts [Date] :start_date Holds that end after this date.
    # @option opts [Date] :end_date Holds that start before this date.
    # @option opts [String] :status 
    # @option opts [Integer] :limit Max items per page (cap is 100; over-cap returns 422). (default to 25)
    # @option opts [String] :cursor Opaque base64 cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @return [Array<(ListGroupHolds200Response, Integer, Hash)>] ListGroupHolds200Response data, response status code and response headers
    def list_group_holds_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.list_group_holds ...'
      end
      allowable_values = ["confirmed", "tentative", "inquiry"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 100
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling HotelsApi.list_group_holds, must be smaller than or equal to 100.'
      end

      # resource path
      local_var_path = '/v1/group-holds'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'listingId'] = opts[:'listing_id'] if !opts[:'listing_id'].nil?
      query_params[:'hotelId'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?
      query_params[:'startDate'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'endDate'] = opts[:'end_date'] if !opts[:'end_date'].nil?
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
      return_type = opts[:debug_return_type] || 'ListGroupHolds200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.list_group_holds",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#list_group_holds\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List hotels
    # Your workspace's hotels: hotels from a hotel PMS (Cloudbeds, Mews), Booking.com properties with several room types or rooms, and Airbnb multi-unit properties (id `airbnb:<propertyId>`, with `name`, `status` and `hostId`; a property with no rooms yet is listed too). Each room type is a listing — `GET /v1/hotels/{id}` lists them with their room counts. A hotel itself is never booked: availability, prices and reservations live on its room types. See the Hotels & multi-unit guide.
    # @param [Hash] opts the optional parameters
    # @return [ListHotels200Response]
    def list_hotels(opts = {})
      data, _status_code, _headers = list_hotels_with_http_info(opts)
      data
    end

    # List hotels
    # Your workspace&#39;s hotels: hotels from a hotel PMS (Cloudbeds, Mews), Booking.com properties with several room types or rooms, and Airbnb multi-unit properties (id &#x60;airbnb:&lt;propertyId&gt;&#x60;, with &#x60;name&#x60;, &#x60;status&#x60; and &#x60;hostId&#x60;; a property with no rooms yet is listed too). Each room type is a listing — &#x60;GET /v1/hotels/{id}&#x60; lists them with their room counts. A hotel itself is never booked: availability, prices and reservations live on its room types. See the Hotels &amp; multi-unit guide.
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListHotels200Response, Integer, Hash)>] ListHotels200Response data, response status code and response headers
    def list_hotels_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.list_hotels ...'
      end
      # resource path
      local_var_path = '/v1/hotels'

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
      return_type = opts[:debug_return_type] || 'ListHotels200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.list_hotels",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#list_hotels\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List unit blocks
    # Units taken out of sale for a date range: `blocked` (owner stays, events, house use), `out_of_service` (maintenance) and `hold` (kept for a named guest until it lapses). Blocks made in the PMS appear too, refreshed on every sync. One entry per block, with every unit it covers. Overlapping filter: `startDate`/`endDate` return blocks that touch the range. Blocked units count as taken in `GET /v1/availability/{propertyId}` → `units`. See the Multi-unit bookings, blocks & holds guide. Units on listings that are inactive in Repull are left out, and a block only on inactive listings is not listed.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :listing_id Only blocks on this listing (room type).
    # @option opts [String] :hotel_id Only blocks on this hotel&#39;s room types (&#x60;GET /v1/hotels&#x60;).
    # @option opts [Date] :start_date Blocks that end after this date.
    # @option opts [Date] :end_date Blocks that start before this date.
    # @option opts [String] :type 
    # @option opts [Integer] :limit Max items per page (cap is 100; over-cap returns 422). (default to 25)
    # @option opts [String] :cursor Opaque base64 cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @return [ListUnitBlocks200Response]
    def list_unit_blocks(opts = {})
      data, _status_code, _headers = list_unit_blocks_with_http_info(opts)
      data
    end

    # List unit blocks
    # Units taken out of sale for a date range: &#x60;blocked&#x60; (owner stays, events, house use), &#x60;out_of_service&#x60; (maintenance) and &#x60;hold&#x60; (kept for a named guest until it lapses). Blocks made in the PMS appear too, refreshed on every sync. One entry per block, with every unit it covers. Overlapping filter: &#x60;startDate&#x60;/&#x60;endDate&#x60; return blocks that touch the range. Blocked units count as taken in &#x60;GET /v1/availability/{propertyId}&#x60; → &#x60;units&#x60;. See the Multi-unit bookings, blocks &amp; holds guide. Units on listings that are inactive in Repull are left out, and a block only on inactive listings is not listed.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :listing_id Only blocks on this listing (room type).
    # @option opts [String] :hotel_id Only blocks on this hotel&#39;s room types (&#x60;GET /v1/hotels&#x60;).
    # @option opts [Date] :start_date Blocks that end after this date.
    # @option opts [Date] :end_date Blocks that start before this date.
    # @option opts [String] :type 
    # @option opts [Integer] :limit Max items per page (cap is 100; over-cap returns 422). (default to 25)
    # @option opts [String] :cursor Opaque base64 cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @return [Array<(ListUnitBlocks200Response, Integer, Hash)>] ListUnitBlocks200Response data, response status code and response headers
    def list_unit_blocks_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: HotelsApi.list_unit_blocks ...'
      end
      allowable_values = ["blocked", "out_of_service", "hold"]
      if @api_client.config.client_side_validation && opts[:'type'] && !allowable_values.include?(opts[:'type'])
        fail ArgumentError, "invalid value for \"type\", must be one of #{allowable_values}"
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 100
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling HotelsApi.list_unit_blocks, must be smaller than or equal to 100.'
      end

      # resource path
      local_var_path = '/v1/unit-blocks'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'listingId'] = opts[:'listing_id'] if !opts[:'listing_id'].nil?
      query_params[:'hotelId'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?
      query_params[:'startDate'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'endDate'] = opts[:'end_date'] if !opts[:'end_date'].nil?
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?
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
      return_type = opts[:debug_return_type] || 'ListUnitBlocks200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"HotelsApi.list_unit_blocks",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: HotelsApi#list_unit_blocks\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
