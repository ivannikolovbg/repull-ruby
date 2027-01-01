=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class ListingsApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Create a Repull listing
    # Create a new vacation-rental listing under the authenticated workspace. The listing is stored as a canonical Repull listing and can be published to multiple channels (Airbnb, Booking.com) via the publish endpoints.
    # @param listing_create_request [ListingCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ListingCreateResponse]
    def create_listing(listing_create_request, opts = {})
      data, _status_code, _headers = create_listing_with_http_info(listing_create_request, opts)
      data
    end

    # Create a Repull listing
    # Create a new vacation-rental listing under the authenticated workspace. The listing is stored as a canonical Repull listing and can be published to multiple channels (Airbnb, Booking.com) via the publish endpoints.
    # @param listing_create_request [ListingCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingCreateResponse, Integer, Hash)>] ListingCreateResponse data, response status code and response headers
    def create_listing_with_http_info(listing_create_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.create_listing ...'
      end
      # verify the required parameter 'listing_create_request' is set
      if @api_client.config.client_side_validation && listing_create_request.nil?
        fail ArgumentError, "Missing the required parameter 'listing_create_request' when calling ListingsApi.create_listing"
      end
      # resource path
      local_var_path = '/v1/listings'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(listing_create_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ListingCreateResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.create_listing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#create_listing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Mint a direct-to-storage photo upload URL
    # Mints a short-lived signed upload URL + token for a listing photo. **The client PUTs the raw file bytes directly to the returned `uploadUrl` — the file bytes never pass through the Repull API.** This endpoint only mints the URL; do not POST the file itself here, it will not be accepted.  Flow: (1) POST here with `fileName`, `fileType` and `fileSize` (bytes) to get `{ uploadUrl, token, path, publicUrl, expiresIn }`; (2) PUT the raw file bytes to `uploadUrl` from the client; (3) **attach it** — uploading does not put the photo on the listing: send `publicUrl` in `photos` on `PUT /v1/listings/{id}/content` (with `photosMode: \"append\"` to keep existing photos). The response's `nextStep` says the same.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id
    # @param listing_photo_upload_url_request [ListingPhotoUploadUrlRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ListingPhotoUploadUrlResponse]
    def create_listing_photo_upload_url(id, listing_photo_upload_url_request, opts = {})
      data, _status_code, _headers = create_listing_photo_upload_url_with_http_info(id, listing_photo_upload_url_request, opts)
      data
    end

    # Mint a direct-to-storage photo upload URL
    # Mints a short-lived signed upload URL + token for a listing photo. **The client PUTs the raw file bytes directly to the returned &#x60;uploadUrl&#x60; — the file bytes never pass through the Repull API.** This endpoint only mints the URL; do not POST the file itself here, it will not be accepted.  Flow: (1) POST here with &#x60;fileName&#x60;, &#x60;fileType&#x60; and &#x60;fileSize&#x60; (bytes) to get &#x60;{ uploadUrl, token, path, publicUrl, expiresIn }&#x60;; (2) PUT the raw file bytes to &#x60;uploadUrl&#x60; from the client; (3) **attach it** — uploading does not put the photo on the listing: send &#x60;publicUrl&#x60; in &#x60;photos&#x60; on &#x60;PUT /v1/listings/{id}/content&#x60; (with &#x60;photosMode: \&quot;append\&quot;&#x60; to keep existing photos). The response&#39;s &#x60;nextStep&#x60; says the same.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id
    # @param listing_photo_upload_url_request [ListingPhotoUploadUrlRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingPhotoUploadUrlResponse, Integer, Hash)>] ListingPhotoUploadUrlResponse data, response status code and response headers
    def create_listing_photo_upload_url_with_http_info(id, listing_photo_upload_url_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.create_listing_photo_upload_url ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.create_listing_photo_upload_url"
      end
      # verify the required parameter 'listing_photo_upload_url_request' is set
      if @api_client.config.client_side_validation && listing_photo_upload_url_request.nil?
        fail ArgumentError, "Missing the required parameter 'listing_photo_upload_url_request' when calling ListingsApi.create_listing_photo_upload_url"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/photos/upload-url'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(listing_photo_upload_url_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ListingPhotoUploadUrlResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.create_listing_photo_upload_url",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#create_listing_photo_upload_url\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Deactivate (exclude) a listing
    # Deactivate a listing — sets it inactive and excludes it from Repull. This is a **soft** operation: the listing row is KEPT (never hard-deleted) and the upstream channel (Airbnb / Hospitable / Booking.com) is NEVER touched. Repull only mutates its own copy.  Equivalent to `PATCH /v1/listings/{id}` with `{ \"active\": false }`. It is the self-serve way to choose which listings count toward your plan. To bring a listing back, use `PATCH` with `{ \"active\": true }`.  Idempotent: deactivating an already-inactive listing returns 200.  To deactivate many listings at once, use `POST /v1/listings/status` with `{ \"active\": false }`.
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @return [ListingActiveResponse]
    def deactivate_listing(id, opts = {})
      data, _status_code, _headers = deactivate_listing_with_http_info(id, opts)
      data
    end

    # Deactivate (exclude) a listing
    # Deactivate a listing — sets it inactive and excludes it from Repull. This is a **soft** operation: the listing row is KEPT (never hard-deleted) and the upstream channel (Airbnb / Hospitable / Booking.com) is NEVER touched. Repull only mutates its own copy.  Equivalent to &#x60;PATCH /v1/listings/{id}&#x60; with &#x60;{ \&quot;active\&quot;: false }&#x60;. It is the self-serve way to choose which listings count toward your plan. To bring a listing back, use &#x60;PATCH&#x60; with &#x60;{ \&quot;active\&quot;: true }&#x60;.  Idempotent: deactivating an already-inactive listing returns 200.  To deactivate many listings at once, use &#x60;POST /v1/listings/status&#x60; with &#x60;{ \&quot;active\&quot;: false }&#x60;.
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingActiveResponse, Integer, Hash)>] ListingActiveResponse data, response status code and response headers
    def deactivate_listing_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.deactivate_listing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.deactivate_listing"
      end
      # resource path
      local_var_path = '/v1/listings/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'ListingActiveResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.deactivate_listing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#deactivate_listing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Delete a stored listing photo
    # Deletes a single stored photo by its storage `path` (as returned by `GET /v1/listings/{id}/photos` or `POST /v1/listings/{id}/photos/upload-url`).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id
    # @param listing_photo_delete_request [ListingPhotoDeleteRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ListingPhotoDeleteResponse]
    def delete_listing_photo(id, listing_photo_delete_request, opts = {})
      data, _status_code, _headers = delete_listing_photo_with_http_info(id, listing_photo_delete_request, opts)
      data
    end

    # Delete a stored listing photo
    # Deletes a single stored photo by its storage &#x60;path&#x60; (as returned by &#x60;GET /v1/listings/{id}/photos&#x60; or &#x60;POST /v1/listings/{id}/photos/upload-url&#x60;).  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id
    # @param listing_photo_delete_request [ListingPhotoDeleteRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingPhotoDeleteResponse, Integer, Hash)>] ListingPhotoDeleteResponse data, response status code and response headers
    def delete_listing_photo_with_http_info(id, listing_photo_delete_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.delete_listing_photo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.delete_listing_photo"
      end
      # verify the required parameter 'listing_photo_delete_request' is set
      if @api_client.config.client_side_validation && listing_photo_delete_request.nil?
        fail ArgumentError, "Missing the required parameter 'listing_photo_delete_request' when calling ListingsApi.delete_listing_photo"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(listing_photo_delete_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ListingPhotoDeleteResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.delete_listing_photo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:DELETE, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#delete_listing_photo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # AI-generate listing content
    # Generate guest-facing copy (title, summary, description, amenities, etc.) for a listing using Repull AI. When `photos` are provided the vision model is used for photo-grounded copy. Persists into the listing by default.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [ListingGenerateContentRequest] :listing_generate_content_request 
    # @return [ListingGenerateContentResponse]
    def generate_listing_content(id, opts = {})
      data, _status_code, _headers = generate_listing_content_with_http_info(id, opts)
      data
    end

    # AI-generate listing content
    # Generate guest-facing copy (title, summary, description, amenities, etc.) for a listing using Repull AI. When &#x60;photos&#x60; are provided the vision model is used for photo-grounded copy. Persists into the listing by default.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [ListingGenerateContentRequest] :listing_generate_content_request 
    # @return [Array<(ListingGenerateContentResponse, Integer, Hash)>] ListingGenerateContentResponse data, response status code and response headers
    def generate_listing_content_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.generate_listing_content ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.generate_listing_content"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/generate-content'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'listing_generate_content_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ListingGenerateContentResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.generate_listing_content",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#generate_listing_content\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a listing
    # Fetch a single listing by id. Returns the same shape as one element of the `GET /v1/listings` response, so you can bind the result to the same model. Cross-tenant access (a listing that belongs to a different workspace) returns 404 — never 403, never reveals the listing's existence.  **Optional expansions:** Pass `?include=amenities` to enrich the response with the listing's amenity rows (`[]` when the listing has none). Pass `?include=content` for the rich content slab (summary, description, space, house rules, etc. — sourced from `listings_descriptions` for the `en` locale; `null` when no row is stored). Pass `?include=details` for the structural slab (bedrooms, bathrooms, person capacity, check-in window, wifi, house manual, etc.; `null` when no row is stored). Pass `?include=rooms` for rooms and beds, `policies` for cancellation, house rules, check-in/out and guest rules, `rules` for stay rules (min/max nights, booking window, notice, preparation time), `pricing` for standing prices and discounts, `fees` and `taxes` for every fee and tax in one shape whatever channel or PMS the listing comes from, and `photos`. Combine comma-separated, e.g. `?include=content,details,rooms,policies,pricing,fees,taxes`. The default response stays lean; consumers must opt in.  **Airbnb listings:** a section the listing has no copy of its own for (an imported listing that was never pulled) is filled from its Airbnb copy — the same values `GET /v1/channels/airbnb/listings/{id}/details`, `/descriptions`, `/rooms`, `/photos`, `/booking-settings` and `/pricing` return — in the same shape as any other listing. `POST /v1/listings/{id}/pull/airbnb` makes it the listing's own copy. Airbnb listings also carry `airbnbStanding` (Guest Favorite, quality score, Superhost) and `airbnbAccess.accounts[].isSuperhost`.  **Channel listing ids:** `{id}` is the Repull listing id. A channel's own listing id (e.g. an Airbnb listing number) returns `422 invalid_params`; when it is one of this workspace's listings, `message` names its Repull id and `did_you_mean` is the same path with that id.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :include Comma-separated optional expansions. Currently supported: &#x60;amenities&#x60;, &#x60;content&#x60;, &#x60;details&#x60;, &#x60;rooms&#x60;, &#x60;policies&#x60;, &#x60;rules&#x60;, &#x60;pricing&#x60;, &#x60;fees&#x60;, &#x60;taxes&#x60;, &#x60;photos&#x60;. Unknown values return 422 with a &#x60;valid_values&#x60; envelope.
    # @return [GetListing200Response]
    def get_listing(id, opts = {})
      data, _status_code, _headers = get_listing_with_http_info(id, opts)
      data
    end

    # Get a listing
    # Fetch a single listing by id. Returns the same shape as one element of the &#x60;GET /v1/listings&#x60; response, so you can bind the result to the same model. Cross-tenant access (a listing that belongs to a different workspace) returns 404 — never 403, never reveals the listing&#39;s existence.  **Optional expansions:** Pass &#x60;?include&#x3D;amenities&#x60; to enrich the response with the listing&#39;s amenity rows (&#x60;[]&#x60; when the listing has none). Pass &#x60;?include&#x3D;content&#x60; for the rich content slab (summary, description, space, house rules, etc. — sourced from &#x60;listings_descriptions&#x60; for the &#x60;en&#x60; locale; &#x60;null&#x60; when no row is stored). Pass &#x60;?include&#x3D;details&#x60; for the structural slab (bedrooms, bathrooms, person capacity, check-in window, wifi, house manual, etc.; &#x60;null&#x60; when no row is stored). Pass &#x60;?include&#x3D;rooms&#x60; for rooms and beds, &#x60;policies&#x60; for cancellation, house rules, check-in/out and guest rules, &#x60;rules&#x60; for stay rules (min/max nights, booking window, notice, preparation time), &#x60;pricing&#x60; for standing prices and discounts, &#x60;fees&#x60; and &#x60;taxes&#x60; for every fee and tax in one shape whatever channel or PMS the listing comes from, and &#x60;photos&#x60;. Combine comma-separated, e.g. &#x60;?include&#x3D;content,details,rooms,policies,pricing,fees,taxes&#x60;. The default response stays lean; consumers must opt in.  **Airbnb listings:** a section the listing has no copy of its own for (an imported listing that was never pulled) is filled from its Airbnb copy — the same values &#x60;GET /v1/channels/airbnb/listings/{id}/details&#x60;, &#x60;/descriptions&#x60;, &#x60;/rooms&#x60;, &#x60;/photos&#x60;, &#x60;/booking-settings&#x60; and &#x60;/pricing&#x60; return — in the same shape as any other listing. &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; makes it the listing&#39;s own copy. Airbnb listings also carry &#x60;airbnbStanding&#x60; (Guest Favorite, quality score, Superhost) and &#x60;airbnbAccess.accounts[].isSuperhost&#x60;.  **Channel listing ids:** &#x60;{id}&#x60; is the Repull listing id. A channel&#39;s own listing id (e.g. an Airbnb listing number) returns &#x60;422 invalid_params&#x60;; when it is one of this workspace&#39;s listings, &#x60;message&#x60; names its Repull id and &#x60;did_you_mean&#x60; is the same path with that id.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :include Comma-separated optional expansions. Currently supported: &#x60;amenities&#x60;, &#x60;content&#x60;, &#x60;details&#x60;, &#x60;rooms&#x60;, &#x60;policies&#x60;, &#x60;rules&#x60;, &#x60;pricing&#x60;, &#x60;fees&#x60;, &#x60;taxes&#x60;, &#x60;photos&#x60;. Unknown values return 422 with a &#x60;valid_values&#x60; envelope.
    # @return [Array<(GetListing200Response, Integer, Hash)>] GetListing200Response data, response status code and response headers
    def get_listing_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_listing ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_listing"
      end
      # resource path
      local_var_path = '/v1/listings/{id}'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'include'] = opts[:'include'] if !opts[:'include'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      header_params[:'X-Schema'] = opts[:'x_schema'] if !opts[:'x_schema'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetListing200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_listing",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_listing\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a listing's calendar settings
    # The rules every date of the listing follows unless the date sets its own: default minimum and maximum stay, advance notice, booking window, preparation time, the weekdays a stay may start or end on, and minimum stay by weekday. These are Airbnb's per-listing rules, read from Repull's stored copy (refreshed by the Airbnb sync and by every `PATCH`). Replaces `GET /v1/channels/airbnb/listings/{id}/availability` without dates (`rules`).  A listing that is not on Airbnb returns `422 channel_not_supported`. Returns `403 listing_inactive` when the listing is inactive.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetListingCalendarSettings200Response]
    def get_listing_calendar_settings(id, opts = {})
      data, _status_code, _headers = get_listing_calendar_settings_with_http_info(id, opts)
      data
    end

    # Get a listing&#39;s calendar settings
    # The rules every date of the listing follows unless the date sets its own: default minimum and maximum stay, advance notice, booking window, preparation time, the weekdays a stay may start or end on, and minimum stay by weekday. These are Airbnb&#39;s per-listing rules, read from Repull&#39;s stored copy (refreshed by the Airbnb sync and by every &#x60;PATCH&#x60;). Replaces &#x60;GET /v1/channels/airbnb/listings/{id}/availability&#x60; without dates (&#x60;rules&#x60;).  A listing that is not on Airbnb returns &#x60;422 channel_not_supported&#x60;. Returns &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetListingCalendarSettings200Response, Integer, Hash)>] GetListingCalendarSettings200Response data, response status code and response headers
    def get_listing_calendar_settings_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_listing_calendar_settings ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_listing_calendar_settings"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/calendar-settings'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetListingCalendarSettings200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_listing_calendar_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_listing_calendar_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Calendar sync status per channel
    # Is this listing's calendar — prices, minimum stays, availability — actually on every channel it is connected to, and if not, which nights and why. One shape for every channel.  Every push records each night's outcome per channel; a night the channel does not show as sent is listed in `problems` with the channel's own reason (a price the channel still shows differently, a block it refused, a unit that is not live, a night held by a booking or an imported calendar). A later successful push clears it.  **VRBO** pushes run through a paced queue — VRBO accepts about 90 calendar writes a minute per account, and only what differs on VRBO is sent — so the `vrbo` entry adds `queue`: whether a push is waiting or running now, and what the last one did (prices and minimum stays changed, blocks, calls, nights still differing).  Future nights only. `problems` lists up to 100 nights per channel; `nightsWithProblems` is always the full count.  An Airbnb listing whose calendar was never imported from Airbnb (for example, it was connected while unlisted on Airbnb) reads `never_synced` with `lastSyncAt: null` — never `in_sync`, because nights Repull does not hold cannot be in sync. Activating the listing imports its calendar; so does `POST /v1/connections/{id}/imports` with `scope: \"listings\"`.  Returns `403 listing_inactive` for an inactive listing.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetListingCalendarSync200Response]
    def get_listing_calendar_sync(id, opts = {})
      data, _status_code, _headers = get_listing_calendar_sync_with_http_info(id, opts)
      data
    end

    # Calendar sync status per channel
    # Is this listing&#39;s calendar — prices, minimum stays, availability — actually on every channel it is connected to, and if not, which nights and why. One shape for every channel.  Every push records each night&#39;s outcome per channel; a night the channel does not show as sent is listed in &#x60;problems&#x60; with the channel&#39;s own reason (a price the channel still shows differently, a block it refused, a unit that is not live, a night held by a booking or an imported calendar). A later successful push clears it.  **VRBO** pushes run through a paced queue — VRBO accepts about 90 calendar writes a minute per account, and only what differs on VRBO is sent — so the &#x60;vrbo&#x60; entry adds &#x60;queue&#x60;: whether a push is waiting or running now, and what the last one did (prices and minimum stays changed, blocks, calls, nights still differing).  Future nights only. &#x60;problems&#x60; lists up to 100 nights per channel; &#x60;nightsWithProblems&#x60; is always the full count.  An Airbnb listing whose calendar was never imported from Airbnb (for example, it was connected while unlisted on Airbnb) reads &#x60;never_synced&#x60; with &#x60;lastSyncAt: null&#x60; — never &#x60;in_sync&#x60;, because nights Repull does not hold cannot be in sync. Activating the listing imports its calendar; so does &#x60;POST /v1/connections/{id}/imports&#x60; with &#x60;scope: \&quot;listings\&quot;&#x60;.  Returns &#x60;403 listing_inactive&#x60; for an inactive listing.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetListingCalendarSync200Response, Integer, Hash)>] GetListingCalendarSync200Response data, response status code and response headers
    def get_listing_calendar_sync_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_listing_calendar_sync ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_listing_calendar_sync"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/calendar-sync'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetListingCalendarSync200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_listing_calendar_sync",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_listing_calendar_sync\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Repull iCal backup feed
    # The listing's Repull iCal backup feed: an iCal calendar named \"Repull\" with the listing's bookings and blocks as all-day events, at an unguessable address on `api.repull.dev` (created on first request, one per listing). Channels that import iCal close those nights from it on their own schedule — availability only, never prices.  **Vrbo:** Repull imports this feed into every calendar-synced Vrbo unit by itself, as a backup for the direct calendar push, and removes other tools' imported feeds while Repull is the unit's master calendar. `vrbo` says, per unit, whether Vrbo imports it (as last checked, once a day). When `status` is `failed`, ask the host to add `url` in Vrbo → Calendar → Import calendar, named \"Repull\". Changes arrive as `listing.ical_feed_changed`.  The address is a credential: anyone with it can read the listing's booked dates (no guest details). Returns `403 listing_inactive` for an inactive listing.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetListingIcal200Response]
    def get_listing_ical(id, opts = {})
      data, _status_code, _headers = get_listing_ical_with_http_info(id, opts)
      data
    end

    # Repull iCal backup feed
    # The listing&#39;s Repull iCal backup feed: an iCal calendar named \&quot;Repull\&quot; with the listing&#39;s bookings and blocks as all-day events, at an unguessable address on &#x60;api.repull.dev&#x60; (created on first request, one per listing). Channels that import iCal close those nights from it on their own schedule — availability only, never prices.  **Vrbo:** Repull imports this feed into every calendar-synced Vrbo unit by itself, as a backup for the direct calendar push, and removes other tools&#39; imported feeds while Repull is the unit&#39;s master calendar. &#x60;vrbo&#x60; says, per unit, whether Vrbo imports it (as last checked, once a day). When &#x60;status&#x60; is &#x60;failed&#x60;, ask the host to add &#x60;url&#x60; in Vrbo → Calendar → Import calendar, named \&quot;Repull\&quot;. Changes arrive as &#x60;listing.ical_feed_changed&#x60;.  The address is a credential: anyone with it can read the listing&#39;s booked dates (no guest details). Returns &#x60;403 listing_inactive&#x60; for an inactive listing.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetListingIcal200Response, Integer, Hash)>] GetListingIcal200Response data, response status code and response headers
    def get_listing_ical_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_listing_ical ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_listing_ical"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/ical'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetListingIcal200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_listing_ical",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_listing_ical\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a listing's channel markups
    # The markup each channel adds to this listing's price, with the listing's `currency`, each channel's `channelCurrency` and its `fx` setting.  A listing's price on a channel is its own nightly price plus the channel's markup: a $200 night with a 35% Airbnb markup is sent to Airbnb as $270. The calendar keeps the listing's own price (`GET /v1/availability/{propertyId}` returns it); the markup is added only when a price is sent to the channel.  - **Airbnb** — one markup per listing. - **Vrbo** — one markup per listing, like Airbnb. Listings on the same Vrbo account each keep their own (one can be -2% and another +5%). Prices reach Vrbo through its calendar queue. - **Booking.com** — one markup per **property**, shared by every listing priced through it (`listingIds` names them).  Returns `404 not_found` for a listing that does not exist or is not in this workspace, and `403 listing_inactive` for an inactive one.  ## Currencies (FX conversion)  A channel reads every price in **its own currency** — Booking.com ignores any currency sent with a price. When the listing's `currency` and a channel's `channelCurrency` differ, no price is sent to that channel unless FX conversion is on for this listing and channel: a price write answers `422 currency_mismatch` for those dates, and availability and restrictions are still sent. Nothing is converted automatically.  Turn it on with `fx`: `{ \"channel\": \"booking\", \"fx\": { \"enabled\": true, \"markupPct\": 2 } }`. Prices are then converted when they are sent, with the day's ECB euro reference rate (cached daily), plus `markupPct` (0-20, default 0) on top; each push reports `currency`, `sourceCurrency`, `fxRate`, `fxRateDate` and `fxMarkupPct`. With no rate for the pair (the ECB publishes about 30 currencies — not, e.g., TND, MAD or UAH), prices are refused with `422 currency_conversion_unavailable`, never sent wrong. `fx` belongs to the listing + channel (on Booking.com too, unlike the markup). Saving it re-sends nothing: send the prices again. `channelCurrency` is `null` where the channel's currency is not known (e.g. Vrbo); those channels are not guarded. See https://repull.dev/docs/currencies.
    # @param id [String] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @return [GetListingMarkups200Response]
    def get_listing_markups(id, opts = {})
      data, _status_code, _headers = get_listing_markups_with_http_info(id, opts)
      data
    end

    # Get a listing&#39;s channel markups
    # The markup each channel adds to this listing&#39;s price, with the listing&#39;s &#x60;currency&#x60;, each channel&#39;s &#x60;channelCurrency&#x60; and its &#x60;fx&#x60; setting.  A listing&#39;s price on a channel is its own nightly price plus the channel&#39;s markup: a $200 night with a 35% Airbnb markup is sent to Airbnb as $270. The calendar keeps the listing&#39;s own price (&#x60;GET /v1/availability/{propertyId}&#x60; returns it); the markup is added only when a price is sent to the channel.  - **Airbnb** — one markup per listing. - **Vrbo** — one markup per listing, like Airbnb. Listings on the same Vrbo account each keep their own (one can be -2% and another +5%). Prices reach Vrbo through its calendar queue. - **Booking.com** — one markup per **property**, shared by every listing priced through it (&#x60;listingIds&#x60; names them).  Returns &#x60;404 not_found&#x60; for a listing that does not exist or is not in this workspace, and &#x60;403 listing_inactive&#x60; for an inactive one.  ## Currencies (FX conversion)  A channel reads every price in **its own currency** — Booking.com ignores any currency sent with a price. When the listing&#39;s &#x60;currency&#x60; and a channel&#39;s &#x60;channelCurrency&#x60; differ, no price is sent to that channel unless FX conversion is on for this listing and channel: a price write answers &#x60;422 currency_mismatch&#x60; for those dates, and availability and restrictions are still sent. Nothing is converted automatically.  Turn it on with &#x60;fx&#x60;: &#x60;{ \&quot;channel\&quot;: \&quot;booking\&quot;, \&quot;fx\&quot;: { \&quot;enabled\&quot;: true, \&quot;markupPct\&quot;: 2 } }&#x60;. Prices are then converted when they are sent, with the day&#39;s ECB euro reference rate (cached daily), plus &#x60;markupPct&#x60; (0-20, default 0) on top; each push reports &#x60;currency&#x60;, &#x60;sourceCurrency&#x60;, &#x60;fxRate&#x60;, &#x60;fxRateDate&#x60; and &#x60;fxMarkupPct&#x60;. With no rate for the pair (the ECB publishes about 30 currencies — not, e.g., TND, MAD or UAH), prices are refused with &#x60;422 currency_conversion_unavailable&#x60;, never sent wrong. &#x60;fx&#x60; belongs to the listing + channel (on Booking.com too, unlike the markup). Saving it re-sends nothing: send the prices again. &#x60;channelCurrency&#x60; is &#x60;null&#x60; where the channel&#39;s currency is not known (e.g. Vrbo); those channels are not guarded. See https://repull.dev/docs/currencies.
    # @param id [String] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetListingMarkups200Response, Integer, Hash)>] GetListingMarkups200Response data, response status code and response headers
    def get_listing_markups_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_listing_markups ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_listing_markups"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/markups'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetListingMarkups200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_listing_markups",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_listing_markups\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Follow an Expedia publish
    # Each job of a publish (`steps`) and, with `refreshJobId` (a finished `POST /v1/channels/expedia/properties/{propertyId}/refresh`), the field-by-field read-back of what Partner Central holds against what was sent.
    # @param id [Integer] Repull listing id.
    # @param publish_id [String] &#x60;result.publishId&#x60; from the POST.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :refresh_job_id A finished property refresh job, for the read-back.
    # @return [Hash<String, Object>]
    def get_listing_publish_expedia(id, publish_id, opts = {})
      data, _status_code, _headers = get_listing_publish_expedia_with_http_info(id, publish_id, opts)
      data
    end

    # Follow an Expedia publish
    # Each job of a publish (&#x60;steps&#x60;) and, with &#x60;refreshJobId&#x60; (a finished &#x60;POST /v1/channels/expedia/properties/{propertyId}/refresh&#x60;), the field-by-field read-back of what Partner Central holds against what was sent.
    # @param id [Integer] Repull listing id.
    # @param publish_id [String] &#x60;result.publishId&#x60; from the POST.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :refresh_job_id A finished property refresh job, for the read-back.
    # @return [Array<(Hash<String, Object>, Integer, Hash)>] Hash<String, Object> data, response status code and response headers
    def get_listing_publish_expedia_with_http_info(id, publish_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_listing_publish_expedia ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_listing_publish_expedia"
      end
      # verify the required parameter 'publish_id' is set
      if @api_client.config.client_side_validation && publish_id.nil?
        fail ArgumentError, "Missing the required parameter 'publish_id' when calling ListingsApi.get_listing_publish_expedia"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/publish/expedia'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'publishId'] = publish_id
      query_params[:'refreshJobId'] = opts[:'refresh_job_id'] if !opts[:'refresh_job_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'Hash<String, Object>'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_listing_publish_expedia",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_listing_publish_expedia\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Per-channel publish status
    # Returns connection state and sync activity per channel. `channels` is sync activity (empty until first push). `connections` is connection state (populated as soon as a channel is linked). Recommended polling cadence: at most once per 30s per listing — for bulk views, prefer `GET /v1/listings` and filter client-side.  **When a push fails, this endpoint says why.** `channels[].pushError` carries the channel's own reason for the last failed push, verbatim — `\"Links and contact info can't be shared\"`, `\"Check-in start time must be before end time\"`, `\"property_type_group must be one of […]\"`. It is free text written by the channel, so render it next to the retry button rather than parsing it. `null` when the last push succeeded or none has run; pair it with `pushStatus` to tell those two apart.  **It also says what you will not be allowed to change.** The `airbnb` entry in `connections` carries `lockedFields` — attributes Airbnb has locked on this listing. Airbnb does not refuse a write to one: it answers 200, reports the field as locked, and applies nothing, so a locked write is indistinguishable from a successful one unless you looked first. Read it before you let someone edit. Airbnb-only; no other channel has the concept, and no other entry carries the field.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @return [ListingPublishStatusResponse]
    def get_listing_publish_status(id, opts = {})
      data, _status_code, _headers = get_listing_publish_status_with_http_info(id, opts)
      data
    end

    # Per-channel publish status
    # Returns connection state and sync activity per channel. &#x60;channels&#x60; is sync activity (empty until first push). &#x60;connections&#x60; is connection state (populated as soon as a channel is linked). Recommended polling cadence: at most once per 30s per listing — for bulk views, prefer &#x60;GET /v1/listings&#x60; and filter client-side.  **When a push fails, this endpoint says why.** &#x60;channels[].pushError&#x60; carries the channel&#39;s own reason for the last failed push, verbatim — &#x60;\&quot;Links and contact info can&#39;t be shared\&quot;&#x60;, &#x60;\&quot;Check-in start time must be before end time\&quot;&#x60;, &#x60;\&quot;property_type_group must be one of […]\&quot;&#x60;. It is free text written by the channel, so render it next to the retry button rather than parsing it. &#x60;null&#x60; when the last push succeeded or none has run; pair it with &#x60;pushStatus&#x60; to tell those two apart.  **It also says what you will not be allowed to change.** The &#x60;airbnb&#x60; entry in &#x60;connections&#x60; carries &#x60;lockedFields&#x60; — attributes Airbnb has locked on this listing. Airbnb does not refuse a write to one: it answers 200, reports the field as locked, and applies nothing, so a locked write is indistinguishable from a successful one unless you looked first. Read it before you let someone edit. Airbnb-only; no other channel has the concept, and no other entry carries the field.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingPublishStatusResponse, Integer, Hash)>] ListingPublishStatusResponse data, response status code and response headers
    def get_listing_publish_status_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_listing_publish_status ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_listing_publish_status"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/publish-status'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'ListingPublishStatusResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_listing_publish_status",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_listing_publish_status\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a listing's quality on every channel
    # The listing's quality on each channel it is connected to — Airbnb, Booking.com and Expedia — in one call. Each channel's entry is exactly what that channel's own quality route answers (`GET /v1/channels/airbnb/listings/{id}/quality`, `GET /v1/channels/booking/listings/{id}/quality`, `GET /v1/channels/expedia/listings/{id}/quality`), with a `status`.  A channel the listing is connected to is never left out: when it cannot be read its entry is `status: \"unavailable\"` with the channel's error (code, message, fix) and the HTTP status it answered with. Expedia's read is a Partner Central job: when it is still running its entry is `status: \"pending\"` with `jobId` and `poll` (`?wait=false` queues it and answers at once). Channels the listing is not on are listed in `notConnected`. Vrbo has no quality read.  Returns `403 listing_inactive` when the listing is inactive.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one Booking.com property.
    # @option opts [String] :type Airbnb&#39;s slice, as on &#x60;GET /v1/channels/airbnb/listings/{id}/quality&#x60;. &#x60;stats&#x60; and &#x60;all&#x60; add the Airbnb entry&#39;s &#x60;host&#x60; (host-account monthly quality stats). (default to 'all')
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue Expedia&#39;s Partner Central read and answer at once (its entry is then &#x60;pending&#x60;).
    # @return [GetListingQuality200Response]
    def get_listing_quality(id, opts = {})
      data, _status_code, _headers = get_listing_quality_with_http_info(id, opts)
      data
    end

    # Get a listing&#39;s quality on every channel
    # The listing&#39;s quality on each channel it is connected to — Airbnb, Booking.com and Expedia — in one call. Each channel&#39;s entry is exactly what that channel&#39;s own quality route answers (&#x60;GET /v1/channels/airbnb/listings/{id}/quality&#x60;, &#x60;GET /v1/channels/booking/listings/{id}/quality&#x60;, &#x60;GET /v1/channels/expedia/listings/{id}/quality&#x60;), with a &#x60;status&#x60;.  A channel the listing is connected to is never left out: when it cannot be read its entry is &#x60;status: \&quot;unavailable\&quot;&#x60; with the channel&#39;s error (code, message, fix) and the HTTP status it answered with. Expedia&#39;s read is a Partner Central job: when it is still running its entry is &#x60;status: \&quot;pending\&quot;&#x60; with &#x60;jobId&#x60; and &#x60;poll&#x60; (&#x60;?wait&#x3D;false&#x60; queues it and answers at once). Channels the listing is not on are listed in &#x60;notConnected&#x60;. Vrbo has no quality read.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com hotel id, when the listing is published under more than one Booking.com property.
    # @option opts [String] :type Airbnb&#39;s slice, as on &#x60;GET /v1/channels/airbnb/listings/{id}/quality&#x60;. &#x60;stats&#x60; and &#x60;all&#x60; add the Airbnb entry&#39;s &#x60;host&#x60; (host-account monthly quality stats). (default to 'all')
    # @option opts [Boolean] :wait &#x60;false&#x60;: queue Expedia&#39;s Partner Central read and answer at once (its entry is then &#x60;pending&#x60;).
    # @return [Array<(GetListingQuality200Response, Integer, Hash)>] GetListingQuality200Response data, response status code and response headers
    def get_listing_quality_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_listing_quality ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_listing_quality"
      end
      allowable_values = ["all", "standards", "issues", "stats"]
      if @api_client.config.client_side_validation && opts[:'type'] && !allowable_values.include?(opts[:'type'])
        fail ArgumentError, "invalid value for \"type\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/quality'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?
      query_params[:'type'] = opts[:'type'] if !opts[:'type'].nil?
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetListingQuality200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_listing_quality",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_listing_quality\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a listing's booking settings
    # A listing's booking settings on every channel it is connected to: advance notice, booking window, Instant Book, preparation time, check-in, check-out and the same-day booking cut-off (`sameDayCutoff`).  `settings` holds the listing's own values. `channels.<channel>` gives, per setting, the value the channel has (`value`), whether this endpoint can change it there (`supported`), and where it comes from (`source`): `listing` (the listing's own value), `channel` (a value set for that channel only) or `channel_default` (nothing set — the channel keeps its own, for example what was set in the Booking.com Extranet).  Values are Repull's stored copies — Airbnb's synced settings, and the Booking.com advance booking window Repull sends — so the call is fast. Expedia's check-in, check-out and same-day booking cut-off are read from Partner Central (the property's) and kept for 10 minutes, so the first read of a property can take up to about 25 seconds; when Partner Central does not answer in time they read `null`. For Booking.com, `lastPushedAt` and `lastPushError` say whether the window reached every Booking.com room.  Returns `403 listing_inactive` when the listing is inactive, `404` when it is not in this workspace.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [GetListingSettings200Response]
    def get_listing_settings(id, opts = {})
      data, _status_code, _headers = get_listing_settings_with_http_info(id, opts)
      data
    end

    # Get a listing&#39;s booking settings
    # A listing&#39;s booking settings on every channel it is connected to: advance notice, booking window, Instant Book, preparation time, check-in, check-out and the same-day booking cut-off (&#x60;sameDayCutoff&#x60;).  &#x60;settings&#x60; holds the listing&#39;s own values. &#x60;channels.&lt;channel&gt;&#x60; gives, per setting, the value the channel has (&#x60;value&#x60;), whether this endpoint can change it there (&#x60;supported&#x60;), and where it comes from (&#x60;source&#x60;): &#x60;listing&#x60; (the listing&#39;s own value), &#x60;channel&#x60; (a value set for that channel only) or &#x60;channel_default&#x60; (nothing set — the channel keeps its own, for example what was set in the Booking.com Extranet).  Values are Repull&#39;s stored copies — Airbnb&#39;s synced settings, and the Booking.com advance booking window Repull sends — so the call is fast. Expedia&#39;s check-in, check-out and same-day booking cut-off are read from Partner Central (the property&#39;s) and kept for 10 minutes, so the first read of a property can take up to about 25 seconds; when Partner Central does not answer in time they read &#x60;null&#x60;. For Booking.com, &#x60;lastPushedAt&#x60; and &#x60;lastPushError&#x60; say whether the window reached every Booking.com room.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive, &#x60;404&#x60; when it is not in this workspace.
    # @param id [String] Repull listing id (numeric string).
    # @param [Hash] opts the optional parameters
    # @return [Array<(GetListingSettings200Response, Integer, Hash)>] GetListingSettings200Response data, response status code and response headers
    def get_listing_settings_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_listing_settings ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_listing_settings"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/settings'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetListingSettings200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_listing_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_listing_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Progress of a Vrbo listing creation or update
    # For a push onto an existing Vrbo listing (`vrbo_push_…` job): each section with its status, Vrbo's refusals and what Vrbo stored; pushes are kept for a day. For a creation: each step Vrbo has finished, Vrbo's reason when it failed, the new Vrbo listing number once published, and photos Vrbo's review refused. When Vrbo has published the listing, this read links the new unit to the listing with calendar sync on and queues the whole calendar — poll until `linked` is true. A job is remembered while it runs and for a while after; an unknown job is `404` (publish again to resume).
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @option opts [String] :job_id &#x60;job.jobId&#x60; from the POST. Leave it out to get the listing&#39;s latest creation, including one re-run after a failure, whose job id differs from the one you started (&#x60;404&#x60; when the listing was never sent to Vrbo). A push (&#x60;vrbo_push_…&#x60;) always needs its &#x60;jobId&#x60;.
    # @return [GetVrboPublishJob200Response]
    def get_vrbo_publish_job(id, opts = {})
      data, _status_code, _headers = get_vrbo_publish_job_with_http_info(id, opts)
      data
    end

    # Progress of a Vrbo listing creation or update
    # For a push onto an existing Vrbo listing (&#x60;vrbo_push_…&#x60; job): each section with its status, Vrbo&#39;s refusals and what Vrbo stored; pushes are kept for a day. For a creation: each step Vrbo has finished, Vrbo&#39;s reason when it failed, the new Vrbo listing number once published, and photos Vrbo&#39;s review refused. When Vrbo has published the listing, this read links the new unit to the listing with calendar sync on and queues the whole calendar — poll until &#x60;linked&#x60; is true. A job is remembered while it runs and for a while after; an unknown job is &#x60;404&#x60; (publish again to resume).
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @option opts [String] :job_id &#x60;job.jobId&#x60; from the POST. Leave it out to get the listing&#39;s latest creation, including one re-run after a failure, whose job id differs from the one you started (&#x60;404&#x60; when the listing was never sent to Vrbo). A push (&#x60;vrbo_push_…&#x60;) always needs its &#x60;jobId&#x60;.
    # @return [Array<(GetVrboPublishJob200Response, Integer, Hash)>] GetVrboPublishJob200Response data, response status code and response headers
    def get_vrbo_publish_job_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.get_vrbo_publish_job ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.get_vrbo_publish_job"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/publish/vrbo'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'jobId'] = opts[:'job_id'] if !opts[:'job_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetVrboPublishJob200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.get_vrbo_publish_job",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#get_vrbo_publish_job\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List a listing's stored photos
    # Returns the photo set currently stored for this listing.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @return [ListingPhotosResponse]
    def list_listing_photos(id, opts = {})
      data, _status_code, _headers = list_listing_photos_with_http_info(id, opts)
      data
    end

    # List a listing&#39;s stored photos
    # Returns the photo set currently stored for this listing.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingPhotosResponse, Integer, Hash)>] ListingPhotosResponse data, response status code and response headers
    def list_listing_photos_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.list_listing_photos ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.list_listing_photos"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/photos'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'ListingPhotosResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.list_listing_photos",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#list_listing_photos\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List a listing's units
    # The units under a listing.  - **Hotel-model PMS (Mews, Cloudbeds):** the listing is a room type and these are its physical rooms. Prices, restrictions and availability are set on the room type, and each reservation is assigned one of these rooms (`reservation.unit.id`). A room can belong to more than one room type. - **Guesty multi-unit listing:** the listing is the parent channels sell, and these are its units. Each unit is also a listing of its own (`listingId`), with its own calendar and stays; a stay on a unit carries `reservation.unit`.  Which unit is free on which night: `units` per day on `GET /v1/availability/{propertyId}`. Any other listing is a single home, which is its own unit, and returns an empty list.
    # @param id [Integer] Listing id.
    # @param [Hash] opts the optional parameters
    # @return [ListListingUnits200Response]
    def list_listing_units(id, opts = {})
      data, _status_code, _headers = list_listing_units_with_http_info(id, opts)
      data
    end

    # List a listing&#39;s units
    # The units under a listing.  - **Hotel-model PMS (Mews, Cloudbeds):** the listing is a room type and these are its physical rooms. Prices, restrictions and availability are set on the room type, and each reservation is assigned one of these rooms (&#x60;reservation.unit.id&#x60;). A room can belong to more than one room type. - **Guesty multi-unit listing:** the listing is the parent channels sell, and these are its units. Each unit is also a listing of its own (&#x60;listingId&#x60;), with its own calendar and stays; a stay on a unit carries &#x60;reservation.unit&#x60;.  Which unit is free on which night: &#x60;units&#x60; per day on &#x60;GET /v1/availability/{propertyId}&#x60;. Any other listing is a single home, which is its own unit, and returns an empty list.
    # @param id [Integer] Listing id.
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListListingUnits200Response, Integer, Hash)>] ListListingUnits200Response data, response status code and response headers
    def list_listing_units_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.list_listing_units ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.list_listing_units"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/units'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'ListListingUnits200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.list_listing_units",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#list_listing_units\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List listings
    # Cursor-paginated list of listings owned by the authenticated workspace. Use `pagination.nextCursor` from one response as the `cursor` query param of the next request to walk the full set. `?offset=` is also accepted as a first-class alias for shallow paging (0..10000) — see the `offset` parameter below. Mutually exclusive with `cursor`. Filters: `q` (substring on name/street/city), `status`, `channel`.  **Optional expansions:** Pass `?include=content` to enrich each row with the rich content slab (summary, description, space, house rules, etc. — sourced from `listings_descriptions` for the `en` locale). Pass `?include=details` for the structural slab (bedrooms, bathrooms, person capacity, check-in window, wifi, house manual, etc.). For an Airbnb listing that has no content of its own yet (imported, never pulled), these and `rooms`, `policies`, `rules`, `pricing`, `photos` are filled from its Airbnb copy, in the same shape. Both default to `null` per row when neither copy has them — distinct from the field being absent (which signals the expansion was not requested). Pass `?include=thumbnail` to guarantee `thumbnailUrl` on every returned row — including the reduced inactive ones. Pass `rooms`, `policies`, `rules`, `pricing`, `fees`, `taxes` or `photos` for the same sections as `GET /v1/listings/{id}`, loaded for the whole page in one go. Combine comma-separated, e.g. `?include=content,thumbnail`. The default response stays lean; consumers must opt in.  **Inactive listings:** by default only active listings are returned. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated (activating it imports anything it is missing, including its calendar), so when `status` asks for inactive ones they carry only `id`, `name`, `status` and `channels` — enough to choose what to activate with `PATCH /v1/listings/{id}`. The `content` and `details` expansions are not applied to them. `?include=thumbnail` is the one exception: it adds `thumbnailUrl` to an inactive row so a single request can render an active/inactive selection screen with pictures, instead of one follow-up call per listing (which an inactive listing would answer with `403 listing_inactive` anyway).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :cursor Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Integer] :limit Max items per page. Hard cap is 100. (default to 20)
    # @option opts [String] :q Case-insensitive substring search on name, street, or city.
    # @option opts [String] :status Filter by listing status. Defaults to &#x60;active&#x60;. Pass &#x60;inactive&#x60; to list the listings you can activate, &#x60;archived&#x60; for archived ones, or &#x60;all&#x60; for every status. Inactive listings are returned with identity fields only — &#x60;id&#x60;, &#x60;name&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60; (&#x60;plan_limit&#x60;, &#x60;unlisted_on_airbnb&#x60; or &#x60;deactivated&#x60;), &#x60;address.city&#x60; and &#x60;channels&#x60; — and never with the street, &#x60;content&#x60; or &#x60;details&#x60;; activate one to see the rest. The only field you can add to an inactive row is &#x60;thumbnailUrl&#x60;, via &#x60;?include&#x3D;thumbnail&#x60;. (default to 'active')
    # @option opts [String] :channel Restrict to listings published on the given channel (&#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;vrbo&#x60;, etc.). Joins through &#x60;listing_platform_links&#x60; and matches active links only.
    # @option opts [Boolean] :guest_favorite Airbnb Guest Favorite: &#x60;true&#x60; returns only listings Airbnb marks as a Guest Favorite (&#x60;airbnbStanding.isGuestFavorite: true&#x60;), &#x60;false&#x60; only those Airbnb says are not. Listings Airbnb has not rated (&#x60;null&#x60;) and listings without Airbnb match neither. Pagination and &#x60;total&#x60; count the filtered set.
    # @option opts [String] :include Comma-separated optional expansions. Currently supported: &#x60;content&#x60;, &#x60;details&#x60;, &#x60;thumbnail&#x60;, &#x60;rooms&#x60;, &#x60;policies&#x60;, &#x60;rules&#x60;, &#x60;pricing&#x60;, &#x60;fees&#x60;, &#x60;taxes&#x60;, &#x60;photos&#x60; (the last seven are described on &#x60;GET /v1/listings/{id}&#x60;; read for the whole page at once). &#x60;thumbnail&#x60; guarantees &#x60;thumbnailUrl&#x60; on every row and is the only expansion that applies to inactive listings. Unknown values return 422 with a &#x60;valid_values&#x60; envelope. (Note: &#x60;amenities&#x60; is not yet supported on the list endpoint — use the detail endpoint to fetch amenity rows for a single listing.)
    # @return [ListingListResponse]
    def list_listings(opts = {})
      data, _status_code, _headers = list_listings_with_http_info(opts)
      data
    end

    # List listings
    # Cursor-paginated list of listings owned by the authenticated workspace. Use &#x60;pagination.nextCursor&#x60; from one response as the &#x60;cursor&#x60; query param of the next request to walk the full set. &#x60;?offset&#x3D;&#x60; is also accepted as a first-class alias for shallow paging (0..10000) — see the &#x60;offset&#x60; parameter below. Mutually exclusive with &#x60;cursor&#x60;. Filters: &#x60;q&#x60; (substring on name/street/city), &#x60;status&#x60;, &#x60;channel&#x60;.  **Optional expansions:** Pass &#x60;?include&#x3D;content&#x60; to enrich each row with the rich content slab (summary, description, space, house rules, etc. — sourced from &#x60;listings_descriptions&#x60; for the &#x60;en&#x60; locale). Pass &#x60;?include&#x3D;details&#x60; for the structural slab (bedrooms, bathrooms, person capacity, check-in window, wifi, house manual, etc.). For an Airbnb listing that has no content of its own yet (imported, never pulled), these and &#x60;rooms&#x60;, &#x60;policies&#x60;, &#x60;rules&#x60;, &#x60;pricing&#x60;, &#x60;photos&#x60; are filled from its Airbnb copy, in the same shape. Both default to &#x60;null&#x60; per row when neither copy has them — distinct from the field being absent (which signals the expansion was not requested). Pass &#x60;?include&#x3D;thumbnail&#x60; to guarantee &#x60;thumbnailUrl&#x60; on every returned row — including the reduced inactive ones. Pass &#x60;rooms&#x60;, &#x60;policies&#x60;, &#x60;rules&#x60;, &#x60;pricing&#x60;, &#x60;fees&#x60;, &#x60;taxes&#x60; or &#x60;photos&#x60; for the same sections as &#x60;GET /v1/listings/{id}&#x60;, loaded for the whole page in one go. Combine comma-separated, e.g. &#x60;?include&#x3D;content,thumbnail&#x60;. The default response stays lean; consumers must opt in.  **Inactive listings:** by default only active listings are returned. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated (activating it imports anything it is missing, including its calendar), so when &#x60;status&#x60; asks for inactive ones they carry only &#x60;id&#x60;, &#x60;name&#x60;, &#x60;status&#x60; and &#x60;channels&#x60; — enough to choose what to activate with &#x60;PATCH /v1/listings/{id}&#x60;. The &#x60;content&#x60; and &#x60;details&#x60; expansions are not applied to them. &#x60;?include&#x3D;thumbnail&#x60; is the one exception: it adds &#x60;thumbnailUrl&#x60; to an inactive row so a single request can render an active/inactive selection screen with pictures, instead of one follow-up call per listing (which an inactive listing would answer with &#x60;403 listing_inactive&#x60; anyway).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :cursor Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [Integer] :limit Max items per page. Hard cap is 100. (default to 20)
    # @option opts [String] :q Case-insensitive substring search on name, street, or city.
    # @option opts [String] :status Filter by listing status. Defaults to &#x60;active&#x60;. Pass &#x60;inactive&#x60; to list the listings you can activate, &#x60;archived&#x60; for archived ones, or &#x60;all&#x60; for every status. Inactive listings are returned with identity fields only — &#x60;id&#x60;, &#x60;name&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60; (&#x60;plan_limit&#x60;, &#x60;unlisted_on_airbnb&#x60; or &#x60;deactivated&#x60;), &#x60;address.city&#x60; and &#x60;channels&#x60; — and never with the street, &#x60;content&#x60; or &#x60;details&#x60;; activate one to see the rest. The only field you can add to an inactive row is &#x60;thumbnailUrl&#x60;, via &#x60;?include&#x3D;thumbnail&#x60;. (default to 'active')
    # @option opts [String] :channel Restrict to listings published on the given channel (&#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;vrbo&#x60;, etc.). Joins through &#x60;listing_platform_links&#x60; and matches active links only.
    # @option opts [Boolean] :guest_favorite Airbnb Guest Favorite: &#x60;true&#x60; returns only listings Airbnb marks as a Guest Favorite (&#x60;airbnbStanding.isGuestFavorite: true&#x60;), &#x60;false&#x60; only those Airbnb says are not. Listings Airbnb has not rated (&#x60;null&#x60;) and listings without Airbnb match neither. Pagination and &#x60;total&#x60; count the filtered set.
    # @option opts [String] :include Comma-separated optional expansions. Currently supported: &#x60;content&#x60;, &#x60;details&#x60;, &#x60;thumbnail&#x60;, &#x60;rooms&#x60;, &#x60;policies&#x60;, &#x60;rules&#x60;, &#x60;pricing&#x60;, &#x60;fees&#x60;, &#x60;taxes&#x60;, &#x60;photos&#x60; (the last seven are described on &#x60;GET /v1/listings/{id}&#x60;; read for the whole page at once). &#x60;thumbnail&#x60; guarantees &#x60;thumbnailUrl&#x60; on every row and is the only expansion that applies to inactive listings. Unknown values return 422 with a &#x60;valid_values&#x60; envelope. (Note: &#x60;amenities&#x60; is not yet supported on the list endpoint — use the detail endpoint to fetch amenity rows for a single listing.)
    # @return [Array<(ListingListResponse, Integer, Hash)>] ListingListResponse data, response status code and response headers
    def list_listings_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.list_listings ...'
      end
      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] > 10000
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling ListingsApi.list_listings, must be smaller than or equal to 10000.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] < 0
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling ListingsApi.list_listings, must be greater than or equal to 0.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 100
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling ListingsApi.list_listings, must be smaller than or equal to 100.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling ListingsApi.list_listings, must be greater than or equal to 1.'
      end

      allowable_values = ["active", "inactive", "archived", "all"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
      query_params[:'offset'] = opts[:'offset'] if !opts[:'offset'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'q'] = opts[:'q'] if !opts[:'q'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'channel'] = opts[:'channel'] if !opts[:'channel'].nil?
      query_params[:'guest_favorite'] = opts[:'guest_favorite'] if !opts[:'guest_favorite'].nil?
      query_params[:'include'] = opts[:'include'] if !opts[:'include'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      header_params[:'X-Schema'] = opts[:'x_schema'] if !opts[:'x_schema'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListingListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.list_listings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#list_listings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Publish a listing's content to Expedia
    # Send the listing's content to Expedia Partner Central (counterpart of `POST /v1/listings/{id}/publish/vrbo`).  With `propertyId` the listing fills that property: a room type is created (or `roomTypeId` updated), check-in/out and policies, photos, and the listing is mapped as one of the room type's units. Without it a property is created (Partner Central takes properties with 2+ units; send `units`, `legalEntity` and `tax`).  `dryRun: true` returns what would be sent and what is `missing`, sending nothing. Otherwise the writes run as Partner Central jobs: `202` with `result.publishId` and `result.jobs`; follow them with `GET` and `?publishId=`.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [PublishListingExpediaRequest] :publish_listing_expedia_request 
    # @return [Hash<String, Object>]
    def publish_listing_expedia(id, opts = {})
      data, _status_code, _headers = publish_listing_expedia_with_http_info(id, opts)
      data
    end

    # Publish a listing&#39;s content to Expedia
    # Send the listing&#39;s content to Expedia Partner Central (counterpart of &#x60;POST /v1/listings/{id}/publish/vrbo&#x60;).  With &#x60;propertyId&#x60; the listing fills that property: a room type is created (or &#x60;roomTypeId&#x60; updated), check-in/out and policies, photos, and the listing is mapped as one of the room type&#39;s units. Without it a property is created (Partner Central takes properties with 2+ units; send &#x60;units&#x60;, &#x60;legalEntity&#x60; and &#x60;tax&#x60;).  &#x60;dryRun: true&#x60; returns what would be sent and what is &#x60;missing&#x60;, sending nothing. Otherwise the writes run as Partner Central jobs: &#x60;202&#x60; with &#x60;result.publishId&#x60; and &#x60;result.jobs&#x60;; follow them with &#x60;GET&#x60; and &#x60;?publishId&#x3D;&#x60;.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [PublishListingExpediaRequest] :publish_listing_expedia_request 
    # @return [Array<(Hash<String, Object>, Integer, Hash)>] Hash<String, Object> data, response status code and response headers
    def publish_listing_expedia_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.publish_listing_expedia ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.publish_listing_expedia"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/publish/expedia'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'publish_listing_expedia_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'Hash<String, Object>'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.publish_listing_expedia",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#publish_listing_expedia\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Publish a listing's content to tiket.com
    # Send the listing's content to tiket.com (counterpart of `POST /v1/listings/{id}/publish/booking`): room content (name, occupancy, beds, facilities, photos, description), rate-plan policies and — for a property Repull created — the property content. The result lists each section that landed (`sections`) and each that did not, with tiket.com's reason (`errors`).  tiket.com only accepts content once it has linked Repull's codes to the property: true for a property Repull created, and for an existing property after `POST /v1/channels/tiket/setup` `request-content-mapping`. Until then the call returns `409 tiket_content_not_mapped`. Prices and availability are not content: they are sent automatically, or with `POST /v1/channels/tiket/sync`.  A listing mapped on more than one tiket.com property takes `hotelId`.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [PublishListingTiketRequest] :publish_listing_tiket_request 
    # @return [ListingPublishTiketResponse]
    def publish_listing_tiket(id, opts = {})
      data, _status_code, _headers = publish_listing_tiket_with_http_info(id, opts)
      data
    end

    # Publish a listing&#39;s content to tiket.com
    # Send the listing&#39;s content to tiket.com (counterpart of &#x60;POST /v1/listings/{id}/publish/booking&#x60;): room content (name, occupancy, beds, facilities, photos, description), rate-plan policies and — for a property Repull created — the property content. The result lists each section that landed (&#x60;sections&#x60;) and each that did not, with tiket.com&#39;s reason (&#x60;errors&#x60;).  tiket.com only accepts content once it has linked Repull&#39;s codes to the property: true for a property Repull created, and for an existing property after &#x60;POST /v1/channels/tiket/setup&#x60; &#x60;request-content-mapping&#x60;. Until then the call returns &#x60;409 tiket_content_not_mapped&#x60;. Prices and availability are not content: they are sent automatically, or with &#x60;POST /v1/channels/tiket/sync&#x60;.  A listing mapped on more than one tiket.com property takes &#x60;hotelId&#x60;.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [PublishListingTiketRequest] :publish_listing_tiket_request 
    # @return [Array<(ListingPublishTiketResponse, Integer, Hash)>] ListingPublishTiketResponse data, response status code and response headers
    def publish_listing_tiket_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.publish_listing_tiket ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.publish_listing_tiket"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/publish/tiket'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'publish_listing_tiket_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ListingPublishTiketResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.publish_listing_tiket",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#publish_listing_tiket\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Publish a listing to Airbnb
    # Push a Repull listing's canonical content to Airbnb. Pass `airbnbConnectionId` to update an already-mapped Airbnb listing, or `hostId` to create a brand-new Airbnb listing under that host.  **A publish is not one call to Airbnb.** It is up to eight independent ones — details, description, amenities, rooms, policies, photos, pricing, checkout_tasks — and each can fail on its own. `result.published` is true only when every attempted section landed; `result.sections` lists the ones that did and `result.errors[]` carries Airbnb's own reason, per section, for the ones that did not. **A partial publish is normal and is not rolled back**: what succeeded stays applied. Publish again once you have fixed the failing sections — a re-publish of an unchanged section is harmless.  `result.live` is a different question from `result.published`. `published` is about CONTENT — every attempted section landed. `live` is about whether the listing takes bookings: it is true only when activation was actually performed and succeeded. A create can land all eight sections and still leave the listing inactive, because activation is skipped when instant-booking cannot be confirmed to be off — so `published: true` with `live: false` is a real and common outcome, and `result.warnings` says why. `live` is ABSENT, not `false`, when activation was never part of the operation: publishing to an already-mapped listing updates content and activates nothing. Only treat a listing as not-live when `live` is present and false.  `result.warnings[]` lists steps that failed WITHOUT failing the publish — optional work the push carried on past. They were previously swallowed, so the only sign of one was a listing that was somehow not quite right afterwards. A publish can be `published: true` and still carry warnings; read them before concluding nothing needs doing.  `result.lockedFields` names the fields Airbnb has locked on this listing because the host edited them on Airbnb. Retrying unchanged does not help: Airbnb answers 200 and applies nothing. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973. `GET /v1/channels/airbnb/listings/{id}` reports the same list up front.  **Which fields this pushes** — title, description sections and house rules (English/primary locale), amenities, rooms and beds, photos, nightly price and fees, cancellation policy and guest controls, check-in/out times, quiet hours, property and room type, checkout tasks. Checkout tasks reach Airbnb as its before-checkout requests: a `lock_up` task becomes `lockUp`, and the other tasks (towels, trash, turning things off, keys, additional requests) become lines of `requestsBeforeCheckout` — `GET /v1/channels/airbnb/listings/{id}/checkout-guide` shows the result, `PUT …/checkout-guide` sets them directly. **Rooms and beds** are sent only when the listing's rooms changed (`rooms` in `PUT /v1/listings/{id}/content`), with `force`, or when the Airbnb listing has no rooms yet; a publish that changed nothing else about rooms leaves Airbnb's rooms, their ids and the photos in them as they are. When rooms are sent, only what differs changes: a room whose beds changed is updated in place and keeps its Airbnb room id, a new room is added and a removed one deleted. **Not pushed by this endpoint:** non-primary locales (`PUT /v1/channels/airbnb/listings/{id}/descriptions`), guest-safety disclosures (`PUT …/safety-disclosures`), check-in method (`PUT …/details`), permits (`PUT …/permits`), and the calendar (`PUT …/availability`).  **Photos on a listing already on Airbnb follow the listing's own** (`PUT /v1/listings/{id}/content`): new photos are uploaded, photos the listing no longer has are deleted, and the listing's order is applied with its cover (the listing's thumbnail, else its first photo) first. Only photos Repull uploaded, or matched to one of the listing's photos, are ever deleted; a photo the host added on Airbnb is never deleted and stays after the listing's. `result.photos` reports uploads, deletions, order, cover and every photo step that failed.  `force: true` re-pushes every section, ignoring dirty-field tracking. Without it only the sections changed since the last successful publish are sent.  Send `Idempotency-Key` to make a retry safe: a timeout on a publish otherwise leaves you unable to tell whether it ran.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [ListingPublishAirbnbRequest] :listing_publish_airbnb_request 
    # @return [ListingPublishAirbnbResponse]
    def publish_listing_to_airbnb(id, opts = {})
      data, _status_code, _headers = publish_listing_to_airbnb_with_http_info(id, opts)
      data
    end

    # Publish a listing to Airbnb
    # Push a Repull listing&#39;s canonical content to Airbnb. Pass &#x60;airbnbConnectionId&#x60; to update an already-mapped Airbnb listing, or &#x60;hostId&#x60; to create a brand-new Airbnb listing under that host.  **A publish is not one call to Airbnb.** It is up to eight independent ones — details, description, amenities, rooms, policies, photos, pricing, checkout_tasks — and each can fail on its own. &#x60;result.published&#x60; is true only when every attempted section landed; &#x60;result.sections&#x60; lists the ones that did and &#x60;result.errors[]&#x60; carries Airbnb&#39;s own reason, per section, for the ones that did not. **A partial publish is normal and is not rolled back**: what succeeded stays applied. Publish again once you have fixed the failing sections — a re-publish of an unchanged section is harmless.  &#x60;result.live&#x60; is a different question from &#x60;result.published&#x60;. &#x60;published&#x60; is about CONTENT — every attempted section landed. &#x60;live&#x60; is about whether the listing takes bookings: it is true only when activation was actually performed and succeeded. A create can land all eight sections and still leave the listing inactive, because activation is skipped when instant-booking cannot be confirmed to be off — so &#x60;published: true&#x60; with &#x60;live: false&#x60; is a real and common outcome, and &#x60;result.warnings&#x60; says why. &#x60;live&#x60; is ABSENT, not &#x60;false&#x60;, when activation was never part of the operation: publishing to an already-mapped listing updates content and activates nothing. Only treat a listing as not-live when &#x60;live&#x60; is present and false.  &#x60;result.warnings[]&#x60; lists steps that failed WITHOUT failing the publish — optional work the push carried on past. They were previously swallowed, so the only sign of one was a listing that was somehow not quite right afterwards. A publish can be &#x60;published: true&#x60; and still carry warnings; read them before concluding nothing needs doing.  &#x60;result.lockedFields&#x60; names the fields Airbnb has locked on this listing because the host edited them on Airbnb. Retrying unchanged does not help: Airbnb answers 200 and applies nothing. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973. &#x60;GET /v1/channels/airbnb/listings/{id}&#x60; reports the same list up front.  **Which fields this pushes** — title, description sections and house rules (English/primary locale), amenities, rooms and beds, photos, nightly price and fees, cancellation policy and guest controls, check-in/out times, quiet hours, property and room type, checkout tasks. Checkout tasks reach Airbnb as its before-checkout requests: a &#x60;lock_up&#x60; task becomes &#x60;lockUp&#x60;, and the other tasks (towels, trash, turning things off, keys, additional requests) become lines of &#x60;requestsBeforeCheckout&#x60; — &#x60;GET /v1/channels/airbnb/listings/{id}/checkout-guide&#x60; shows the result, &#x60;PUT …/checkout-guide&#x60; sets them directly. **Rooms and beds** are sent only when the listing&#39;s rooms changed (&#x60;rooms&#x60; in &#x60;PUT /v1/listings/{id}/content&#x60;), with &#x60;force&#x60;, or when the Airbnb listing has no rooms yet; a publish that changed nothing else about rooms leaves Airbnb&#39;s rooms, their ids and the photos in them as they are. When rooms are sent, only what differs changes: a room whose beds changed is updated in place and keeps its Airbnb room id, a new room is added and a removed one deleted. **Not pushed by this endpoint:** non-primary locales (&#x60;PUT /v1/channels/airbnb/listings/{id}/descriptions&#x60;), guest-safety disclosures (&#x60;PUT …/safety-disclosures&#x60;), check-in method (&#x60;PUT …/details&#x60;), permits (&#x60;PUT …/permits&#x60;), and the calendar (&#x60;PUT …/availability&#x60;).  **Photos on a listing already on Airbnb follow the listing&#39;s own** (&#x60;PUT /v1/listings/{id}/content&#x60;): new photos are uploaded, photos the listing no longer has are deleted, and the listing&#39;s order is applied with its cover (the listing&#39;s thumbnail, else its first photo) first. Only photos Repull uploaded, or matched to one of the listing&#39;s photos, are ever deleted; a photo the host added on Airbnb is never deleted and stays after the listing&#39;s. &#x60;result.photos&#x60; reports uploads, deletions, order, cover and every photo step that failed.  &#x60;force: true&#x60; re-pushes every section, ignoring dirty-field tracking. Without it only the sections changed since the last successful publish are sent.  Send &#x60;Idempotency-Key&#x60; to make a retry safe: a timeout on a publish otherwise leaves you unable to tell whether it ran.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [ListingPublishAirbnbRequest] :listing_publish_airbnb_request 
    # @return [Array<(ListingPublishAirbnbResponse, Integer, Hash)>] ListingPublishAirbnbResponse data, response status code and response headers
    def publish_listing_to_airbnb_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.publish_listing_to_airbnb ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.publish_listing_to_airbnb"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ListingsApi.publish_listing_to_airbnb, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/listings/{id}/publish/airbnb'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'listing_publish_airbnb_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ListingPublishAirbnbResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.publish_listing_to_airbnb",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#publish_listing_to_airbnb\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Publish a listing to Booking.com
    # Push a Repull listing's content to Booking.com. The listing must already be mapped to a Booking.com property + room — claim the hotel through the Connect Booking flow, then map its rooms with `POST /v1/connect/booking/map-rooms`.  **Which property the content lands in.** A listing can be mapped to more than one Booking.com property; the same unit re-listed under a new property keeps its old mapping, and workspaces routinely sit on five or six. When the listing has exactly one property you need send nothing. When it has several, name one with `hotelId` in the body (or `?hotel_id=` — the same value, accepted either way, body wins if you send both). Omit it on such a listing and the push is refused with **`409 ambiguous_booking_mapping`**, listing the candidate ids: content pushed into a property chosen for you lands on the wrong listing and reports success, which is worse than a refusal. `GET /v1/channels/booking/properties` lists every property with the listings mapped under it. Naming a property this listing is not mapped to is a `404` that names the ones it is.  The property that actually received the content comes back as `result.hotelId`.  **A publish is not one call to Booking.com.** It is several independent Content API calls — details, description, amenities, rooms, photos, pricing — and each can fail on its own. `result.published` is true only when every attempted section landed; `result.sections` lists the ones that did and `result.errors[]` carries Booking.com's own reason, per section, for the ones that did not. A property whose Content API credentials do not cover a section answers 403 for that section alone. **A partial publish is normal and is not rolled back**: what succeeded stays applied. Fix the failing sections and publish again — re-publishing an unchanged section is harmless.  **Photos follow the listing's own.** New photos are uploaded; photos the listing no longer has are deleted (only photos Repull uploaded or matched to one of the listing's photos — never a photo the host added on Booking.com, and never one another listing on the property uses); the listing's photos are put in this listing's room gallery in the listing's order. When no other listing shares the property, the listing's cover becomes the property's main photo and the property gallery follows the listing's order (smart ordering is turned off for that); on a shared property those are left alone and `result.photos.skipped` says so. Booking.com gives an uploaded photo its id only after processing it (seconds to minutes), so new photos get their position on the **next** publish: `result.photos.pending` counts them and `result.warnings` says so.  A listing with no Booking.com property mapped at all is not an error: the call returns `result.published: false` with `result.reason` and `result.hotelId: null`, and nothing is pushed.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  A listing with no Booking.com room linked is refused with `409 listing_not_on_booking` and the next step, rather than answered with `published: false`.  **Long publishes answer 202.** The publish runs in the background, one at a time per listing, with a time limit. This call waits up to about 12 seconds: a publish that finishes in that time answers `200` with the full result, exactly as before (plus `publishId`). One that is still running answers **`202`** with `publishId`, `status: \"running\"` and `statusUrl` — the publish carries on, and its result appears on `GET /v1/listings/{id}/publish-status` as the booking channel's `lastPublish` (match it by `publishId`; `pushStatus` stays `pushing` until it is there). Send `wait: false` (or `?wait=false`) to get the `202` at once. Calling again while a publish runs does not start a second one: it answers with the running publish's `publishId` and `alreadyRunning: true`. A section the publish did not reach before its time limit is listed in `errors` — publish again to send it.  **What a publish will not overwrite.** A publish fills what Booking.com is missing and sends what you changed since the last publish (through `PUT /v1/listings/{id}/content`); it does not replace what the host set in the Extranet with an older copy. A property description Booking.com already holds is kept unless you changed the listing's description; the short summary is never sent in place of the description. Facilities Booking.com already holds are kept (none are unticked) unless you changed the listing's amenities; parking is only sent then. Photos already on the property are recognised and never uploaded again. A derived rate plan keeps its own cancellation policy, and a rate plan's open or closed nights are never changed. Each section left alone is listed in `result.skipped` with the reason.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com property to publish into, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;, accepted so this route reads the same as every other Booking listing-addressed route. The body wins when both are sent.
    # @option opts [Boolean] :wait &#x60;false&#x60; answers &#x60;202&#x60; as soon as the publish has started, without waiting for it. Same as &#x60;wait: false&#x60; in the body. (default to true)
    # @option opts [ListingPublishBookingRequest] :listing_publish_booking_request 
    # @return [ListingPublishBookingResponse]
    def publish_listing_to_booking(id, opts = {})
      data, _status_code, _headers = publish_listing_to_booking_with_http_info(id, opts)
      data
    end

    # Publish a listing to Booking.com
    # Push a Repull listing&#39;s content to Booking.com. The listing must already be mapped to a Booking.com property + room — claim the hotel through the Connect Booking flow, then map its rooms with &#x60;POST /v1/connect/booking/map-rooms&#x60;.  **Which property the content lands in.** A listing can be mapped to more than one Booking.com property; the same unit re-listed under a new property keeps its old mapping, and workspaces routinely sit on five or six. When the listing has exactly one property you need send nothing. When it has several, name one with &#x60;hotelId&#x60; in the body (or &#x60;?hotel_id&#x3D;&#x60; — the same value, accepted either way, body wins if you send both). Omit it on such a listing and the push is refused with **&#x60;409 ambiguous_booking_mapping&#x60;**, listing the candidate ids: content pushed into a property chosen for you lands on the wrong listing and reports success, which is worse than a refusal. &#x60;GET /v1/channels/booking/properties&#x60; lists every property with the listings mapped under it. Naming a property this listing is not mapped to is a &#x60;404&#x60; that names the ones it is.  The property that actually received the content comes back as &#x60;result.hotelId&#x60;.  **A publish is not one call to Booking.com.** It is several independent Content API calls — details, description, amenities, rooms, photos, pricing — and each can fail on its own. &#x60;result.published&#x60; is true only when every attempted section landed; &#x60;result.sections&#x60; lists the ones that did and &#x60;result.errors[]&#x60; carries Booking.com&#39;s own reason, per section, for the ones that did not. A property whose Content API credentials do not cover a section answers 403 for that section alone. **A partial publish is normal and is not rolled back**: what succeeded stays applied. Fix the failing sections and publish again — re-publishing an unchanged section is harmless.  **Photos follow the listing&#39;s own.** New photos are uploaded; photos the listing no longer has are deleted (only photos Repull uploaded or matched to one of the listing&#39;s photos — never a photo the host added on Booking.com, and never one another listing on the property uses); the listing&#39;s photos are put in this listing&#39;s room gallery in the listing&#39;s order. When no other listing shares the property, the listing&#39;s cover becomes the property&#39;s main photo and the property gallery follows the listing&#39;s order (smart ordering is turned off for that); on a shared property those are left alone and &#x60;result.photos.skipped&#x60; says so. Booking.com gives an uploaded photo its id only after processing it (seconds to minutes), so new photos get their position on the **next** publish: &#x60;result.photos.pending&#x60; counts them and &#x60;result.warnings&#x60; says so.  A listing with no Booking.com property mapped at all is not an error: the call returns &#x60;result.published: false&#x60; with &#x60;result.reason&#x60; and &#x60;result.hotelId: null&#x60;, and nothing is pushed.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  A listing with no Booking.com room linked is refused with &#x60;409 listing_not_on_booking&#x60; and the next step, rather than answered with &#x60;published: false&#x60;.  **Long publishes answer 202.** The publish runs in the background, one at a time per listing, with a time limit. This call waits up to about 12 seconds: a publish that finishes in that time answers &#x60;200&#x60; with the full result, exactly as before (plus &#x60;publishId&#x60;). One that is still running answers **&#x60;202&#x60;** with &#x60;publishId&#x60;, &#x60;status: \&quot;running\&quot;&#x60; and &#x60;statusUrl&#x60; — the publish carries on, and its result appears on &#x60;GET /v1/listings/{id}/publish-status&#x60; as the booking channel&#39;s &#x60;lastPublish&#x60; (match it by &#x60;publishId&#x60;; &#x60;pushStatus&#x60; stays &#x60;pushing&#x60; until it is there). Send &#x60;wait: false&#x60; (or &#x60;?wait&#x3D;false&#x60;) to get the &#x60;202&#x60; at once. Calling again while a publish runs does not start a second one: it answers with the running publish&#39;s &#x60;publishId&#x60; and &#x60;alreadyRunning: true&#x60;. A section the publish did not reach before its time limit is listed in &#x60;errors&#x60; — publish again to send it.  **What a publish will not overwrite.** A publish fills what Booking.com is missing and sends what you changed since the last publish (through &#x60;PUT /v1/listings/{id}/content&#x60;); it does not replace what the host set in the Extranet with an older copy. A property description Booking.com already holds is kept unless you changed the listing&#39;s description; the short summary is never sent in place of the description. Facilities Booking.com already holds are kept (none are unticked) unless you changed the listing&#39;s amenities; parking is only sent then. Photos already on the property are recognised and never uploaded again. A derived rate plan keeps its own cancellation policy, and a rate plan&#39;s open or closed nights are never changed. Each section left alone is listed in &#x60;result.skipped&#x60; with the reason.
    # @param id [Integer] Repull listing id — NOT a Booking.com hotel id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com property to publish into, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;, accepted so this route reads the same as every other Booking listing-addressed route. The body wins when both are sent.
    # @option opts [Boolean] :wait &#x60;false&#x60; answers &#x60;202&#x60; as soon as the publish has started, without waiting for it. Same as &#x60;wait: false&#x60; in the body. (default to true)
    # @option opts [ListingPublishBookingRequest] :listing_publish_booking_request 
    # @return [Array<(ListingPublishBookingResponse, Integer, Hash)>] ListingPublishBookingResponse data, response status code and response headers
    def publish_listing_to_booking_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.publish_listing_to_booking ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.publish_listing_to_booking"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/publish/booking'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?
      query_params[:'wait'] = opts[:'wait'] if !opts[:'wait'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'listing_publish_booking_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ListingPublishBookingResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.publish_listing_to_booking",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#publish_listing_to_booking\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create or update a listing on Vrbo
    # **A listing not yet on Vrbo** is created there; **a listing already linked to a Vrbo listing** gets its content pushed onto that listing (`mode: update`, below).  Creates the listing on Vrbo in the host's connected Vrbo account, from the listing's content: title (the headline) and description, property type, rooms and beds (bathroom types, living-room sofa beds), amenities, photos with their captions, house rules (guests, minimum age, children, pets, smoking, events), check-in and check-out times, minimum stay, advance notice and booking window, the nightly price, cleaning, pet and extra-guest fees, the cancellation policy and the licence number. Vrbo's automatic new-listing discount is turned off so the listing sells at your prices.  **It is a job.** Vrbo's onboarding takes 5–15 minutes (photos go up one at a time), so this answers `202` with `job.jobId`. Poll `GET /v1/listings/{id}/publish/vrbo?jobId=` for each finished step. When Vrbo has published the listing, that read links the new Vrbo unit to the listing with calendar sync on and queues the whole calendar (prices, availability, minimum stay) to Vrbo: **keep polling until `linked` is true.** The same read then starts `followUp`: the push of the fields only Vrbo shows (`vrbo` in the listing content). The field-by-field map is at https://repull.dev/docs/channels/vrbo/listing-content#vrbo-field-map.  **Which text goes where.** Headline: `title` (10–80 characters; Vrbo refuses `|`). Internal property name: `vrbo.propertyName` (else the title). Description: `vrbo.description` when sent, else the listing's `description`, else the listing's summary sections.  **Which account.** A workspace with one Vrbo account needs nothing. With several, name it with `accountId` (`\"vrbo:13\"`, as the connection id). An account connected with messaging access is refused with `403 vrbo_messaging_access`.  **Missing content** (street address, city, photos, nightly price, description) is refused with `422 listing_incomplete` naming what is missing. A run that failed part-way leaves an unpublished Vrbo property: publishing again completes it instead of creating a second one.  **Update (listing already on Vrbo).** Write the content with `PUT /v1/listings/{id}/content`, then publish: the listing's content is pushed onto its existing Vrbo listing, section by section — headline and description, property type, amenities, house rules (check-in/out, guests, children, pets, smoking, events), booking settings (instant book, minimum stay, notice, booking window), cancellation policy, cleaning/pet/extra-guest fees, the base rate (with the unit's markup) and the weekly and monthly stay discounts over the booking window (`rates`; the nights keep the prices Vrbo has). Rates and the base rate share Vrbo's calendar quota with the listing's calendar push: when it is writing, those steps wait for it (up to 3 minutes) and try once more, else they end `failed` with `vrbo_calendar_busy` — publish again later. Each write is partial (a field the content has no value for is left alone) and is read back from Vrbo. The fields only Vrbo shows — sent as `vrbo` in `PUT /v1/listings/{id}/content` — are pushed too: the internal property name (`details`), the minimum age and custom rules (`house-rules`), the host's own Vrbo amenity values (`amenities`), `story`, `additional-info`, `location` and the welcome guide (`checkin-guide`); the security deposit goes as `protection`. **Rooms** are pushed only when named (`sections: [\"rooms\"]`): the bedrooms and their beds, the bathroom types (full / half), and living rooms or offices with beds (a sofa bed) are made to match the listing's rooms. **Photos** follow the listing on every push (`photos` section): the listing's new photos are added, the ones it no longer has are deleted, and the listing's order is applied with its cover first. Only photos Repull added to Vrbo, or matched to one of the listing's photos, are ever deleted — a photo the host added on Vrbo is never deleted, and stays after the listing's. On a Vrbo listing Repull has no photo record for yet (linked from Vrbo, or created before Dec 2026) a default push leaves Vrbo's photos as they are and its `photos` step says so; publish once with `sections: [\"photos\"]` to replace Vrbo's photos with the listing's (added first; Vrbo's earlier photos are removed only when every add succeeded), and later pushes keep them in step. Permits are not replaced on an existing listing (`skipped` says so): edit them with `…/permits`. It is a job too (a few minutes: Vrbo calls are spaced ~3 s apart per account): poll `GET ?jobId=` — each entry of `job.sections` has its `status`, Vrbo's refusals and what Vrbo stored. Limit it with `sections` (e.g. `[\"descriptions\", \"fees\"]`); name the Vrbo listing with `vrboListingNumber` when the listing is linked to several. One push per listing at a time (`409 vrbo_push_running`). Needs full access (`403 vrbo_messaging_access` otherwise).  Prices, availability and minimum stay per night always go through the calendar: `PUT /v1/availability/{propertyId}`.
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @option opts [PublishListingToVrboRequest] :publish_listing_to_vrbo_request 
    # @return [GetVrboPublishJob200Response]
    def publish_listing_to_vrbo(id, opts = {})
      data, _status_code, _headers = publish_listing_to_vrbo_with_http_info(id, opts)
      data
    end

    # Create or update a listing on Vrbo
    # **A listing not yet on Vrbo** is created there; **a listing already linked to a Vrbo listing** gets its content pushed onto that listing (&#x60;mode: update&#x60;, below).  Creates the listing on Vrbo in the host&#39;s connected Vrbo account, from the listing&#39;s content: title (the headline) and description, property type, rooms and beds (bathroom types, living-room sofa beds), amenities, photos with their captions, house rules (guests, minimum age, children, pets, smoking, events), check-in and check-out times, minimum stay, advance notice and booking window, the nightly price, cleaning, pet and extra-guest fees, the cancellation policy and the licence number. Vrbo&#39;s automatic new-listing discount is turned off so the listing sells at your prices.  **It is a job.** Vrbo&#39;s onboarding takes 5–15 minutes (photos go up one at a time), so this answers &#x60;202&#x60; with &#x60;job.jobId&#x60;. Poll &#x60;GET /v1/listings/{id}/publish/vrbo?jobId&#x3D;&#x60; for each finished step. When Vrbo has published the listing, that read links the new Vrbo unit to the listing with calendar sync on and queues the whole calendar (prices, availability, minimum stay) to Vrbo: **keep polling until &#x60;linked&#x60; is true.** The same read then starts &#x60;followUp&#x60;: the push of the fields only Vrbo shows (&#x60;vrbo&#x60; in the listing content). The field-by-field map is at https://repull.dev/docs/channels/vrbo/listing-content#vrbo-field-map.  **Which text goes where.** Headline: &#x60;title&#x60; (10–80 characters; Vrbo refuses &#x60;|&#x60;). Internal property name: &#x60;vrbo.propertyName&#x60; (else the title). Description: &#x60;vrbo.description&#x60; when sent, else the listing&#39;s &#x60;description&#x60;, else the listing&#39;s summary sections.  **Which account.** A workspace with one Vrbo account needs nothing. With several, name it with &#x60;accountId&#x60; (&#x60;\&quot;vrbo:13\&quot;&#x60;, as the connection id). An account connected with messaging access is refused with &#x60;403 vrbo_messaging_access&#x60;.  **Missing content** (street address, city, photos, nightly price, description) is refused with &#x60;422 listing_incomplete&#x60; naming what is missing. A run that failed part-way leaves an unpublished Vrbo property: publishing again completes it instead of creating a second one.  **Update (listing already on Vrbo).** Write the content with &#x60;PUT /v1/listings/{id}/content&#x60;, then publish: the listing&#39;s content is pushed onto its existing Vrbo listing, section by section — headline and description, property type, amenities, house rules (check-in/out, guests, children, pets, smoking, events), booking settings (instant book, minimum stay, notice, booking window), cancellation policy, cleaning/pet/extra-guest fees, the base rate (with the unit&#39;s markup) and the weekly and monthly stay discounts over the booking window (&#x60;rates&#x60;; the nights keep the prices Vrbo has). Rates and the base rate share Vrbo&#39;s calendar quota with the listing&#39;s calendar push: when it is writing, those steps wait for it (up to 3 minutes) and try once more, else they end &#x60;failed&#x60; with &#x60;vrbo_calendar_busy&#x60; — publish again later. Each write is partial (a field the content has no value for is left alone) and is read back from Vrbo. The fields only Vrbo shows — sent as &#x60;vrbo&#x60; in &#x60;PUT /v1/listings/{id}/content&#x60; — are pushed too: the internal property name (&#x60;details&#x60;), the minimum age and custom rules (&#x60;house-rules&#x60;), the host&#39;s own Vrbo amenity values (&#x60;amenities&#x60;), &#x60;story&#x60;, &#x60;additional-info&#x60;, &#x60;location&#x60; and the welcome guide (&#x60;checkin-guide&#x60;); the security deposit goes as &#x60;protection&#x60;. **Rooms** are pushed only when named (&#x60;sections: [\&quot;rooms\&quot;]&#x60;): the bedrooms and their beds, the bathroom types (full / half), and living rooms or offices with beds (a sofa bed) are made to match the listing&#39;s rooms. **Photos** follow the listing on every push (&#x60;photos&#x60; section): the listing&#39;s new photos are added, the ones it no longer has are deleted, and the listing&#39;s order is applied with its cover first. Only photos Repull added to Vrbo, or matched to one of the listing&#39;s photos, are ever deleted — a photo the host added on Vrbo is never deleted, and stays after the listing&#39;s. On a Vrbo listing Repull has no photo record for yet (linked from Vrbo, or created before Dec 2026) a default push leaves Vrbo&#39;s photos as they are and its &#x60;photos&#x60; step says so; publish once with &#x60;sections: [\&quot;photos\&quot;]&#x60; to replace Vrbo&#39;s photos with the listing&#39;s (added first; Vrbo&#39;s earlier photos are removed only when every add succeeded), and later pushes keep them in step. Permits are not replaced on an existing listing (&#x60;skipped&#x60; says so): edit them with &#x60;…/permits&#x60;. It is a job too (a few minutes: Vrbo calls are spaced ~3 s apart per account): poll &#x60;GET ?jobId&#x3D;&#x60; — each entry of &#x60;job.sections&#x60; has its &#x60;status&#x60;, Vrbo&#39;s refusals and what Vrbo stored. Limit it with &#x60;sections&#x60; (e.g. &#x60;[\&quot;descriptions\&quot;, \&quot;fees\&quot;]&#x60;); name the Vrbo listing with &#x60;vrboListingNumber&#x60; when the listing is linked to several. One push per listing at a time (&#x60;409 vrbo_push_running&#x60;). Needs full access (&#x60;403 vrbo_messaging_access&#x60; otherwise).  Prices, availability and minimum stay per night always go through the calendar: &#x60;PUT /v1/availability/{propertyId}&#x60;.
    # @param id [Integer] Repull listing id
    # @param [Hash] opts the optional parameters
    # @option opts [PublishListingToVrboRequest] :publish_listing_to_vrbo_request 
    # @return [Array<(GetVrboPublishJob200Response, Integer, Hash)>] GetVrboPublishJob200Response data, response status code and response headers
    def publish_listing_to_vrbo_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.publish_listing_to_vrbo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.publish_listing_to_vrbo"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/publish/vrbo'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'publish_listing_to_vrbo_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'GetVrboPublishJob200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.publish_listing_to_vrbo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#publish_listing_to_vrbo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Refresh a listing from Airbnb
    # Re-read this listing from Airbnb and update your stored copy, then report what was refreshed and when. The mirror image of `POST /v1/listings/{id}/publish/airbnb`.  Every other Airbnb read on this API is served from our database. This endpoint is the one that goes and asks Airbnb — use it after a push, to see the values Airbnb actually kept, or when a host has changed something in the Airbnb app.  **What it refreshes:** basic listing facts (property type, bedrooms, beds, bathrooms, capacity), descriptions, photos, rooms and beds, amenities, booking settings (check-in/check-out windows, guest controls, cancellation policy), stay rules (min/max nights, advance-booking window, turnover buffer), pricing settings and standard fees, permits, checkout tasks and the check-in guide. After it returns, those values are what `GET /v1/listings/{id}?include=content,details` and the `/v1/channels/airbnb/**` routes serve.  **What it does NOT refresh:** the calendar (nightly rates and availability — see `GET /v1/channels/airbnb/listings/{id}/availability`), reservations, messages, reviews or payouts. Those arrive continuously through the channel's own sync and never need a manual pull.  **Runs synchronously** — the response is the result, not a job id. Expect several seconds.  **One pull per listing per 15 minutes.** A pull is roughly a dozen Airbnb calls; a second call inside the window returns `429 rate_limit_exceeded` with `Retry-After` and `nextPullAvailableAt`, and makes no Airbnb calls. Two simultaneous calls cannot both run.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [ListingPullAirbnbRequest] :listing_pull_airbnb_request 
    # @return [ListingPullResponse]
    def pull_listing_from_airbnb(id, opts = {})
      data, _status_code, _headers = pull_listing_from_airbnb_with_http_info(id, opts)
      data
    end

    # Refresh a listing from Airbnb
    # Re-read this listing from Airbnb and update your stored copy, then report what was refreshed and when. The mirror image of &#x60;POST /v1/listings/{id}/publish/airbnb&#x60;.  Every other Airbnb read on this API is served from our database. This endpoint is the one that goes and asks Airbnb — use it after a push, to see the values Airbnb actually kept, or when a host has changed something in the Airbnb app.  **What it refreshes:** basic listing facts (property type, bedrooms, beds, bathrooms, capacity), descriptions, photos, rooms and beds, amenities, booking settings (check-in/check-out windows, guest controls, cancellation policy), stay rules (min/max nights, advance-booking window, turnover buffer), pricing settings and standard fees, permits, checkout tasks and the check-in guide. After it returns, those values are what &#x60;GET /v1/listings/{id}?include&#x3D;content,details&#x60; and the &#x60;/v1/channels/airbnb/**&#x60; routes serve.  **What it does NOT refresh:** the calendar (nightly rates and availability — see &#x60;GET /v1/channels/airbnb/listings/{id}/availability&#x60;), reservations, messages, reviews or payouts. Those arrive continuously through the channel&#39;s own sync and never need a manual pull.  **Runs synchronously** — the response is the result, not a job id. Expect several seconds.  **One pull per listing per 15 minutes.** A pull is roughly a dozen Airbnb calls; a second call inside the window returns &#x60;429 rate_limit_exceeded&#x60; with &#x60;Retry-After&#x60; and &#x60;nextPullAvailableAt&#x60;, and makes no Airbnb calls. Two simultaneous calls cannot both run.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [ListingPullAirbnbRequest] :listing_pull_airbnb_request 
    # @return [Array<(ListingPullResponse, Integer, Hash)>] ListingPullResponse data, response status code and response headers
    def pull_listing_from_airbnb_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.pull_listing_from_airbnb ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.pull_listing_from_airbnb"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pull/airbnb'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'listing_pull_airbnb_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ListingPullResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.pull_listing_from_airbnb",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#pull_listing_from_airbnb\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Refresh a listing from Booking.com
    # Re-read this listing's Booking.com property from Booking.com and update your stored copy, then report what was refreshed and when — the Booking.com counterpart of `POST /v1/listings/{id}/pull/airbnb` and `/pull/vrbo`. Use it after the host changed something on Booking.com, or after a publish, to see what Booking.com kept.  **Official Booking.com connection only.** The property is read through Booking.com's official APIs. A property connected through the Booking.com Extranet login answers `422 not_available_on_extranet`.  **What it refreshes:** the property details (property type, rooms, capacity, check-in and check-out times), descriptions, photos, rooms and beds, and policies (children, smoking, pets, damage deposit). After it returns, those values are what `GET /v1/listings/{id}?include=content,details` serves. Booking.com facilities are kept on the Booking.com copy only (`GET /v1/channels/booking/content?type=facilities`). A read never changes the property on Booking.com.  **What it does NOT refresh:** the calendar (rates and availability), reservations, messages, reviews or payouts. Those arrive through the channel's own sync.  **Which property:** a listing mapped under several Booking.com properties needs `hotelId` (body) or `?hotel_id=`; without it the call answers `409 ambiguous_booking_mapping` with the ids to choose from.  **Runs synchronously** — the response is the result, not a job id. Expect around 30 seconds.  `refreshedFromChannel: false` means Booking.com did not answer this time and your stored copy was used; `refreshError` gives the reason.  **One pull per listing per 15 minutes.** A second call inside the window returns `429 rate_limit_exceeded` with `Retry-After` and `nextPullAvailableAt`, and makes no Booking.com calls.  Returns `403 listing_inactive` when the listing is inactive.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id The Booking.com property to pull from, when the listing is mapped under several. Same as &#x60;hotelId&#x60; in the body.
    # @option opts [PullListingFromBookingRequest] :pull_listing_from_booking_request 
    # @return [PullListingFromBooking200Response]
    def pull_listing_from_booking(id, opts = {})
      data, _status_code, _headers = pull_listing_from_booking_with_http_info(id, opts)
      data
    end

    # Refresh a listing from Booking.com
    # Re-read this listing&#39;s Booking.com property from Booking.com and update your stored copy, then report what was refreshed and when — the Booking.com counterpart of &#x60;POST /v1/listings/{id}/pull/airbnb&#x60; and &#x60;/pull/vrbo&#x60;. Use it after the host changed something on Booking.com, or after a publish, to see what Booking.com kept.  **Official Booking.com connection only.** The property is read through Booking.com&#39;s official APIs. A property connected through the Booking.com Extranet login answers &#x60;422 not_available_on_extranet&#x60;.  **What it refreshes:** the property details (property type, rooms, capacity, check-in and check-out times), descriptions, photos, rooms and beds, and policies (children, smoking, pets, damage deposit). After it returns, those values are what &#x60;GET /v1/listings/{id}?include&#x3D;content,details&#x60; serves. Booking.com facilities are kept on the Booking.com copy only (&#x60;GET /v1/channels/booking/content?type&#x3D;facilities&#x60;). A read never changes the property on Booking.com.  **What it does NOT refresh:** the calendar (rates and availability), reservations, messages, reviews or payouts. Those arrive through the channel&#39;s own sync.  **Which property:** a listing mapped under several Booking.com properties needs &#x60;hotelId&#x60; (body) or &#x60;?hotel_id&#x3D;&#x60;; without it the call answers &#x60;409 ambiguous_booking_mapping&#x60; with the ids to choose from.  **Runs synchronously** — the response is the result, not a job id. Expect around 30 seconds.  &#x60;refreshedFromChannel: false&#x60; means Booking.com did not answer this time and your stored copy was used; &#x60;refreshError&#x60; gives the reason.  **One pull per listing per 15 minutes.** A second call inside the window returns &#x60;429 rate_limit_exceeded&#x60; with &#x60;Retry-After&#x60; and &#x60;nextPullAvailableAt&#x60;, and makes no Booking.com calls.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [Integer] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id The Booking.com property to pull from, when the listing is mapped under several. Same as &#x60;hotelId&#x60; in the body.
    # @option opts [PullListingFromBookingRequest] :pull_listing_from_booking_request 
    # @return [Array<(PullListingFromBooking200Response, Integer, Hash)>] PullListingFromBooking200Response data, response status code and response headers
    def pull_listing_from_booking_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.pull_listing_from_booking ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.pull_listing_from_booking"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pull/booking'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'pull_listing_from_booking_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'PullListingFromBooking200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.pull_listing_from_booking",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#pull_listing_from_booking\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Refresh a listing from Vrbo
    # Re-read every content section of the listing's Vrbo listing from Vrbo and keep it as Repull's copy, then report what was refreshed and when — the counterpart of `POST /v1/listings/{id}/pull/airbnb`. Use it after the host changed something on Vrbo, so the `/v1/channels/vrbo/listings/{id}/…` reads answer with what Vrbo holds now.  **What it refreshes:** descriptions, details, story, additional-info, photos, amenities, rooms, location, house-rules, booking-settings, cancellation, fees, pricing, payment-terms, protection, taxes, permits, checkin-guide, videos. **Not** the calendar, rates per night, bookings, messages, reviews or payouts — those arrive through the channel's own sync.  **Runs synchronously:** about 45 Vrbo calls spaced ~3 s apart per account, **around 2.5 minutes**. A section Vrbo fails to return is listed in `failedSections`; the others are refreshed.  **One pull per listing per 15 minutes**, as on Airbnb: a second call inside the window returns `429 rate_limit_exceeded` with `Retry-After` and `nextPullAvailableAt`, and makes no Vrbo calls.  Works with messaging or full access. Returns `404` when the listing is not linked to Vrbo, and `403 listing_inactive` when the listing is inactive.
    # @param id [String] Repull listing id (numeric string) of a listing linked to Vrbo.
    # @param [Hash] opts the optional parameters
    # @option opts [PullListingFromVrboRequest] :pull_listing_from_vrbo_request 
    # @return [PullListingFromVrbo200Response]
    def pull_listing_from_vrbo(id, opts = {})
      data, _status_code, _headers = pull_listing_from_vrbo_with_http_info(id, opts)
      data
    end

    # Refresh a listing from Vrbo
    # Re-read every content section of the listing&#39;s Vrbo listing from Vrbo and keep it as Repull&#39;s copy, then report what was refreshed and when — the counterpart of &#x60;POST /v1/listings/{id}/pull/airbnb&#x60;. Use it after the host changed something on Vrbo, so the &#x60;/v1/channels/vrbo/listings/{id}/…&#x60; reads answer with what Vrbo holds now.  **What it refreshes:** descriptions, details, story, additional-info, photos, amenities, rooms, location, house-rules, booking-settings, cancellation, fees, pricing, payment-terms, protection, taxes, permits, checkin-guide, videos. **Not** the calendar, rates per night, bookings, messages, reviews or payouts — those arrive through the channel&#39;s own sync.  **Runs synchronously:** about 45 Vrbo calls spaced ~3 s apart per account, **around 2.5 minutes**. A section Vrbo fails to return is listed in &#x60;failedSections&#x60;; the others are refreshed.  **One pull per listing per 15 minutes**, as on Airbnb: a second call inside the window returns &#x60;429 rate_limit_exceeded&#x60; with &#x60;Retry-After&#x60; and &#x60;nextPullAvailableAt&#x60;, and makes no Vrbo calls.  Works with messaging or full access. Returns &#x60;404&#x60; when the listing is not linked to Vrbo, and &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [String] Repull listing id (numeric string) of a listing linked to Vrbo.
    # @param [Hash] opts the optional parameters
    # @option opts [PullListingFromVrboRequest] :pull_listing_from_vrbo_request 
    # @return [Array<(PullListingFromVrbo200Response, Integer, Hash)>] PullListingFromVrbo200Response data, response status code and response headers
    def pull_listing_from_vrbo_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.pull_listing_from_vrbo ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.pull_listing_from_vrbo"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/pull/vrbo'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'pull_listing_from_vrbo_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'PullListingFromVrbo200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.pull_listing_from_vrbo",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#pull_listing_from_vrbo\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set a listing's markup on a channel
    # Set the markup one channel adds to this listing's price. When the value changes, the affected listings' prices are re-sent to that channel straight away (`pricesResent`); nothing else is sent.  A listing's price on a channel is its own nightly price plus the channel's markup: a $200 night with a 35% Airbnb markup is sent to Airbnb as $270. The calendar keeps the listing's own price (`GET /v1/availability/{propertyId}` returns it); the markup is added only when a price is sent to the channel.  - **Airbnb** — one markup per listing. - **Vrbo** — one markup per listing, like Airbnb. Listings on the same Vrbo account each keep their own (one can be -2% and another +5%). Prices reach Vrbo through its calendar queue. - **Booking.com** — one markup per **property**, shared by every listing priced through it (`listingIds` names them).  Returns `404 not_found` for a listing that does not exist or is not in this workspace, and `403 listing_inactive` for an inactive one.  On Booking.com the markup belongs to the property, so setting it reprices every listing on that property (`affectedListingIds`). A listing on more than one property must name one with `hotelId`; without it the request is refused with `409 ambiguous_booking_mapping` listing the candidates, rather than repricing a property it guessed.  On Airbnb and Vrbo the markup belongs to the listing: setting it reprices this listing only (`affectedListingIds`), and other listings on the same Airbnb or Vrbo account keep their own. A listing not linked to Vrbo is `409 listing_not_on_vrbo`.  `markupPercent` is a percentage above -100 and below 100 — `15` for +15%, `-2` for 2% below the listing's price (a $200 night is sent to the channel as $196). A value is kept to a whole percent, so one that rounds to -100 or less (it would send a price of zero or less) or to 100 or more is refused. A value between -1 and 1 other than 0 is refused as a probable fraction, with the number to send instead.  ## Currencies (FX conversion)  A channel reads every price in **its own currency** — Booking.com ignores any currency sent with a price. When the listing's `currency` and a channel's `channelCurrency` differ, no price is sent to that channel unless FX conversion is on for this listing and channel: a price write answers `422 currency_mismatch` for those dates, and availability and restrictions are still sent. Nothing is converted automatically.  Turn it on with `fx`: `{ \"channel\": \"booking\", \"fx\": { \"enabled\": true, \"markupPct\": 2 } }`. Prices are then converted when they are sent, with the day's ECB euro reference rate (cached daily), plus `markupPct` (0-20, default 0) on top; each push reports `currency`, `sourceCurrency`, `fxRate`, `fxRateDate` and `fxMarkupPct`. With no rate for the pair (the ECB publishes about 30 currencies — not, e.g., TND, MAD or UAH), prices are refused with `422 currency_conversion_unavailable`, never sent wrong. `fx` belongs to the listing + channel (on Booking.com too, unlike the markup). Saving it re-sends nothing: send the prices again. `channelCurrency` is `null` where the channel's currency is not known (e.g. Vrbo); those channels are not guarded. See https://repull.dev/docs/currencies.  Send `markupPercent`, `fx`, or both. `fx` alone changes only the FX setting.
    # @param id [String] Repull listing id.
    # @param set_listing_markup_request [SetListingMarkupRequest] 
    # @param [Hash] opts the optional parameters
    # @return [nil]
    def set_listing_markup(id, set_listing_markup_request, opts = {})
      set_listing_markup_with_http_info(id, set_listing_markup_request, opts)
      nil
    end

    # Set a listing&#39;s markup on a channel
    # Set the markup one channel adds to this listing&#39;s price. When the value changes, the affected listings&#39; prices are re-sent to that channel straight away (&#x60;pricesResent&#x60;); nothing else is sent.  A listing&#39;s price on a channel is its own nightly price plus the channel&#39;s markup: a $200 night with a 35% Airbnb markup is sent to Airbnb as $270. The calendar keeps the listing&#39;s own price (&#x60;GET /v1/availability/{propertyId}&#x60; returns it); the markup is added only when a price is sent to the channel.  - **Airbnb** — one markup per listing. - **Vrbo** — one markup per listing, like Airbnb. Listings on the same Vrbo account each keep their own (one can be -2% and another +5%). Prices reach Vrbo through its calendar queue. - **Booking.com** — one markup per **property**, shared by every listing priced through it (&#x60;listingIds&#x60; names them).  Returns &#x60;404 not_found&#x60; for a listing that does not exist or is not in this workspace, and &#x60;403 listing_inactive&#x60; for an inactive one.  On Booking.com the markup belongs to the property, so setting it reprices every listing on that property (&#x60;affectedListingIds&#x60;). A listing on more than one property must name one with &#x60;hotelId&#x60;; without it the request is refused with &#x60;409 ambiguous_booking_mapping&#x60; listing the candidates, rather than repricing a property it guessed.  On Airbnb and Vrbo the markup belongs to the listing: setting it reprices this listing only (&#x60;affectedListingIds&#x60;), and other listings on the same Airbnb or Vrbo account keep their own. A listing not linked to Vrbo is &#x60;409 listing_not_on_vrbo&#x60;.  &#x60;markupPercent&#x60; is a percentage above -100 and below 100 — &#x60;15&#x60; for +15%, &#x60;-2&#x60; for 2% below the listing&#39;s price (a $200 night is sent to the channel as $196). A value is kept to a whole percent, so one that rounds to -100 or less (it would send a price of zero or less) or to 100 or more is refused. A value between -1 and 1 other than 0 is refused as a probable fraction, with the number to send instead.  ## Currencies (FX conversion)  A channel reads every price in **its own currency** — Booking.com ignores any currency sent with a price. When the listing&#39;s &#x60;currency&#x60; and a channel&#39;s &#x60;channelCurrency&#x60; differ, no price is sent to that channel unless FX conversion is on for this listing and channel: a price write answers &#x60;422 currency_mismatch&#x60; for those dates, and availability and restrictions are still sent. Nothing is converted automatically.  Turn it on with &#x60;fx&#x60;: &#x60;{ \&quot;channel\&quot;: \&quot;booking\&quot;, \&quot;fx\&quot;: { \&quot;enabled\&quot;: true, \&quot;markupPct\&quot;: 2 } }&#x60;. Prices are then converted when they are sent, with the day&#39;s ECB euro reference rate (cached daily), plus &#x60;markupPct&#x60; (0-20, default 0) on top; each push reports &#x60;currency&#x60;, &#x60;sourceCurrency&#x60;, &#x60;fxRate&#x60;, &#x60;fxRateDate&#x60; and &#x60;fxMarkupPct&#x60;. With no rate for the pair (the ECB publishes about 30 currencies — not, e.g., TND, MAD or UAH), prices are refused with &#x60;422 currency_conversion_unavailable&#x60;, never sent wrong. &#x60;fx&#x60; belongs to the listing + channel (on Booking.com too, unlike the markup). Saving it re-sends nothing: send the prices again. &#x60;channelCurrency&#x60; is &#x60;null&#x60; where the channel&#39;s currency is not known (e.g. Vrbo); those channels are not guarded. See https://repull.dev/docs/currencies.  Send &#x60;markupPercent&#x60;, &#x60;fx&#x60;, or both. &#x60;fx&#x60; alone changes only the FX setting.
    # @param id [String] Repull listing id.
    # @param set_listing_markup_request [SetListingMarkupRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(nil, Integer, Hash)>] nil, response status code and response headers
    def set_listing_markup_with_http_info(id, set_listing_markup_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.set_listing_markup ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.set_listing_markup"
      end
      # verify the required parameter 'set_listing_markup_request' is set
      if @api_client.config.client_side_validation && set_listing_markup_request.nil?
        fail ArgumentError, "Missing the required parameter 'set_listing_markup_request' when calling ListingsApi.set_listing_markup"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/markups'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(set_listing_markup_request)

      # return_type
      return_type = opts[:debug_return_type]

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.set_listing_markup",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#set_listing_markup\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Activate or deactivate listings in bulk
    # Sets up to 500 listings active or inactive in one call. Send `{ \"listingIds\": [\"12345\", \"98701\"], \"active\": false }` to deactivate them, or `\"active\": true` to activate them.  An inactive listing is not counted toward your plan's listing limit or billed. It is NOT deleted and nothing is pushed to the upstream channel (Airbnb / Booking.com / your PMS) — its data is kept, and activating it imports anything it is missing, including its calendar. Until then it cannot be read, changed, or receive webhooks.  **Activating opens the listing's Booking.com property.** Repull opens a Booking.com property automatically only while every listing mapped to it is active. Keep a listing that is not ready inactive and its property is never opened; activate it and Repull opens the property, provided Booking.com's own readiness check passes. `bookingProperties` in the response says, per property, whether it was opened or what Booking.com said is missing. Sending `active: true` again for a listing that is already active retries the open. Deactivating never closes a property that is already open — use the `close` action on `POST /v1/channels/booking/properties/{id}`.  **All or nothing.** Nothing changes unless the whole request can be applied: - If any id is not one of your listings, the call returns `404` naming those ids. - If activating would take you over your plan's listing limit, the call returns `402 listings_limit_exceeded`. Only listings that are currently inactive count toward the new total, so re-sending ids that are already active never trips the limit.  Deactivating is always allowed, including when your account is already over its limit — it is how you get back under it.  **Idempotent.** Ids already in the requested state are returned in `unchanged`; ids this call changed are returned in `updated`.  For a single listing, `PATCH /v1/listings/{id}` does the same.
    # @param listing_status_batch_request [ListingStatusBatchRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ListingStatusBatchResponse]
    def set_listings_status(listing_status_batch_request, opts = {})
      data, _status_code, _headers = set_listings_status_with_http_info(listing_status_batch_request, opts)
      data
    end

    # Activate or deactivate listings in bulk
    # Sets up to 500 listings active or inactive in one call. Send &#x60;{ \&quot;listingIds\&quot;: [\&quot;12345\&quot;, \&quot;98701\&quot;], \&quot;active\&quot;: false }&#x60; to deactivate them, or &#x60;\&quot;active\&quot;: true&#x60; to activate them.  An inactive listing is not counted toward your plan&#39;s listing limit or billed. It is NOT deleted and nothing is pushed to the upstream channel (Airbnb / Booking.com / your PMS) — its data is kept, and activating it imports anything it is missing, including its calendar. Until then it cannot be read, changed, or receive webhooks.  **Activating opens the listing&#39;s Booking.com property.** Repull opens a Booking.com property automatically only while every listing mapped to it is active. Keep a listing that is not ready inactive and its property is never opened; activate it and Repull opens the property, provided Booking.com&#39;s own readiness check passes. &#x60;bookingProperties&#x60; in the response says, per property, whether it was opened or what Booking.com said is missing. Sending &#x60;active: true&#x60; again for a listing that is already active retries the open. Deactivating never closes a property that is already open — use the &#x60;close&#x60; action on &#x60;POST /v1/channels/booking/properties/{id}&#x60;.  **All or nothing.** Nothing changes unless the whole request can be applied: - If any id is not one of your listings, the call returns &#x60;404&#x60; naming those ids. - If activating would take you over your plan&#39;s listing limit, the call returns &#x60;402 listings_limit_exceeded&#x60;. Only listings that are currently inactive count toward the new total, so re-sending ids that are already active never trips the limit.  Deactivating is always allowed, including when your account is already over its limit — it is how you get back under it.  **Idempotent.** Ids already in the requested state are returned in &#x60;unchanged&#x60;; ids this call changed are returned in &#x60;updated&#x60;.  For a single listing, &#x60;PATCH /v1/listings/{id}&#x60; does the same.
    # @param listing_status_batch_request [ListingStatusBatchRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingStatusBatchResponse, Integer, Hash)>] ListingStatusBatchResponse data, response status code and response headers
    def set_listings_status_with_http_info(listing_status_batch_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.set_listings_status ...'
      end
      # verify the required parameter 'listing_status_batch_request' is set
      if @api_client.config.client_side_validation && listing_status_batch_request.nil?
        fail ArgumentError, "Missing the required parameter 'listing_status_batch_request' when calling ListingsApi.set_listings_status"
      end
      # resource path
      local_var_path = '/v1/listings/status'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(listing_status_batch_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ListingStatusBatchResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.set_listings_status",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#set_listings_status\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Take a listing off the market
    # Stop this listing being sold, on every channel it is connected to, in one call.  What that means differs per channel and you do not have to know which is which. On **Airbnb** the live listing is deactivated with a valid deactivation reason and then READ BACK — Airbnb accepts some deactivations and leaves the listing up, so \"we sent the request\" is never reported as success. On **Booking.com** there is no unlist at all; the equivalent is closing the room's availability across the whole forward window, which is what happens. On **VRBO** each mapped unit is hidden (VRBO's own \"Hide listing\") and read back — a hidden unit is out of VRBO search and cannot be booked; its item carries the VRBO listing number as `platformId`.  **This is not the same as deactivating the listing in Repull.** The two get confused because both sound like removal, and they have opposite consequences:  | | Take offline (this endpoint) | Deactivate in Repull (`PATCH /v1/listings/{id}` `{\"active\": false}`) | |---|---|---| | The guest-facing listing | **Stops taking bookings** | Stays live and keeps taking bookings | | Billing and plan limits | Unchanged | No longer billed, no longer counts toward the cap | | API access to the listing | Unchanged — you can still read and write it | `403 listing_inactive` until reactivated | | Reverse it with | `POST /v1/listings/{id}/online` | `PATCH /v1/listings/{id}` `{\"active\": true}` | | Data kept | Yes | Yes; activating imports anything missing, including the calendar |  Neither one deletes anything, on either side.  **The answer is per channel item.** A listing can sit on several Airbnb connections and a Booking.com property at once; they fail independently and a partial result is the ordinary outcome, so every item reports its own `state`, `code` and `message` and there is no top-level success flag to mislead you. Nothing is rolled back — re-send the same request to retry the items that did not land.  **Booking.com ambiguity is reported, not fanned out.** A listing mapped to more than one active Booking.com property comes back with that item refused (`ambiguous_booking_mapping`) while the Airbnb items still run: closing the wrong property's availability takes real inventory off sale, and taking a listing off Airbnb is not less urgent because its Booking.com mapping is untidy. Name the property with `hotelId` and send it again.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;; the body wins when both are sent.
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [ListingMarketStateRequest] :listing_market_state_request 
    # @return [ListingMarketStateResponse]
    def take_listing_offline(id, opts = {})
      data, _status_code, _headers = take_listing_offline_with_http_info(id, opts)
      data
    end

    # Take a listing off the market
    # Stop this listing being sold, on every channel it is connected to, in one call.  What that means differs per channel and you do not have to know which is which. On **Airbnb** the live listing is deactivated with a valid deactivation reason and then READ BACK — Airbnb accepts some deactivations and leaves the listing up, so \&quot;we sent the request\&quot; is never reported as success. On **Booking.com** there is no unlist at all; the equivalent is closing the room&#39;s availability across the whole forward window, which is what happens. On **VRBO** each mapped unit is hidden (VRBO&#39;s own \&quot;Hide listing\&quot;) and read back — a hidden unit is out of VRBO search and cannot be booked; its item carries the VRBO listing number as &#x60;platformId&#x60;.  **This is not the same as deactivating the listing in Repull.** The two get confused because both sound like removal, and they have opposite consequences:  | | Take offline (this endpoint) | Deactivate in Repull (&#x60;PATCH /v1/listings/{id}&#x60; &#x60;{\&quot;active\&quot;: false}&#x60;) | |---|---|---| | The guest-facing listing | **Stops taking bookings** | Stays live and keeps taking bookings | | Billing and plan limits | Unchanged | No longer billed, no longer counts toward the cap | | API access to the listing | Unchanged — you can still read and write it | &#x60;403 listing_inactive&#x60; until reactivated | | Reverse it with | &#x60;POST /v1/listings/{id}/online&#x60; | &#x60;PATCH /v1/listings/{id}&#x60; &#x60;{\&quot;active\&quot;: true}&#x60; | | Data kept | Yes | Yes; activating imports anything missing, including the calendar |  Neither one deletes anything, on either side.  **The answer is per channel item.** A listing can sit on several Airbnb connections and a Booking.com property at once; they fail independently and a partial result is the ordinary outcome, so every item reports its own &#x60;state&#x60;, &#x60;code&#x60; and &#x60;message&#x60; and there is no top-level success flag to mislead you. Nothing is rolled back — re-send the same request to retry the items that did not land.  **Booking.com ambiguity is reported, not fanned out.** A listing mapped to more than one active Booking.com property comes back with that item refused (&#x60;ambiguous_booking_mapping&#x60;) while the Airbnb items still run: closing the wrong property&#39;s availability takes real inventory off sale, and taking a listing off Airbnb is not less urgent because its Booking.com mapping is untidy. Name the property with &#x60;hotelId&#x60; and send it again.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;; the body wins when both are sent.
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [ListingMarketStateRequest] :listing_market_state_request 
    # @return [Array<(ListingMarketStateResponse, Integer, Hash)>] ListingMarketStateResponse data, response status code and response headers
    def take_listing_offline_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.take_listing_offline ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.take_listing_offline"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ListingsApi.take_listing_offline, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/listings/{id}/offline'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      # HTTP header 'Content-Type'
      content_type = @api_client.select_header_content_type(['application/json'])
      if !content_type.nil?
          header_params['Content-Type'] = content_type
      end
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'listing_market_state_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ListingMarketStateResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.take_listing_offline",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#take_listing_offline\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Put a listing back on the market
    # Put this listing back on sale, on every channel it is connected to. The counterpart of `POST /v1/listings/{id}/offline`, which documents the per-item response and the difference between this and deactivating a listing in Repull.  **It does not push content.** On **Airbnb** it re-enables sync and makes the listing available again; anything that changed while the listing was down is still unpublished, so follow with `POST /v1/listings/{id}/publish/airbnb` if the content moved. On **Booking.com** it re-syncs the true calendar rather than opening everything: dates that are genuinely blocked — a reservation, an owner stay — stay blocked, and only the closure `offline` wrote lifts. On **VRBO** each hidden unit is reactivated (VRBO's own \"Reactivate\") and read back; VRBO can refuse a reactivation (e.g. while it is verifying the property), which comes back as that item's `message`. The two directions are not mirror images, and that is deliberate.  **One asymmetry worth planning for.** Taking a listing down passes no billing gate; putting it back up goes through the channel-publish gate. So on a workspace whose subscription has lapsed, `offline` still works and this endpoint answers `402 payment_required` — a listing can be left off the market until billing is sorted out. That refusal is reported as a billing refusal with the action that fixes it, never as a channel error: retrying, or reconnecting the channel, does nothing for it.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;; the body wins when both are sent.
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [ListingMarketStateRequest] :listing_market_state_request 
    # @return [ListingMarketStateResponse]
    def take_listing_online(id, opts = {})
      data, _status_code, _headers = take_listing_online_with_http_info(id, opts)
      data
    end

    # Put a listing back on the market
    # Put this listing back on sale, on every channel it is connected to. The counterpart of &#x60;POST /v1/listings/{id}/offline&#x60;, which documents the per-item response and the difference between this and deactivating a listing in Repull.  **It does not push content.** On **Airbnb** it re-enables sync and makes the listing available again; anything that changed while the listing was down is still unpublished, so follow with &#x60;POST /v1/listings/{id}/publish/airbnb&#x60; if the content moved. On **Booking.com** it re-syncs the true calendar rather than opening everything: dates that are genuinely blocked — a reservation, an owner stay — stay blocked, and only the closure &#x60;offline&#x60; wrote lifts. On **VRBO** each hidden unit is reactivated (VRBO&#39;s own \&quot;Reactivate\&quot;) and read back; VRBO can refuse a reactivation (e.g. while it is verifying the property), which comes back as that item&#39;s &#x60;message&#x60;. The two directions are not mirror images, and that is deliberate.  **One asymmetry worth planning for.** Taking a listing down passes no billing gate; putting it back up goes through the channel-publish gate. So on a workspace whose subscription has lapsed, &#x60;offline&#x60; still works and this endpoint answers &#x60;402 payment_required&#x60; — a listing can be left off the market until billing is sorted out. That refusal is reported as a billing refusal with the action that fixes it, never as a channel error: retrying, or reconnecting the channel, does nothing for it.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Repull listing id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :hotel_id Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;; the body wins when both are sent.
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [ListingMarketStateRequest] :listing_market_state_request 
    # @return [Array<(ListingMarketStateResponse, Integer, Hash)>] ListingMarketStateResponse data, response status code and response headers
    def take_listing_online_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.take_listing_online ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.take_listing_online"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ListingsApi.take_listing_online, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/listings/{id}/online'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      # HTTP header 'Content-Type'
      content_type = @api_client.select_header_content_type(['application/json'])
      if !content_type.nil?
          header_params['Content-Type'] = content_type
      end
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'listing_market_state_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ListingMarketStateResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.take_listing_online",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#take_listing_online\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Deactivate or reactivate a listing, or set its units (Airbnb multi-unit)
    # Toggle a listing's active state. Send `{ \"active\": false }` to **deactivate** (exclude the listing from Repull) or `{ \"active\": true }` to **reactivate** it.  \"Deactivate\" keeps the listing row — it is NOT a hard delete, and it NEVER touches the upstream channel (Airbnb / Hospitable / Booking.com). Repull only mutates its own copy of the inventory. Activating opens the listing's Booking.com property if Booking.com still has it in a build stage and its check passes; `bookingProperties` in the response says what happened. Deactivating is the self-serve way to get back under the plan-listings cap without paying.  Reactivation respects the plan-listings cap: if activating this listing would push you over the cap for your tier, the call returns `402 listings_limit_exceeded` and the listing stays inactive. Deactivate another listing or upgrade first.  Idempotent: setting a listing to the state it's already in returns 200.  To change many listings at once, all or nothing, use `POST /v1/listings/status`.  **Airbnb multi-unit (`unitCount`).** Send `{ \"unitCount\": N }` (2 or more) to make an Airbnb listing sell N identical units, in step with every other channel. The listing must be linked to Airbnb through a Full access connection and must not be an Airbnb `house`. Repull sets the total on Airbnb, tags the listing with the Repull hotel id, and in the same step pushes the recount of the whole calendar window to every channel in one batch, so nights holding reservations never reopen. From then on every booking, change or cancellation sends the units left to Airbnb (`available_count`) and Booking.com; channels without unit counts (Vrbo) stay open while at least 1 unit is left. Airbnb's and Booking.com's own counts never turn this on. `capabilities.inventory.unitsToSell` on `GET /v1/listings/{id}` reports the result. Refusals change nothing: `422 airbnb_rejected` (Airbnb `house`, or Airbnb refused the total), `409 managed_by_pms`, `403 listing_not_api_connected` (Read only or Messaging & reviews connection), `409 invalid_state` (units from another source), `403 forbidden` (not open to the workspace yet).
    # @param id [Integer] Repull listing id
    # @param listing_active_request [ListingActiveRequest] 
    # @param [Hash] opts the optional parameters
    # @return [ListingActiveResponse]
    def update_listing_active(id, listing_active_request, opts = {})
      data, _status_code, _headers = update_listing_active_with_http_info(id, listing_active_request, opts)
      data
    end

    # Deactivate or reactivate a listing, or set its units (Airbnb multi-unit)
    # Toggle a listing&#39;s active state. Send &#x60;{ \&quot;active\&quot;: false }&#x60; to **deactivate** (exclude the listing from Repull) or &#x60;{ \&quot;active\&quot;: true }&#x60; to **reactivate** it.  \&quot;Deactivate\&quot; keeps the listing row — it is NOT a hard delete, and it NEVER touches the upstream channel (Airbnb / Hospitable / Booking.com). Repull only mutates its own copy of the inventory. Activating opens the listing&#39;s Booking.com property if Booking.com still has it in a build stage and its check passes; &#x60;bookingProperties&#x60; in the response says what happened. Deactivating is the self-serve way to get back under the plan-listings cap without paying.  Reactivation respects the plan-listings cap: if activating this listing would push you over the cap for your tier, the call returns &#x60;402 listings_limit_exceeded&#x60; and the listing stays inactive. Deactivate another listing or upgrade first.  Idempotent: setting a listing to the state it&#39;s already in returns 200.  To change many listings at once, all or nothing, use &#x60;POST /v1/listings/status&#x60;.  **Airbnb multi-unit (&#x60;unitCount&#x60;).** Send &#x60;{ \&quot;unitCount\&quot;: N }&#x60; (2 or more) to make an Airbnb listing sell N identical units, in step with every other channel. The listing must be linked to Airbnb through a Full access connection and must not be an Airbnb &#x60;house&#x60;. Repull sets the total on Airbnb, tags the listing with the Repull hotel id, and in the same step pushes the recount of the whole calendar window to every channel in one batch, so nights holding reservations never reopen. From then on every booking, change or cancellation sends the units left to Airbnb (&#x60;available_count&#x60;) and Booking.com; channels without unit counts (Vrbo) stay open while at least 1 unit is left. Airbnb&#39;s and Booking.com&#39;s own counts never turn this on. &#x60;capabilities.inventory.unitsToSell&#x60; on &#x60;GET /v1/listings/{id}&#x60; reports the result. Refusals change nothing: &#x60;422 airbnb_rejected&#x60; (Airbnb &#x60;house&#x60;, or Airbnb refused the total), &#x60;409 managed_by_pms&#x60;, &#x60;403 listing_not_api_connected&#x60; (Read only or Messaging &amp; reviews connection), &#x60;409 invalid_state&#x60; (units from another source), &#x60;403 forbidden&#x60; (not open to the workspace yet).
    # @param id [Integer] Repull listing id
    # @param listing_active_request [ListingActiveRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(ListingActiveResponse, Integer, Hash)>] ListingActiveResponse data, response status code and response headers
    def update_listing_active_with_http_info(id, listing_active_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.update_listing_active ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.update_listing_active"
      end
      # verify the required parameter 'listing_active_request' is set
      if @api_client.config.client_side_validation && listing_active_request.nil?
        fail ArgumentError, "Missing the required parameter 'listing_active_request' when calling ListingsApi.update_listing_active"
      end
      # resource path
      local_var_path = '/v1/listings/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(listing_active_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ListingActiveResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.update_listing_active",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#update_listing_active\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update a listing's calendar settings
    # Changes the listing's calendar settings on Airbnb. Airbnb replaces the whole rules document on every change, so what you send is merged onto what Airbnb holds now — sending only `defaultMinNights` leaves the booking window, advance notice and the rest as they are. The answer is the settings Airbnb holds after the change, read back from Airbnb. Replaces `PUT /v1/channels/airbnb/listings/{id}/availability` with `type: \"rules\"`.  A listing that is not on Airbnb returns `422 channel_not_supported`; a listing Airbnb does not let Repull write (API sync not switched on for it) returns `403 listing_not_api_connected`. Airbnb's refusals come back with Airbnb's reason.
    # @param id [Integer] Repull listing id.
    # @param update_listing_calendar_settings_request [UpdateListingCalendarSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateListingCalendarSettings200Response]
    def update_listing_calendar_settings(id, update_listing_calendar_settings_request, opts = {})
      data, _status_code, _headers = update_listing_calendar_settings_with_http_info(id, update_listing_calendar_settings_request, opts)
      data
    end

    # Update a listing&#39;s calendar settings
    # Changes the listing&#39;s calendar settings on Airbnb. Airbnb replaces the whole rules document on every change, so what you send is merged onto what Airbnb holds now — sending only &#x60;defaultMinNights&#x60; leaves the booking window, advance notice and the rest as they are. The answer is the settings Airbnb holds after the change, read back from Airbnb. Replaces &#x60;PUT /v1/channels/airbnb/listings/{id}/availability&#x60; with &#x60;type: \&quot;rules\&quot;&#x60;.  A listing that is not on Airbnb returns &#x60;422 channel_not_supported&#x60;; a listing Airbnb does not let Repull write (API sync not switched on for it) returns &#x60;403 listing_not_api_connected&#x60;. Airbnb&#39;s refusals come back with Airbnb&#39;s reason.
    # @param id [Integer] Repull listing id.
    # @param update_listing_calendar_settings_request [UpdateListingCalendarSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateListingCalendarSettings200Response, Integer, Hash)>] UpdateListingCalendarSettings200Response data, response status code and response headers
    def update_listing_calendar_settings_with_http_info(id, update_listing_calendar_settings_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.update_listing_calendar_settings ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.update_listing_calendar_settings"
      end
      # verify the required parameter 'update_listing_calendar_settings_request' is set
      if @api_client.config.client_side_validation && update_listing_calendar_settings_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_listing_calendar_settings_request' when calling ListingsApi.update_listing_calendar_settings"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/calendar-settings'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_listing_calendar_settings_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateListingCalendarSettings200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.update_listing_calendar_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#update_listing_calendar_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update canonical listing content
    # Write your PMS's canonical listing content — title, description, amenities, address, occupancy, and policies — into a Repull listing, making it the source of truth. This is the flagship \"the PMS owns listing content, Repull distributes it\" enabler.  **Listings managed in a connected PMS** (Guesty, Hostaway, …): the PMS owns their content, so title, descriptions, check-in/out times, capacity, amenities, house rules, address and added photos are written to the PMS first; Repull keeps only what it accepted (refused sections are in `deferred`, its per-section outcome in `pms`). A section that PMS cannot write returns `422 pms_write_unsupported` naming it when nothing was applied (or is listed in `deferred` when other sections were); `GET /v1/listings/{id}` → `capabilities.pms.listings` says which sections it takes. A PMS whose connector writes no listing content at all (Mews, Cloudbeds, Lodgify, …) keeps today's behaviour: the content is written to Repull only. Send photos with `photosMode: \"append\"` — replacing a PMS listing's photo set needs the PMS's own photo ids. A revoked PMS connection is `403 connection_reauth_required`.  **Partial update:** every field is optional. Only the fields you send are written; absent fields are left untouched. `amenities` is a FULL replacement of the amenity set (omit to leave untouched, send `[]` to clear).  **Everything a publish sends is settable here:** besides title, descriptions, amenities, address, occupancy, rooms, rates and policies, that includes the other description sections (`space`, `guestAccess`, `interactionWithGuests`, `neighborhoodOverview`, `transit`, `notes`), WiFi, house manual and directions (`details`), floor area, year built and floors (`details`), max stay, booking window, preparation time and advance notice (`stayRules`), pet fee and damage deposit (`policies`), last-minute and early-bird discounts (`pricing`), the check-in guide (`checkinGuide`), permit numbers (`permits`) and whether the listing's fees are copied to Booking.com (`policies.booking.copyFees`). A wrong value is refused with `422 invalid_params` naming the field, and nothing is written.  **Multilingual:** send `locale` to say which language this copy is in (`it`, `pt-BR`, …). Canonical content is stored per locale, so each language keeps its own row instead of overwriting the English one. Omit it for English.  **Local write only — NOT a channel publish.** This mutates Repull's own copy of the content. It does NOT push to Airbnb, Booking.com or Vrbo; it marks the channels dirty so a later publish knows what changed. Distribution stays a separate explicit step: `POST /v1/listings/{id}/publish/airbnb`, `/publish/booking` or `/publish/vrbo` (each creates the listing on the channel, or updates the one already there). To change one channel only, use its own endpoints (`/v1/channels/airbnb/listings/{id}/…`, `/v1/channels/vrbo/listings/{id}/…`).  **Photos:** `photos` is a list of hosted image URLs (or structured refs) saved to the listing in order: a full replacement by default, or added after the existing ones with `photosMode: \"append\"`. A publish sends them to the channels. An array with no valid http(s) URL is reported in `deferred` and the existing photos are left alone. A photo ref can put the photo in one of the listing's rooms (`roomId`, a `rooms[].id`) and tag it (`tags`, channel-neutral: `exterior`, `bedroom`, `view`, …); a publish maps both to each channel — the Airbnb photo tour, Booking.com photo tags, Expedia property vs room type — and lists what a channel cannot take in its `warnings`. See https://repull.dev/docs/create-a-listing#photo-rooms-tags.  Cross-tenant access (a listing that belongs to a different workspace) returns 404 — never 403. This endpoint is served even when the account is over the plan-listings cap, since editing content on a listing you already own never grows the portfolio.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  **Airbnb properties.** For a listing Airbnb has grouped into a property (`airbnbPropertyId`), `appliedTo.property` names the changed sections Airbnb holds at the property level (`address`, `checkInOut`, `policies`): on Airbnb they are the same for every room of the property. `property` is `[]` for any other listing.
    # @param id [Integer] Repull listing id
    # @param listing_content_update_request [ListingContentUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [ListingContentUpdateResponse]
    def update_listing_content(id, listing_content_update_request, opts = {})
      data, _status_code, _headers = update_listing_content_with_http_info(id, listing_content_update_request, opts)
      data
    end

    # Update canonical listing content
    # Write your PMS&#39;s canonical listing content — title, description, amenities, address, occupancy, and policies — into a Repull listing, making it the source of truth. This is the flagship \&quot;the PMS owns listing content, Repull distributes it\&quot; enabler.  **Listings managed in a connected PMS** (Guesty, Hostaway, …): the PMS owns their content, so title, descriptions, check-in/out times, capacity, amenities, house rules, address and added photos are written to the PMS first; Repull keeps only what it accepted (refused sections are in &#x60;deferred&#x60;, its per-section outcome in &#x60;pms&#x60;). A section that PMS cannot write returns &#x60;422 pms_write_unsupported&#x60; naming it when nothing was applied (or is listed in &#x60;deferred&#x60; when other sections were); &#x60;GET /v1/listings/{id}&#x60; → &#x60;capabilities.pms.listings&#x60; says which sections it takes. A PMS whose connector writes no listing content at all (Mews, Cloudbeds, Lodgify, …) keeps today&#39;s behaviour: the content is written to Repull only. Send photos with &#x60;photosMode: \&quot;append\&quot;&#x60; — replacing a PMS listing&#39;s photo set needs the PMS&#39;s own photo ids. A revoked PMS connection is &#x60;403 connection_reauth_required&#x60;.  **Partial update:** every field is optional. Only the fields you send are written; absent fields are left untouched. &#x60;amenities&#x60; is a FULL replacement of the amenity set (omit to leave untouched, send &#x60;[]&#x60; to clear).  **Everything a publish sends is settable here:** besides title, descriptions, amenities, address, occupancy, rooms, rates and policies, that includes the other description sections (&#x60;space&#x60;, &#x60;guestAccess&#x60;, &#x60;interactionWithGuests&#x60;, &#x60;neighborhoodOverview&#x60;, &#x60;transit&#x60;, &#x60;notes&#x60;), WiFi, house manual and directions (&#x60;details&#x60;), floor area, year built and floors (&#x60;details&#x60;), max stay, booking window, preparation time and advance notice (&#x60;stayRules&#x60;), pet fee and damage deposit (&#x60;policies&#x60;), last-minute and early-bird discounts (&#x60;pricing&#x60;), the check-in guide (&#x60;checkinGuide&#x60;), permit numbers (&#x60;permits&#x60;) and whether the listing&#39;s fees are copied to Booking.com (&#x60;policies.booking.copyFees&#x60;). A wrong value is refused with &#x60;422 invalid_params&#x60; naming the field, and nothing is written.  **Multilingual:** send &#x60;locale&#x60; to say which language this copy is in (&#x60;it&#x60;, &#x60;pt-BR&#x60;, …). Canonical content is stored per locale, so each language keeps its own row instead of overwriting the English one. Omit it for English.  **Local write only — NOT a channel publish.** This mutates Repull&#39;s own copy of the content. It does NOT push to Airbnb, Booking.com or Vrbo; it marks the channels dirty so a later publish knows what changed. Distribution stays a separate explicit step: &#x60;POST /v1/listings/{id}/publish/airbnb&#x60;, &#x60;/publish/booking&#x60; or &#x60;/publish/vrbo&#x60; (each creates the listing on the channel, or updates the one already there). To change one channel only, use its own endpoints (&#x60;/v1/channels/airbnb/listings/{id}/…&#x60;, &#x60;/v1/channels/vrbo/listings/{id}/…&#x60;).  **Photos:** &#x60;photos&#x60; is a list of hosted image URLs (or structured refs) saved to the listing in order: a full replacement by default, or added after the existing ones with &#x60;photosMode: \&quot;append\&quot;&#x60;. A publish sends them to the channels. An array with no valid http(s) URL is reported in &#x60;deferred&#x60; and the existing photos are left alone. A photo ref can put the photo in one of the listing&#39;s rooms (&#x60;roomId&#x60;, a &#x60;rooms[].id&#x60;) and tag it (&#x60;tags&#x60;, channel-neutral: &#x60;exterior&#x60;, &#x60;bedroom&#x60;, &#x60;view&#x60;, …); a publish maps both to each channel — the Airbnb photo tour, Booking.com photo tags, Expedia property vs room type — and lists what a channel cannot take in its &#x60;warnings&#x60;. See https://repull.dev/docs/create-a-listing#photo-rooms-tags.  Cross-tenant access (a listing that belongs to a different workspace) returns 404 — never 403. This endpoint is served even when the account is over the plan-listings cap, since editing content on a listing you already own never grows the portfolio.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  **Airbnb properties.** For a listing Airbnb has grouped into a property (&#x60;airbnbPropertyId&#x60;), &#x60;appliedTo.property&#x60; names the changed sections Airbnb holds at the property level (&#x60;address&#x60;, &#x60;checkInOut&#x60;, &#x60;policies&#x60;): on Airbnb they are the same for every room of the property. &#x60;property&#x60; is &#x60;[]&#x60; for any other listing.
    # @param id [Integer] Repull listing id
    # @param listing_content_update_request [ListingContentUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(ListingContentUpdateResponse, Integer, Hash)>] ListingContentUpdateResponse data, response status code and response headers
    def update_listing_content_with_http_info(id, listing_content_update_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.update_listing_content ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.update_listing_content"
      end
      # verify the required parameter 'listing_content_update_request' is set
      if @api_client.config.client_side_validation && listing_content_update_request.nil?
        fail ArgumentError, "Missing the required parameter 'listing_content_update_request' when calling ListingsApi.update_listing_content"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ListingsApi.update_listing_content, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/listings/{id}/content'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(listing_content_update_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ListingContentUpdateResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.update_listing_content",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#update_listing_content\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update a listing's booking settings
    # Change any of a listing's booking settings on its channels **without publishing the listing**: nothing else is sent — no title, description, photos, amenities, rooms or rate plans.  **Unified, with per-channel overrides.** A top-level setting goes to every connected channel that has it. `channels.<channel>.<setting>` sets it for one channel and wins over the top-level value there. Example: `{\"advanceNotice\": {\"hours\": 48}, \"channels\": {\"booking\": {\"advanceNotice\": {\"hours\": 24}}}}` gives Airbnb 48 hours and Booking.com 24.  **Each channel gets only what you sent, right away, through its own narrow call:** - **Booking.com** — `advanceNotice` is the minimum advance reservation and `bookingWindow` the maximum. They are saved as the listing's Booking.com values (the same ones `PUT /v1/listings/{id}/content` sets with `policies.booking.advanceBooking`) and pushed to every Booking.com room the listing is sold under, night by night, each night keeping its own open or closed status. `null` in `channels.booking` removes the Booking.com value so the channel follows the listing again. - **Airbnb** — Instant Book and check-in/out go to Airbnb's booking settings; advance notice, preparation time and booking window to its stay rules, merged onto what Airbnb holds so the other rules (minimum and maximum nights) are kept. Same write as `PUT /v1/channels/airbnb/listings/{id}/booking-settings`. - **Expedia** — `checkIn` and `checkOut` go to Partner Central as the property's check-in and check-out times (hours of the day; `FLEXIBLE` is refused). They are the property's: every listing mapped to a unit of it shares them, and `detail` names the property, the room type and `unitListingIds`. The write waits up to 2 minutes for Partner Central; when it is still working the fields are rejected with `expedia_pending` and `detail.jobId` to poll (`GET /v1/channels/expedia/jobs/{jobId}`). Expedia keeps the booking window and advance notice on each rate plan (`advanceBooking` on `PATCH /v1/listings/{id}/rate-plans/{ratePlanId}`), so `advanceNotice`, `bookingWindow`, `instantBook` and `preparationTime` are rejected for Expedia with where to change them. - **Same-day booking cut-off** (`sameDayCutoff`, e.g. `{\"sameDayCutoff\": {\"time\": \"20:00\"}}` — no same-day bookings after 8 PM): Expedia gets Partner Central's same-day booking cut-off (any minute; `next_day` for times after midnight). Airbnb gets it as its advance notice (`20:00` = 4 hours) and Booking.com as its minimum advance reservation (`4H`), both counted back from midnight ending the check-in day, so they take whole hours. On those two it is the same setting as `advanceNotice`: send one of the two per channel. It replaces whatever notice they hold, also a longer one (48 hours becomes 4). On Booking.com one minimum advance reservation goes to every rate plan sold on the room, replacing per-rate values. On Expedia, check-in/out and the cut-off are two Partner Central calls: each field reports its own result, and a cut-off after a failed check-in/out call is rejected as `not_sent`. - **Vrbo** — not changed here yet; each setting is reported as rejected with the endpoint to use (`/v1/channels/vrbo/listings/{id}/booking-settings`).  **Nothing is dropped silently.** A setting a channel does not have (Instant Book or preparation time on Booking.com), or a value it cannot hold (36 hours of advance notice on Airbnb, more than 360 days on Booking.com), is listed under `channels.<channel>.rejected` with the reason and a `fix`, and the other settings and channels still apply. The answer is `200` when anything was applied, with `status` per channel (`applied`, `partially_applied`, `rejected`); when nothing was applied it is `422 settings_not_applied` with the same `channels` detail.  Top-level `advanceNotice`, `bookingWindow` and `preparationTime` also update the listing's own values (`listing.updated`) when every connected channel that has the setting took them, so a later publish sends the same values. An Airbnb stay rule always updates them: a publish sends the listing's values to Airbnb.  Returns `403 listing_inactive` when the listing is inactive, `404` when it is not in this workspace.
    # @param id [String] Repull listing id (numeric string).
    # @param update_listing_settings_request [UpdateListingSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateListingSettings200Response]
    def update_listing_settings(id, update_listing_settings_request, opts = {})
      data, _status_code, _headers = update_listing_settings_with_http_info(id, update_listing_settings_request, opts)
      data
    end

    # Update a listing&#39;s booking settings
    # Change any of a listing&#39;s booking settings on its channels **without publishing the listing**: nothing else is sent — no title, description, photos, amenities, rooms or rate plans.  **Unified, with per-channel overrides.** A top-level setting goes to every connected channel that has it. &#x60;channels.&lt;channel&gt;.&lt;setting&gt;&#x60; sets it for one channel and wins over the top-level value there. Example: &#x60;{\&quot;advanceNotice\&quot;: {\&quot;hours\&quot;: 48}, \&quot;channels\&quot;: {\&quot;booking\&quot;: {\&quot;advanceNotice\&quot;: {\&quot;hours\&quot;: 24}}}}&#x60; gives Airbnb 48 hours and Booking.com 24.  **Each channel gets only what you sent, right away, through its own narrow call:** - **Booking.com** — &#x60;advanceNotice&#x60; is the minimum advance reservation and &#x60;bookingWindow&#x60; the maximum. They are saved as the listing&#39;s Booking.com values (the same ones &#x60;PUT /v1/listings/{id}/content&#x60; sets with &#x60;policies.booking.advanceBooking&#x60;) and pushed to every Booking.com room the listing is sold under, night by night, each night keeping its own open or closed status. &#x60;null&#x60; in &#x60;channels.booking&#x60; removes the Booking.com value so the channel follows the listing again. - **Airbnb** — Instant Book and check-in/out go to Airbnb&#39;s booking settings; advance notice, preparation time and booking window to its stay rules, merged onto what Airbnb holds so the other rules (minimum and maximum nights) are kept. Same write as &#x60;PUT /v1/channels/airbnb/listings/{id}/booking-settings&#x60;. - **Expedia** — &#x60;checkIn&#x60; and &#x60;checkOut&#x60; go to Partner Central as the property&#39;s check-in and check-out times (hours of the day; &#x60;FLEXIBLE&#x60; is refused). They are the property&#39;s: every listing mapped to a unit of it shares them, and &#x60;detail&#x60; names the property, the room type and &#x60;unitListingIds&#x60;. The write waits up to 2 minutes for Partner Central; when it is still working the fields are rejected with &#x60;expedia_pending&#x60; and &#x60;detail.jobId&#x60; to poll (&#x60;GET /v1/channels/expedia/jobs/{jobId}&#x60;). Expedia keeps the booking window and advance notice on each rate plan (&#x60;advanceBooking&#x60; on &#x60;PATCH /v1/listings/{id}/rate-plans/{ratePlanId}&#x60;), so &#x60;advanceNotice&#x60;, &#x60;bookingWindow&#x60;, &#x60;instantBook&#x60; and &#x60;preparationTime&#x60; are rejected for Expedia with where to change them. - **Same-day booking cut-off** (&#x60;sameDayCutoff&#x60;, e.g. &#x60;{\&quot;sameDayCutoff\&quot;: {\&quot;time\&quot;: \&quot;20:00\&quot;}}&#x60; — no same-day bookings after 8 PM): Expedia gets Partner Central&#39;s same-day booking cut-off (any minute; &#x60;next_day&#x60; for times after midnight). Airbnb gets it as its advance notice (&#x60;20:00&#x60; &#x3D; 4 hours) and Booking.com as its minimum advance reservation (&#x60;4H&#x60;), both counted back from midnight ending the check-in day, so they take whole hours. On those two it is the same setting as &#x60;advanceNotice&#x60;: send one of the two per channel. It replaces whatever notice they hold, also a longer one (48 hours becomes 4). On Booking.com one minimum advance reservation goes to every rate plan sold on the room, replacing per-rate values. On Expedia, check-in/out and the cut-off are two Partner Central calls: each field reports its own result, and a cut-off after a failed check-in/out call is rejected as &#x60;not_sent&#x60;. - **Vrbo** — not changed here yet; each setting is reported as rejected with the endpoint to use (&#x60;/v1/channels/vrbo/listings/{id}/booking-settings&#x60;).  **Nothing is dropped silently.** A setting a channel does not have (Instant Book or preparation time on Booking.com), or a value it cannot hold (36 hours of advance notice on Airbnb, more than 360 days on Booking.com), is listed under &#x60;channels.&lt;channel&gt;.rejected&#x60; with the reason and a &#x60;fix&#x60;, and the other settings and channels still apply. The answer is &#x60;200&#x60; when anything was applied, with &#x60;status&#x60; per channel (&#x60;applied&#x60;, &#x60;partially_applied&#x60;, &#x60;rejected&#x60;); when nothing was applied it is &#x60;422 settings_not_applied&#x60; with the same &#x60;channels&#x60; detail.  Top-level &#x60;advanceNotice&#x60;, &#x60;bookingWindow&#x60; and &#x60;preparationTime&#x60; also update the listing&#39;s own values (&#x60;listing.updated&#x60;) when every connected channel that has the setting took them, so a later publish sends the same values. An Airbnb stay rule always updates them: a publish sends the listing&#39;s values to Airbnb.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive, &#x60;404&#x60; when it is not in this workspace.
    # @param id [String] Repull listing id (numeric string).
    # @param update_listing_settings_request [UpdateListingSettingsRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateListingSettings200Response, Integer, Hash)>] UpdateListingSettings200Response data, response status code and response headers
    def update_listing_settings_with_http_info(id, update_listing_settings_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ListingsApi.update_listing_settings ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ListingsApi.update_listing_settings"
      end
      # verify the required parameter 'update_listing_settings_request' is set
      if @api_client.config.client_side_validation && update_listing_settings_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_listing_settings_request' when calling ListingsApi.update_listing_settings"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/settings'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_listing_settings_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateListingSettings200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ListingsApi.update_listing_settings",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ListingsApi#update_listing_settings\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
