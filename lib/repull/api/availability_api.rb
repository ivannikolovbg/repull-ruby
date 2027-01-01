=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class AvailabilityApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Update availability across many properties
    # Applies ONE write across up to 500 properties and pushes the result to their connected channels — the same write path as `PUT /v1/availability/{propertyId}`: one settings object, or `operations[]` with their own dates and values (at most 731 operations and 731 distinct nights; every property gets every operation), and optionally `channels` to limit the push (the calendar is written either way). `synced.channels[]` reports each property on each channel; `operations` says how many operations were applied.  Ownership is checked before anything is written: a batch containing a property from another workspace is refused as a whole and names the offending ids, rather than being partially applied.  **Booking.com rate plans, different values per listing: `items[]`.** Instead of `propertyIds`, send `items: [{ propertyId, ratePlanId, dates, … }]` — each item is the body of `PUT /v1/availability/{propertyId}` with `ratePlanId` — plus an optional top-level `verify`. Items are grouped by Booking.com property and each property gets ONE price write and ONE rooms-to-sell/restrictions write, the same Booking.com requests `PUT /v1/channels/booking/availability` sends for the same updates. Every item is checked and resolved before anything is sent; one bad item refuses the batch, named as `items[i]…`. The answer lists each item (`hotelId`, `roomId`, `applied`, and its positions in that property's `rates` / `availability` reports) and each property's reports under `hotels`.  Returns `403 listing_inactive` naming every inactive listing when any listing in the request is inactive; nothing is written.  **Nights a reservation holds are not opened.** `available: true` (or `availableUnits` above 0) on a night a reservation holds leaves that night unchanged, because a second guest could book it. Each such night is listed in `keptClosed` with the reservation, and `warning` is set; every other night is applied as asked. **Room types with several rooms are counted, not closed:** on a Booking.com room type that sells more than one room, `availableUnits` is the rooms to sell that night, and Repull sends at most the rooms left (the room count minus the bookings Repull holds for that night). A night with a booking therefore still takes a lower or equal count and is not listed in `keptClosed`; a higher count is sent as the rooms left. Channels without a room count for the listing (Vrbo, Airbnb without multi-unit) get the night open while at least one room is left. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).
    # @param batch_update_availability_request [BatchUpdateAvailabilityRequest] 
    # @param [Hash] opts the optional parameters
    # @return [BatchUpdateAvailability200Response]
    def batch_update_availability(batch_update_availability_request, opts = {})
      data, _status_code, _headers = batch_update_availability_with_http_info(batch_update_availability_request, opts)
      data
    end

    # Update availability across many properties
    # Applies ONE write across up to 500 properties and pushes the result to their connected channels — the same write path as &#x60;PUT /v1/availability/{propertyId}&#x60;: one settings object, or &#x60;operations[]&#x60; with their own dates and values (at most 731 operations and 731 distinct nights; every property gets every operation), and optionally &#x60;channels&#x60; to limit the push (the calendar is written either way). &#x60;synced.channels[]&#x60; reports each property on each channel; &#x60;operations&#x60; says how many operations were applied.  Ownership is checked before anything is written: a batch containing a property from another workspace is refused as a whole and names the offending ids, rather than being partially applied.  **Booking.com rate plans, different values per listing: &#x60;items[]&#x60;.** Instead of &#x60;propertyIds&#x60;, send &#x60;items: [{ propertyId, ratePlanId, dates, … }]&#x60; — each item is the body of &#x60;PUT /v1/availability/{propertyId}&#x60; with &#x60;ratePlanId&#x60; — plus an optional top-level &#x60;verify&#x60;. Items are grouped by Booking.com property and each property gets ONE price write and ONE rooms-to-sell/restrictions write, the same Booking.com requests &#x60;PUT /v1/channels/booking/availability&#x60; sends for the same updates. Every item is checked and resolved before anything is sent; one bad item refuses the batch, named as &#x60;items[i]…&#x60;. The answer lists each item (&#x60;hotelId&#x60;, &#x60;roomId&#x60;, &#x60;applied&#x60;, and its positions in that property&#39;s &#x60;rates&#x60; / &#x60;availability&#x60; reports) and each property&#39;s reports under &#x60;hotels&#x60;.  Returns &#x60;403 listing_inactive&#x60; naming every inactive listing when any listing in the request is inactive; nothing is written.  **Nights a reservation holds are not opened.** &#x60;available: true&#x60; (or &#x60;availableUnits&#x60; above 0) on a night a reservation holds leaves that night unchanged, because a second guest could book it. Each such night is listed in &#x60;keptClosed&#x60; with the reservation, and &#x60;warning&#x60; is set; every other night is applied as asked. **Room types with several rooms are counted, not closed:** on a Booking.com room type that sells more than one room, &#x60;availableUnits&#x60; is the rooms to sell that night, and Repull sends at most the rooms left (the room count minus the bookings Repull holds for that night). A night with a booking therefore still takes a lower or equal count and is not listed in &#x60;keptClosed&#x60;; a higher count is sent as the rooms left. Channels without a room count for the listing (Vrbo, Airbnb without multi-unit) get the night open while at least one room is left. To release a booked night, cancel the reservation: &#x60;POST /v1/reservations/{id}/cancel&#x60; (with &#x60;scope: \&quot;repull\&quot;&#x60; for a channel booking).
    # @param batch_update_availability_request [BatchUpdateAvailabilityRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(BatchUpdateAvailability200Response, Integer, Hash)>] BatchUpdateAvailability200Response data, response status code and response headers
    def batch_update_availability_with_http_info(batch_update_availability_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AvailabilityApi.batch_update_availability ...'
      end
      # verify the required parameter 'batch_update_availability_request' is set
      if @api_client.config.client_side_validation && batch_update_availability_request.nil?
        fail ArgumentError, "Missing the required parameter 'batch_update_availability_request' when calling AvailabilityApi.batch_update_availability"
      end
      # resource path
      local_var_path = '/v1/availability/batch'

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(batch_update_availability_request)

      # return_type
      return_type = opts[:debug_return_type] || 'BatchUpdateAvailability200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AvailabilityApi.batch_update_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AvailabilityApi#batch_update_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get property availability
    # Channel-agnostic day-by-day availability calendar for a property over a date window. Returns a thin per-date shape — `{ date, available, price, minNights, availableUnits }` — projected from the property calendar. `availableUnits` is 1 or 0 for a single home, and the units left for a listing with units (a Mews or Cloudbeds room type, a Guesty multi-unit listing). On such a listing each day also carries `units: [{ id, available }]` — which unit is free that night, with the ids of the listing's `units[]` and a reservation's `unit`.  The `from` and `to` query params are **required** (ISO `YYYY-MM-DD`, inclusive) — omitting or malforming either returns 422. The window is capped at 366 days; longer ranges are truncated to the first 366 days.  **`days` contains only the dates we actually hold calendar data for.** Requested dates with no calendar row are listed in `coverage.missingDates` — their availability is unknown. Never treat a missing date as bookable: this endpoint deliberately does not synthesise availability, because a fabricated open date can be double-booked. A property with no calendar still returns a real 200 (`days: []`, every date in `coverage.missingDates`), never a 404 — 404 means the property id does not exist or belongs to a different workspace.  Each day carries availability, units left, price, min-nights, `maxNights`, `closedToArrival`, `closedToDeparture`, `availabilityType` (`available`, `booked` or `blocked`), the night's `notes` and `fullStayRequired`. `price` is the rate the night sells at: for a property on Airbnb, the price Airbnb charges for it — the night's own price when it has one, otherwise the listing's weekend price on Friday and Saturday nights, otherwise its base price. The response also carries `storedWindow` (the first and last date Repull holds for the property) and, for a property on Airbnb, `dataFreshness` (when its Airbnb calendar was last synced; `stale: true` with `reason: never_synced` and `lastSyncedAt: null` when the listing's calendar was never imported from Airbnb, for example because it was connected while unlisted). That is everything the Airbnb channel read (`GET /v1/channels/airbnb/listings/{id}/availability`) returned with dates, from the same rows. To **write** calendar values — price, availability, minimum and maximum stay, closed to arrival and closed to departure — use `PUT /v1/availability/{propertyId}` (or `PATCH /v1/availability/batch`), which updates the property calendar and pushes to its connected channels; channel-only settings stay on the channel routes.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  **`source=channel`** reads Booking.com live for the listing's room instead of the stored calendar — the read `GET /v1/channels/booking/availability` makes: one Booking.com call for up to 31 days, and for a longer window (up to 366 days) consecutive 31-day calls merged into one calendar, since Booking.com answers at most 31 days per read. Each day keeps the fields above and adds `roomsToSell`, `booked` and `rates`: per rate plan `ratePlanId` (`booking:<id>`), `price`, `occupancyPrices`, `closed`, `minNights`, `maxNights`, `minNightsArrival`, `maxNightsArrival`, `closedToArrival`, `closedToDeparture`, `booked`. The read is room level by default; `room_level=false` asks Booking.com per rate plan. `include=channel_data` adds Booking.com's answer as it came. A listing whose Booking.com room is not mapped answers `422 channel_source_not_available`, naming `POST /v1/channels/booking/listings/map`. For several listings (a whole Booking.com property in one Booking.com call per 31 days) use `GET /v1/availability?listing_ids=…`.  On a **Vrbo** listing `source=channel` reads Vrbo's calendar live — the read `GET /v1/channels/vrbo/listings/{id}/availability` makes, one Vrbo read for the window: each day has the fields above (`maxNights` is always `null`, Vrbo has none) plus `availabilityType`, `blockedBy` (`reservation`, `block`, `ical`) and `reservationRef`. When Vrbo does not return the bookings and blocks, `available` is `null` and `warning` says so. `include=channel_data` adds Vrbo's answer. A listing on Booking.com and Vrbo needs `channel=booking` or `channel=vrbo` (`422 ambiguous_channel`).
    # @param property_id [Integer] Repull property id (equal to &#x60;listings.id&#x60;; the same integer used as &#x60;propertyId&#x60; on availability and &#x60;listingId&#x60; on reservations).
    # @param from [Date] Start of the window (inclusive), ISO &#x60;YYYY-MM-DD&#x60;. Required — missing/malformed returns 422. &#x60;startDate&#x60; and &#x60;start_date&#x60; are accepted as aliases.
    # @param to [Date] End of the window (inclusive), ISO &#x60;YYYY-MM-DD&#x60;. Required — missing/malformed returns 422. &#x60;endDate&#x60; and &#x60;end_date&#x60; are accepted as aliases, or give &#x60;number_of_days&#x60; instead.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :number_of_days Window length in days counted from &#x60;from&#x60;, instead of &#x60;to&#x60; — the parameter &#x60;GET /v1/channels/booking/availability&#x60; takes.
    # @option opts [String] :source &#x60;stored&#x60; (default): Repull&#39;s calendar. &#x60;channel&#x60;: Booking.com live, per rate plan. (default to 'stored')
    # @option opts [Boolean] :room_level With &#x60;source&#x3D;channel&#x60;: &#x60;false&#x60; asks Booking.com for its per-rate-plan read instead of the room-level one. (default to true)
    # @option opts [String] :include With &#x60;source&#x3D;channel&#x60;, &#x60;include&#x3D;channel_data&#x60; adds Booking.com&#39;s answer as it came, under &#x60;channelData&#x60;.
    # @option opts [String] :channel With &#x60;source&#x3D;channel&#x60;: which channel to read, when the listing is on both Booking.com and Vrbo.
    # @option opts [String] :vrbo_listing_number With &#x60;source&#x3D;channel&#x60; on Vrbo, and with &#x60;channels: [\&quot;vrbo\&quot;]&#x60; writes: the Vrbo listing number, when the listing is linked to more than one Vrbo unit.
    # @option opts [String] :hotel_id With &#x60;source&#x3D;channel&#x60;: the Booking.com property, when the listing is published under several.
    # @return [GetAvailability200Response]
    def get_availability(property_id, from, to, opts = {})
      data, _status_code, _headers = get_availability_with_http_info(property_id, from, to, opts)
      data
    end

    # Get property availability
    # Channel-agnostic day-by-day availability calendar for a property over a date window. Returns a thin per-date shape — &#x60;{ date, available, price, minNights, availableUnits }&#x60; — projected from the property calendar. &#x60;availableUnits&#x60; is 1 or 0 for a single home, and the units left for a listing with units (a Mews or Cloudbeds room type, a Guesty multi-unit listing). On such a listing each day also carries &#x60;units: [{ id, available }]&#x60; — which unit is free that night, with the ids of the listing&#39;s &#x60;units[]&#x60; and a reservation&#39;s &#x60;unit&#x60;.  The &#x60;from&#x60; and &#x60;to&#x60; query params are **required** (ISO &#x60;YYYY-MM-DD&#x60;, inclusive) — omitting or malforming either returns 422. The window is capped at 366 days; longer ranges are truncated to the first 366 days.  **&#x60;days&#x60; contains only the dates we actually hold calendar data for.** Requested dates with no calendar row are listed in &#x60;coverage.missingDates&#x60; — their availability is unknown. Never treat a missing date as bookable: this endpoint deliberately does not synthesise availability, because a fabricated open date can be double-booked. A property with no calendar still returns a real 200 (&#x60;days: []&#x60;, every date in &#x60;coverage.missingDates&#x60;), never a 404 — 404 means the property id does not exist or belongs to a different workspace.  Each day carries availability, units left, price, min-nights, &#x60;maxNights&#x60;, &#x60;closedToArrival&#x60;, &#x60;closedToDeparture&#x60;, &#x60;availabilityType&#x60; (&#x60;available&#x60;, &#x60;booked&#x60; or &#x60;blocked&#x60;), the night&#39;s &#x60;notes&#x60; and &#x60;fullStayRequired&#x60;. &#x60;price&#x60; is the rate the night sells at: for a property on Airbnb, the price Airbnb charges for it — the night&#39;s own price when it has one, otherwise the listing&#39;s weekend price on Friday and Saturday nights, otherwise its base price. The response also carries &#x60;storedWindow&#x60; (the first and last date Repull holds for the property) and, for a property on Airbnb, &#x60;dataFreshness&#x60; (when its Airbnb calendar was last synced; &#x60;stale: true&#x60; with &#x60;reason: never_synced&#x60; and &#x60;lastSyncedAt: null&#x60; when the listing&#39;s calendar was never imported from Airbnb, for example because it was connected while unlisted). That is everything the Airbnb channel read (&#x60;GET /v1/channels/airbnb/listings/{id}/availability&#x60;) returned with dates, from the same rows. To **write** calendar values — price, availability, minimum and maximum stay, closed to arrival and closed to departure — use &#x60;PUT /v1/availability/{propertyId}&#x60; (or &#x60;PATCH /v1/availability/batch&#x60;), which updates the property calendar and pushes to its connected channels; channel-only settings stay on the channel routes.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  **&#x60;source&#x3D;channel&#x60;** reads Booking.com live for the listing&#39;s room instead of the stored calendar — the read &#x60;GET /v1/channels/booking/availability&#x60; makes: one Booking.com call for up to 31 days, and for a longer window (up to 366 days) consecutive 31-day calls merged into one calendar, since Booking.com answers at most 31 days per read. Each day keeps the fields above and adds &#x60;roomsToSell&#x60;, &#x60;booked&#x60; and &#x60;rates&#x60;: per rate plan &#x60;ratePlanId&#x60; (&#x60;booking:&lt;id&gt;&#x60;), &#x60;price&#x60;, &#x60;occupancyPrices&#x60;, &#x60;closed&#x60;, &#x60;minNights&#x60;, &#x60;maxNights&#x60;, &#x60;minNightsArrival&#x60;, &#x60;maxNightsArrival&#x60;, &#x60;closedToArrival&#x60;, &#x60;closedToDeparture&#x60;, &#x60;booked&#x60;. The read is room level by default; &#x60;room_level&#x3D;false&#x60; asks Booking.com per rate plan. &#x60;include&#x3D;channel_data&#x60; adds Booking.com&#39;s answer as it came. A listing whose Booking.com room is not mapped answers &#x60;422 channel_source_not_available&#x60;, naming &#x60;POST /v1/channels/booking/listings/map&#x60;. For several listings (a whole Booking.com property in one Booking.com call per 31 days) use &#x60;GET /v1/availability?listing_ids&#x3D;…&#x60;.  On a **Vrbo** listing &#x60;source&#x3D;channel&#x60; reads Vrbo&#39;s calendar live — the read &#x60;GET /v1/channels/vrbo/listings/{id}/availability&#x60; makes, one Vrbo read for the window: each day has the fields above (&#x60;maxNights&#x60; is always &#x60;null&#x60;, Vrbo has none) plus &#x60;availabilityType&#x60;, &#x60;blockedBy&#x60; (&#x60;reservation&#x60;, &#x60;block&#x60;, &#x60;ical&#x60;) and &#x60;reservationRef&#x60;. When Vrbo does not return the bookings and blocks, &#x60;available&#x60; is &#x60;null&#x60; and &#x60;warning&#x60; says so. &#x60;include&#x3D;channel_data&#x60; adds Vrbo&#39;s answer. A listing on Booking.com and Vrbo needs &#x60;channel&#x3D;booking&#x60; or &#x60;channel&#x3D;vrbo&#x60; (&#x60;422 ambiguous_channel&#x60;).
    # @param property_id [Integer] Repull property id (equal to &#x60;listings.id&#x60;; the same integer used as &#x60;propertyId&#x60; on availability and &#x60;listingId&#x60; on reservations).
    # @param from [Date] Start of the window (inclusive), ISO &#x60;YYYY-MM-DD&#x60;. Required — missing/malformed returns 422. &#x60;startDate&#x60; and &#x60;start_date&#x60; are accepted as aliases.
    # @param to [Date] End of the window (inclusive), ISO &#x60;YYYY-MM-DD&#x60;. Required — missing/malformed returns 422. &#x60;endDate&#x60; and &#x60;end_date&#x60; are accepted as aliases, or give &#x60;number_of_days&#x60; instead.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :number_of_days Window length in days counted from &#x60;from&#x60;, instead of &#x60;to&#x60; — the parameter &#x60;GET /v1/channels/booking/availability&#x60; takes.
    # @option opts [String] :source &#x60;stored&#x60; (default): Repull&#39;s calendar. &#x60;channel&#x60;: Booking.com live, per rate plan. (default to 'stored')
    # @option opts [Boolean] :room_level With &#x60;source&#x3D;channel&#x60;: &#x60;false&#x60; asks Booking.com for its per-rate-plan read instead of the room-level one. (default to true)
    # @option opts [String] :include With &#x60;source&#x3D;channel&#x60;, &#x60;include&#x3D;channel_data&#x60; adds Booking.com&#39;s answer as it came, under &#x60;channelData&#x60;.
    # @option opts [String] :channel With &#x60;source&#x3D;channel&#x60;: which channel to read, when the listing is on both Booking.com and Vrbo.
    # @option opts [String] :vrbo_listing_number With &#x60;source&#x3D;channel&#x60; on Vrbo, and with &#x60;channels: [\&quot;vrbo\&quot;]&#x60; writes: the Vrbo listing number, when the listing is linked to more than one Vrbo unit.
    # @option opts [String] :hotel_id With &#x60;source&#x3D;channel&#x60;: the Booking.com property, when the listing is published under several.
    # @return [Array<(GetAvailability200Response, Integer, Hash)>] GetAvailability200Response data, response status code and response headers
    def get_availability_with_http_info(property_id, from, to, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AvailabilityApi.get_availability ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling AvailabilityApi.get_availability"
      end
      # verify the required parameter 'from' is set
      if @api_client.config.client_side_validation && from.nil?
        fail ArgumentError, "Missing the required parameter 'from' when calling AvailabilityApi.get_availability"
      end
      # verify the required parameter 'to' is set
      if @api_client.config.client_side_validation && to.nil?
        fail ArgumentError, "Missing the required parameter 'to' when calling AvailabilityApi.get_availability"
      end
      if @api_client.config.client_side_validation && !opts[:'number_of_days'].nil? && opts[:'number_of_days'] > 366
        fail ArgumentError, 'invalid value for "opts[:"number_of_days"]" when calling AvailabilityApi.get_availability, must be smaller than or equal to 366.'
      end

      if @api_client.config.client_side_validation && !opts[:'number_of_days'].nil? && opts[:'number_of_days'] < 1
        fail ArgumentError, 'invalid value for "opts[:"number_of_days"]" when calling AvailabilityApi.get_availability, must be greater than or equal to 1.'
      end

      allowable_values = ["stored", "channel"]
      if @api_client.config.client_side_validation && opts[:'source'] && !allowable_values.include?(opts[:'source'])
        fail ArgumentError, "invalid value for \"source\", must be one of #{allowable_values}"
      end
      allowable_values = ["channel_data"]
      if @api_client.config.client_side_validation && opts[:'include'] && !allowable_values.include?(opts[:'include'])
        fail ArgumentError, "invalid value for \"include\", must be one of #{allowable_values}"
      end
      allowable_values = ["booking", "vrbo"]
      if @api_client.config.client_side_validation && opts[:'channel'] && !allowable_values.include?(opts[:'channel'])
        fail ArgumentError, "invalid value for \"channel\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/availability/{propertyId}'.sub('{propertyId}', CGI.escape(property_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'from'] = from
      query_params[:'to'] = to
      query_params[:'number_of_days'] = opts[:'number_of_days'] if !opts[:'number_of_days'].nil?
      query_params[:'source'] = opts[:'source'] if !opts[:'source'].nil?
      query_params[:'room_level'] = opts[:'room_level'] if !opts[:'room_level'].nil?
      query_params[:'include'] = opts[:'include'] if !opts[:'include'].nil?
      query_params[:'channel'] = opts[:'channel'] if !opts[:'channel'].nil?
      query_params[:'vrboListingNumber'] = opts[:'vrbo_listing_number'] if !opts[:'vrbo_listing_number'].nil?
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAvailability200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AvailabilityApi.get_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AvailabilityApi#get_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a channel calendar write job
    # The status of a write `PUT /v1/availability/{propertyId}` with `channels: [\"vrbo\"]` queued — the URL is its `Location` header. Vrbo takes calendar writes at a pace of its own: `queued`, then `done`, `partial` (some nights not written; `stats` says which and why) or `failed`. Same answer as `GET /v1/channels/vrbo/listings/{id}/availability?jobId=`.
    # @param property_id [Integer] 
    # @param job_id [String] The &#x60;jobId&#x60; the write returned.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :vrbo_listing_number The Vrbo listing number, when the listing is linked to more than one Vrbo unit.
    # @return [GetAvailabilityJob200Response]
    def get_availability_job(property_id, job_id, opts = {})
      data, _status_code, _headers = get_availability_job_with_http_info(property_id, job_id, opts)
      data
    end

    # Get a channel calendar write job
    # The status of a write &#x60;PUT /v1/availability/{propertyId}&#x60; with &#x60;channels: [\&quot;vrbo\&quot;]&#x60; queued — the URL is its &#x60;Location&#x60; header. Vrbo takes calendar writes at a pace of its own: &#x60;queued&#x60;, then &#x60;done&#x60;, &#x60;partial&#x60; (some nights not written; &#x60;stats&#x60; says which and why) or &#x60;failed&#x60;. Same answer as &#x60;GET /v1/channels/vrbo/listings/{id}/availability?jobId&#x3D;&#x60;.
    # @param property_id [Integer] 
    # @param job_id [String] The &#x60;jobId&#x60; the write returned.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :vrbo_listing_number The Vrbo listing number, when the listing is linked to more than one Vrbo unit.
    # @return [Array<(GetAvailabilityJob200Response, Integer, Hash)>] GetAvailabilityJob200Response data, response status code and response headers
    def get_availability_job_with_http_info(property_id, job_id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AvailabilityApi.get_availability_job ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling AvailabilityApi.get_availability_job"
      end
      # verify the required parameter 'job_id' is set
      if @api_client.config.client_side_validation && job_id.nil?
        fail ArgumentError, "Missing the required parameter 'job_id' when calling AvailabilityApi.get_availability_job"
      end
      # resource path
      local_var_path = '/v1/availability/{propertyId}/jobs/{jobId}'.sub('{propertyId}', CGI.escape(property_id.to_s)).sub('{jobId}', CGI.escape(job_id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'vrboListingNumber'] = opts[:'vrbo_listing_number'] if !opts[:'vrbo_listing_number'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetAvailabilityJob200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AvailabilityApi.get_availability_job",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AvailabilityApi#get_availability_job\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get the listing's base rates (Vrbo)
    # Per night over a date range: the nightly rate, its weekday, the weekly (7–27 nights) and monthly (28+ nights) stay discounts and the minimum stay, read live from Vrbo. Same Vrbo calls and the same answer as `/v1/channels/vrbo/listings/{id}/rates`.
    # @param id [String] Repull listing id (numeric string) of a listing linked to Vrbo.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :vrbo_listing_number The Vrbo listing number to work on, when the listing is linked to more than one Vrbo unit.
    # @option opts [Date] :from First night (default today). &#x60;start&#x60; is accepted.
    # @option opts [Date] :to Last night (default today + 13 days; at most 3 years). &#x60;end&#x60; is accepted.
    # @option opts [String] :channel The channel whose base rates to read or write. Weekday base rates and stay discounts are Vrbo&#39;s; any other value is &#x60;422 channel_not_supported&#x60;. (default to 'vrbo')
    # @return [GetVrboListingRates200Response]
    def get_listing_base_rates(id, opts = {})
      data, _status_code, _headers = get_listing_base_rates_with_http_info(id, opts)
      data
    end

    # Get the listing&#39;s base rates (Vrbo)
    # Per night over a date range: the nightly rate, its weekday, the weekly (7–27 nights) and monthly (28+ nights) stay discounts and the minimum stay, read live from Vrbo. Same Vrbo calls and the same answer as &#x60;/v1/channels/vrbo/listings/{id}/rates&#x60;.
    # @param id [String] Repull listing id (numeric string) of a listing linked to Vrbo.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :vrbo_listing_number The Vrbo listing number to work on, when the listing is linked to more than one Vrbo unit.
    # @option opts [Date] :from First night (default today). &#x60;start&#x60; is accepted.
    # @option opts [Date] :to Last night (default today + 13 days; at most 3 years). &#x60;end&#x60; is accepted.
    # @option opts [String] :channel The channel whose base rates to read or write. Weekday base rates and stay discounts are Vrbo&#39;s; any other value is &#x60;422 channel_not_supported&#x60;. (default to 'vrbo')
    # @return [Array<(GetVrboListingRates200Response, Integer, Hash)>] GetVrboListingRates200Response data, response status code and response headers
    def get_listing_base_rates_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AvailabilityApi.get_listing_base_rates ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AvailabilityApi.get_listing_base_rates"
      end
      allowable_values = ["vrbo"]
      if @api_client.config.client_side_validation && opts[:'channel'] && !allowable_values.include?(opts[:'channel'])
        fail ArgumentError, "invalid value for \"channel\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/base-rates'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'vrboListingNumber'] = opts[:'vrbo_listing_number'] if !opts[:'vrbo_listing_number'].nil?
      query_params[:'from'] = opts[:'from'] if !opts[:'from'].nil?
      query_params[:'to'] = opts[:'to'] if !opts[:'to'].nil?
      query_params[:'channel'] = opts[:'channel'] if !opts[:'channel'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetVrboListingRates200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AvailabilityApi.get_listing_base_rates",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AvailabilityApi#get_listing_base_rates\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get availability for several properties
    # The calendars of up to 50 listings in one call. Each entry of `data` is what `GET /v1/availability/{propertyId}` returns for that listing; a listing that cannot be read is listed in `errors` with the status and error it would get alone, and the others still answer.  With `source=channel`, listings in the same Booking.com property are read in ONE Booking.com call — a whole property costs what `GET /v1/channels/booking/availability` costs, not one call per room.
    # @param listing_ids [String] Comma-separated listing ids, at most 50.
    # @param from [Date] Start of the window (inclusive). &#x60;start_date&#x60; is accepted as an alias.
    # @param to [Date] End of the window (inclusive). &#x60;end_date&#x60; is accepted, or give &#x60;number_of_days&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :number_of_days Window length counted from &#x60;from&#x60;, instead of &#x60;to&#x60;.
    # @option opts [String] :source &#x60;stored&#x60; (default): Repull&#39;s calendar. &#x60;channel&#x60;: Booking.com live, per rate plan. (default to 'stored')
    # @option opts [Boolean] :room_level With &#x60;source&#x3D;channel&#x60;: &#x60;false&#x60; asks Booking.com for its per-rate-plan read. (default to true)
    # @option opts [String] :include With &#x60;source&#x3D;channel&#x60;: add Booking.com&#39;s answer as it came.
    # @option opts [String] :hotel_id With &#x60;source&#x3D;channel&#x60;: the Booking.com property, when a listing is published under several.
    # @option opts [String] :channel With &#x60;source&#x3D;channel&#x60;: which channel to read for a listing on both Booking.com and Vrbo. Without it, such a listing is reported in &#x60;errors[]&#x60; (&#x60;ambiguous_channel&#x60;).
    # @return [ListAvailability200Response]
    def list_availability(listing_ids, from, to, opts = {})
      data, _status_code, _headers = list_availability_with_http_info(listing_ids, from, to, opts)
      data
    end

    # Get availability for several properties
    # The calendars of up to 50 listings in one call. Each entry of &#x60;data&#x60; is what &#x60;GET /v1/availability/{propertyId}&#x60; returns for that listing; a listing that cannot be read is listed in &#x60;errors&#x60; with the status and error it would get alone, and the others still answer.  With &#x60;source&#x3D;channel&#x60;, listings in the same Booking.com property are read in ONE Booking.com call — a whole property costs what &#x60;GET /v1/channels/booking/availability&#x60; costs, not one call per room.
    # @param listing_ids [String] Comma-separated listing ids, at most 50.
    # @param from [Date] Start of the window (inclusive). &#x60;start_date&#x60; is accepted as an alias.
    # @param to [Date] End of the window (inclusive). &#x60;end_date&#x60; is accepted, or give &#x60;number_of_days&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [Integer] :number_of_days Window length counted from &#x60;from&#x60;, instead of &#x60;to&#x60;.
    # @option opts [String] :source &#x60;stored&#x60; (default): Repull&#39;s calendar. &#x60;channel&#x60;: Booking.com live, per rate plan. (default to 'stored')
    # @option opts [Boolean] :room_level With &#x60;source&#x3D;channel&#x60;: &#x60;false&#x60; asks Booking.com for its per-rate-plan read. (default to true)
    # @option opts [String] :include With &#x60;source&#x3D;channel&#x60;: add Booking.com&#39;s answer as it came.
    # @option opts [String] :hotel_id With &#x60;source&#x3D;channel&#x60;: the Booking.com property, when a listing is published under several.
    # @option opts [String] :channel With &#x60;source&#x3D;channel&#x60;: which channel to read for a listing on both Booking.com and Vrbo. Without it, such a listing is reported in &#x60;errors[]&#x60; (&#x60;ambiguous_channel&#x60;).
    # @return [Array<(ListAvailability200Response, Integer, Hash)>] ListAvailability200Response data, response status code and response headers
    def list_availability_with_http_info(listing_ids, from, to, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AvailabilityApi.list_availability ...'
      end
      # verify the required parameter 'listing_ids' is set
      if @api_client.config.client_side_validation && listing_ids.nil?
        fail ArgumentError, "Missing the required parameter 'listing_ids' when calling AvailabilityApi.list_availability"
      end
      # verify the required parameter 'from' is set
      if @api_client.config.client_side_validation && from.nil?
        fail ArgumentError, "Missing the required parameter 'from' when calling AvailabilityApi.list_availability"
      end
      # verify the required parameter 'to' is set
      if @api_client.config.client_side_validation && to.nil?
        fail ArgumentError, "Missing the required parameter 'to' when calling AvailabilityApi.list_availability"
      end
      if @api_client.config.client_side_validation && !opts[:'number_of_days'].nil? && opts[:'number_of_days'] > 366
        fail ArgumentError, 'invalid value for "opts[:"number_of_days"]" when calling AvailabilityApi.list_availability, must be smaller than or equal to 366.'
      end

      if @api_client.config.client_side_validation && !opts[:'number_of_days'].nil? && opts[:'number_of_days'] < 1
        fail ArgumentError, 'invalid value for "opts[:"number_of_days"]" when calling AvailabilityApi.list_availability, must be greater than or equal to 1.'
      end

      allowable_values = ["stored", "channel"]
      if @api_client.config.client_side_validation && opts[:'source'] && !allowable_values.include?(opts[:'source'])
        fail ArgumentError, "invalid value for \"source\", must be one of #{allowable_values}"
      end
      allowable_values = ["channel_data"]
      if @api_client.config.client_side_validation && opts[:'include'] && !allowable_values.include?(opts[:'include'])
        fail ArgumentError, "invalid value for \"include\", must be one of #{allowable_values}"
      end
      allowable_values = ["booking", "vrbo"]
      if @api_client.config.client_side_validation && opts[:'channel'] && !allowable_values.include?(opts[:'channel'])
        fail ArgumentError, "invalid value for \"channel\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/availability'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'listing_ids'] = listing_ids
      query_params[:'from'] = from
      query_params[:'to'] = to
      query_params[:'number_of_days'] = opts[:'number_of_days'] if !opts[:'number_of_days'].nil?
      query_params[:'source'] = opts[:'source'] if !opts[:'source'].nil?
      query_params[:'room_level'] = opts[:'room_level'] if !opts[:'room_level'].nil?
      query_params[:'include'] = opts[:'include'] if !opts[:'include'].nil?
      query_params[:'hotel_id'] = opts[:'hotel_id'] if !opts[:'hotel_id'].nil?
      query_params[:'channel'] = opts[:'channel'] if !opts[:'channel'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'ListAvailability200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AvailabilityApi.list_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AvailabilityApi#list_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set prices, block or unblock dates
    # Writes the calendar for one property and pushes it to its connected channels — one write path: Repull's calendar is written and Repull's calendar service sends the change to every channel (or the ones `channels` names). A write that only changed our copy would leave the OTA calendars stale and eventually double-book a guest.  **One value set, or different values per night (`operations[]`).** The top-level fields apply to every date in `dates`. To give nights different values — a year of nightly prices, say — send `operations[]` in ONE call, on every channel: each operation has its own nights (`dates`, or `startDate` + `endDate`, inclusive) and its own `available`, `price`, `minNights`, `maxNights`, `closedToArrival`, `closedToDeparture`, `availableUnits`. `dates` entries may also be inclusive ranges (`2026-09-15:2026-09-20`). A night named by two operations takes the later one's values, field by field. Limits: at most 731 operations and 731 distinct nights per call (Airbnb refuses calendar writes spanning more); over either is `422 invalid_params` naming `operations` or `dates`, and nothing is written. With `operations`, every other field goes inside the operations (only `channels` stays at the top).  **How far ahead: 1,095 days.** Repull keeps every listing's calendar up to today + 1,095 days, the same for every channel: a write is stored and pushed for the nights up to that day. Nights after it are not written: the answer counts only the nights written (`dates`; `data.nights` on a Vrbo-only write) and `warning` says how many were left out, on every answer shape. A write whose nights are all later is `422 invalid_params` on `dates` and nothing is written. Send those nights once they come within 1,095 days. A channel's own booking window (how far ahead guests may book) is set on the channel and is separate.  **How each channel gets it.** Repull's calendar is written once and each connected channel gets ONE push for the whole write: Airbnb one calendar batch with every night's values; Booking.com up to 31 nights per request, the requests sent in parallel; Vrbo one calendar job (`queued`); Expedia the room type's nights, recomputed from all its units and sent by its rates & availability push shortly after, consecutive nights with equal values as one range (`queued`) — this is the Expedia write that holds, since the listing calendar is what every later push sends. `synced.channels[]` reports each listing on each channel (`accepted`, `queued`, `failed` with the channel's reason, or `skipped` with why) and `operations` how many operations were applied. `closedToArrival` and `closedToDeparture` reach Airbnb, Booking.com, Vrbo and Expedia. `maxNights` reaches Airbnb and Booking.com; Vrbo and Expedia take no per-night maximum stay.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  **Nights a reservation holds are not opened.** `available: true` (or `availableUnits` above 0) on a night a reservation holds leaves that night unchanged, on every channel, because a second guest could book it. Each such night is listed in `keptClosed` with the reservation, and `warning` is set; every other night is applied as asked. **Room types with several rooms are counted, not closed:** on a Booking.com room type that sells more than one room, `availableUnits` is the rooms to sell that night, and Repull sends at most the rooms left (the room count minus the bookings Repull holds for that night). A night with a booking therefore still takes a lower or equal count and is not listed in `keptClosed`; a higher count is sent as the rooms left. Channels without a room count for the listing (Vrbo, Airbnb without multi-unit) get the night open while at least one room is left. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).  **Limiting the push (`channels`).** `channels: [\"airbnb\", \"vrbo\", …]` sends the change to those channels only. Repull's calendar is still written, so the other channels get the new values on their next push. A `price` on such a write is the price those channels show (their markup is not added). A channel the listing is not on is refused before anything is written. Airbnb-only fields: `busySubtype` on a blocked night (`BLOCKED_BY_HOST`, the default, or `OUTSIDE_RESERVATION`), `notes`, and `minNights` / `maxNights` of -1 (back to the listing default, with `channels: [\"airbnb\"]` only); `availableUnits` on Airbnb multi-unit listings.  **Airbnb only (`channels: [\"airbnb\"]`)** answers as Airbnb's calendar write did: `{ success, keptClosed }`. Airbnb refuses calendar writes on a listing with no pricing model set: on a Full access connection Repull then sets STANDARD (Airbnb's default per-night model) once and the write goes through, with `pricingModelSet: \"STANDARD\"` and a `warning`; when that is not possible the answer is `422 airbnb_pricing_model_required`, whose `fix` is the call that sets the model. This replaces `PUT /v1/channels/airbnb/listings/{id}/availability` with `type: \"calendar\"`, which is now an alias of it.  **Vrbo only (`channels: [\"vrbo\"]`)** answers with the Vrbo calendar job: `202`, the `jobId` and a `Location` header (`GET /v1/availability/{propertyId}/jobs/{jobId}`). Fields: `available`, `price`, `minNights`, `closedToArrival`, `closedToDeparture`. This replaces `PUT /v1/channels/vrbo/listings/{id}/availability`, now an alias of it. Weekday prices and stay discounts: `PUT /v1/listings/{id}/base-rates`.  **One Booking.com rate plan.** With `ratePlanId` (`booking:<id>`) the write goes to that rate plan on Booking.com only — the write `PUT /v1/channels/booking/availability` makes, with the same answer under `rates` and `availability`: `price` or `occupancyPrices`, `minNights`, `maxNights`, `minNightsArrival`, `maxNightsArrival`, the advance booking window `minAdvanceRes` / `maxAdvanceRes` (`\"2D\"`, `\"12H\"`, `\"1D6H\"`, at most `\"360D\"`; `\"0D\"` removes it), `closedToArrival`, `closedToDeparture`, `available` / `closed` (stop-sell), `availableUnits` (rooms to sell), `currency` and `verify` (read back, default `true`). Rate-plan and per-occupancy values are Booking.com's own, so Repull's calendar is not changed by it. `occupancyPrices`, `minNightsArrival`, `maxNightsArrival`, `closed`, `currency` and `verify` need `ratePlanId`. A listing whose Booking.com room is not mapped answers `422 booking_room_not_mapped`, naming `POST /v1/channels/booking/listings/map`. Many listings and rate plans in one call: `PATCH /v1/availability/batch` with `items[]`. Occupancy rules (derived pricing) are on `PATCH /v1/listings/{id}/rate-plans/{ratePlanId}` (`occupancyRules`).  **One Expedia rate plan.** With `ratePlanId: \"expedia:<id>\"` (a plan of the listing's Expedia room type, from `GET /v1/listings/{id}/rate-plans`) the write goes to that plan in Partner Central only and is read back: `occupancyPrices` — a rate per guest count, from 1 to the room type's maximum — on a property that prices by occupancy (`pricingModel: occupancy_based` on the plan), or `price` on one that prices per day (`per_day`); plus `minNights` / `maxNights` (1–28), `closedToArrival`, `closedToDeparture` and `closed` / `available`. `occupancyPrices` on a per-day property, or `price` on an occupancy-based one, is `422 pricing_model_not_supported`, naming the property's `pricingModel` and how to switch. `availableUnits` (the room type's units come from the listing calendar), arrival-based stays, advance windows and `currency` are not Expedia rate-plan values (`422`). The answer has `applied` (`verified`, `mismatch` with the nights in `mismatches`, `partial`, `rejected`) and each range sent. Repull's calendar is not changed, so while the property's rates & availability sync is on the next push of those nights sends the calendar's values (`warning`).
    # @param property_id [Integer] 
    # @param update_availability_request [UpdateAvailabilityRequest] 
    # @param [Hash] opts the optional parameters
    # @return [UpdateAvailability200Response]
    def update_availability(property_id, update_availability_request, opts = {})
      data, _status_code, _headers = update_availability_with_http_info(property_id, update_availability_request, opts)
      data
    end

    # Set prices, block or unblock dates
    # Writes the calendar for one property and pushes it to its connected channels — one write path: Repull&#39;s calendar is written and Repull&#39;s calendar service sends the change to every channel (or the ones &#x60;channels&#x60; names). A write that only changed our copy would leave the OTA calendars stale and eventually double-book a guest.  **One value set, or different values per night (&#x60;operations[]&#x60;).** The top-level fields apply to every date in &#x60;dates&#x60;. To give nights different values — a year of nightly prices, say — send &#x60;operations[]&#x60; in ONE call, on every channel: each operation has its own nights (&#x60;dates&#x60;, or &#x60;startDate&#x60; + &#x60;endDate&#x60;, inclusive) and its own &#x60;available&#x60;, &#x60;price&#x60;, &#x60;minNights&#x60;, &#x60;maxNights&#x60;, &#x60;closedToArrival&#x60;, &#x60;closedToDeparture&#x60;, &#x60;availableUnits&#x60;. &#x60;dates&#x60; entries may also be inclusive ranges (&#x60;2026-09-15:2026-09-20&#x60;). A night named by two operations takes the later one&#39;s values, field by field. Limits: at most 731 operations and 731 distinct nights per call (Airbnb refuses calendar writes spanning more); over either is &#x60;422 invalid_params&#x60; naming &#x60;operations&#x60; or &#x60;dates&#x60;, and nothing is written. With &#x60;operations&#x60;, every other field goes inside the operations (only &#x60;channels&#x60; stays at the top).  **How far ahead: 1,095 days.** Repull keeps every listing&#39;s calendar up to today + 1,095 days, the same for every channel: a write is stored and pushed for the nights up to that day. Nights after it are not written: the answer counts only the nights written (&#x60;dates&#x60;; &#x60;data.nights&#x60; on a Vrbo-only write) and &#x60;warning&#x60; says how many were left out, on every answer shape. A write whose nights are all later is &#x60;422 invalid_params&#x60; on &#x60;dates&#x60; and nothing is written. Send those nights once they come within 1,095 days. A channel&#39;s own booking window (how far ahead guests may book) is set on the channel and is separate.  **How each channel gets it.** Repull&#39;s calendar is written once and each connected channel gets ONE push for the whole write: Airbnb one calendar batch with every night&#39;s values; Booking.com up to 31 nights per request, the requests sent in parallel; Vrbo one calendar job (&#x60;queued&#x60;); Expedia the room type&#39;s nights, recomputed from all its units and sent by its rates &amp; availability push shortly after, consecutive nights with equal values as one range (&#x60;queued&#x60;) — this is the Expedia write that holds, since the listing calendar is what every later push sends. &#x60;synced.channels[]&#x60; reports each listing on each channel (&#x60;accepted&#x60;, &#x60;queued&#x60;, &#x60;failed&#x60; with the channel&#39;s reason, or &#x60;skipped&#x60; with why) and &#x60;operations&#x60; how many operations were applied. &#x60;closedToArrival&#x60; and &#x60;closedToDeparture&#x60; reach Airbnb, Booking.com, Vrbo and Expedia. &#x60;maxNights&#x60; reaches Airbnb and Booking.com; Vrbo and Expedia take no per-night maximum stay.  Returns &#x60;403 listing_inactive&#x60; when the listing is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  **Nights a reservation holds are not opened.** &#x60;available: true&#x60; (or &#x60;availableUnits&#x60; above 0) on a night a reservation holds leaves that night unchanged, on every channel, because a second guest could book it. Each such night is listed in &#x60;keptClosed&#x60; with the reservation, and &#x60;warning&#x60; is set; every other night is applied as asked. **Room types with several rooms are counted, not closed:** on a Booking.com room type that sells more than one room, &#x60;availableUnits&#x60; is the rooms to sell that night, and Repull sends at most the rooms left (the room count minus the bookings Repull holds for that night). A night with a booking therefore still takes a lower or equal count and is not listed in &#x60;keptClosed&#x60;; a higher count is sent as the rooms left. Channels without a room count for the listing (Vrbo, Airbnb without multi-unit) get the night open while at least one room is left. To release a booked night, cancel the reservation: &#x60;POST /v1/reservations/{id}/cancel&#x60; (with &#x60;scope: \&quot;repull\&quot;&#x60; for a channel booking).  **Limiting the push (&#x60;channels&#x60;).** &#x60;channels: [\&quot;airbnb\&quot;, \&quot;vrbo\&quot;, …]&#x60; sends the change to those channels only. Repull&#39;s calendar is still written, so the other channels get the new values on their next push. A &#x60;price&#x60; on such a write is the price those channels show (their markup is not added). A channel the listing is not on is refused before anything is written. Airbnb-only fields: &#x60;busySubtype&#x60; on a blocked night (&#x60;BLOCKED_BY_HOST&#x60;, the default, or &#x60;OUTSIDE_RESERVATION&#x60;), &#x60;notes&#x60;, and &#x60;minNights&#x60; / &#x60;maxNights&#x60; of -1 (back to the listing default, with &#x60;channels: [\&quot;airbnb\&quot;]&#x60; only); &#x60;availableUnits&#x60; on Airbnb multi-unit listings.  **Airbnb only (&#x60;channels: [\&quot;airbnb\&quot;]&#x60;)** answers as Airbnb&#39;s calendar write did: &#x60;{ success, keptClosed }&#x60;. Airbnb refuses calendar writes on a listing with no pricing model set: on a Full access connection Repull then sets STANDARD (Airbnb&#39;s default per-night model) once and the write goes through, with &#x60;pricingModelSet: \&quot;STANDARD\&quot;&#x60; and a &#x60;warning&#x60;; when that is not possible the answer is &#x60;422 airbnb_pricing_model_required&#x60;, whose &#x60;fix&#x60; is the call that sets the model. This replaces &#x60;PUT /v1/channels/airbnb/listings/{id}/availability&#x60; with &#x60;type: \&quot;calendar\&quot;&#x60;, which is now an alias of it.  **Vrbo only (&#x60;channels: [\&quot;vrbo\&quot;]&#x60;)** answers with the Vrbo calendar job: &#x60;202&#x60;, the &#x60;jobId&#x60; and a &#x60;Location&#x60; header (&#x60;GET /v1/availability/{propertyId}/jobs/{jobId}&#x60;). Fields: &#x60;available&#x60;, &#x60;price&#x60;, &#x60;minNights&#x60;, &#x60;closedToArrival&#x60;, &#x60;closedToDeparture&#x60;. This replaces &#x60;PUT /v1/channels/vrbo/listings/{id}/availability&#x60;, now an alias of it. Weekday prices and stay discounts: &#x60;PUT /v1/listings/{id}/base-rates&#x60;.  **One Booking.com rate plan.** With &#x60;ratePlanId&#x60; (&#x60;booking:&lt;id&gt;&#x60;) the write goes to that rate plan on Booking.com only — the write &#x60;PUT /v1/channels/booking/availability&#x60; makes, with the same answer under &#x60;rates&#x60; and &#x60;availability&#x60;: &#x60;price&#x60; or &#x60;occupancyPrices&#x60;, &#x60;minNights&#x60;, &#x60;maxNights&#x60;, &#x60;minNightsArrival&#x60;, &#x60;maxNightsArrival&#x60;, the advance booking window &#x60;minAdvanceRes&#x60; / &#x60;maxAdvanceRes&#x60; (&#x60;\&quot;2D\&quot;&#x60;, &#x60;\&quot;12H\&quot;&#x60;, &#x60;\&quot;1D6H\&quot;&#x60;, at most &#x60;\&quot;360D\&quot;&#x60;; &#x60;\&quot;0D\&quot;&#x60; removes it), &#x60;closedToArrival&#x60;, &#x60;closedToDeparture&#x60;, &#x60;available&#x60; / &#x60;closed&#x60; (stop-sell), &#x60;availableUnits&#x60; (rooms to sell), &#x60;currency&#x60; and &#x60;verify&#x60; (read back, default &#x60;true&#x60;). Rate-plan and per-occupancy values are Booking.com&#39;s own, so Repull&#39;s calendar is not changed by it. &#x60;occupancyPrices&#x60;, &#x60;minNightsArrival&#x60;, &#x60;maxNightsArrival&#x60;, &#x60;closed&#x60;, &#x60;currency&#x60; and &#x60;verify&#x60; need &#x60;ratePlanId&#x60;. A listing whose Booking.com room is not mapped answers &#x60;422 booking_room_not_mapped&#x60;, naming &#x60;POST /v1/channels/booking/listings/map&#x60;. Many listings and rate plans in one call: &#x60;PATCH /v1/availability/batch&#x60; with &#x60;items[]&#x60;. Occupancy rules (derived pricing) are on &#x60;PATCH /v1/listings/{id}/rate-plans/{ratePlanId}&#x60; (&#x60;occupancyRules&#x60;).  **One Expedia rate plan.** With &#x60;ratePlanId: \&quot;expedia:&lt;id&gt;\&quot;&#x60; (a plan of the listing&#39;s Expedia room type, from &#x60;GET /v1/listings/{id}/rate-plans&#x60;) the write goes to that plan in Partner Central only and is read back: &#x60;occupancyPrices&#x60; — a rate per guest count, from 1 to the room type&#39;s maximum — on a property that prices by occupancy (&#x60;pricingModel: occupancy_based&#x60; on the plan), or &#x60;price&#x60; on one that prices per day (&#x60;per_day&#x60;); plus &#x60;minNights&#x60; / &#x60;maxNights&#x60; (1–28), &#x60;closedToArrival&#x60;, &#x60;closedToDeparture&#x60; and &#x60;closed&#x60; / &#x60;available&#x60;. &#x60;occupancyPrices&#x60; on a per-day property, or &#x60;price&#x60; on an occupancy-based one, is &#x60;422 pricing_model_not_supported&#x60;, naming the property&#39;s &#x60;pricingModel&#x60; and how to switch. &#x60;availableUnits&#x60; (the room type&#39;s units come from the listing calendar), arrival-based stays, advance windows and &#x60;currency&#x60; are not Expedia rate-plan values (&#x60;422&#x60;). The answer has &#x60;applied&#x60; (&#x60;verified&#x60;, &#x60;mismatch&#x60; with the nights in &#x60;mismatches&#x60;, &#x60;partial&#x60;, &#x60;rejected&#x60;) and each range sent. Repull&#39;s calendar is not changed, so while the property&#39;s rates &amp; availability sync is on the next push of those nights sends the calendar&#39;s values (&#x60;warning&#x60;).
    # @param property_id [Integer] 
    # @param update_availability_request [UpdateAvailabilityRequest] 
    # @param [Hash] opts the optional parameters
    # @return [Array<(UpdateAvailability200Response, Integer, Hash)>] UpdateAvailability200Response data, response status code and response headers
    def update_availability_with_http_info(property_id, update_availability_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AvailabilityApi.update_availability ...'
      end
      # verify the required parameter 'property_id' is set
      if @api_client.config.client_side_validation && property_id.nil?
        fail ArgumentError, "Missing the required parameter 'property_id' when calling AvailabilityApi.update_availability"
      end
      # verify the required parameter 'update_availability_request' is set
      if @api_client.config.client_side_validation && update_availability_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_availability_request' when calling AvailabilityApi.update_availability"
      end
      # resource path
      local_var_path = '/v1/availability/{propertyId}'.sub('{propertyId}', CGI.escape(property_id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_availability_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateAvailability200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AvailabilityApi.update_availability",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AvailabilityApi#update_availability\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Set the listing's base rates (Vrbo)
    # `startDate`, `endDate` (at most 3 years) and any of `nightlyRate` (one price), `weekdayPrices` (`{ sunday … saturday }`; `nightlyRates` is accepted), `weeklyDiscountPercent`, `monthlyDiscountPercent` (0–99). Written to Vrbo and read back. Nightly prices for every channel belong to `PUT /v1/availability/{propertyId}`, whose push to Vrbo may put back a price set here; use base rates for the weekday prices, the stay discounts and nights the calendar does not manage. Same Vrbo calls and the same answer as `/v1/channels/vrbo/listings/{id}/rates`. While the listing's calendar push is writing, the answer is `409 vrbo_calendar_busy` with `retry_after` and nothing is changed.
    # @param id [String] Repull listing id (numeric string) of a listing linked to Vrbo.
    # @param update_listing_base_rates_request [UpdateListingBaseRatesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :vrbo_listing_number The Vrbo listing number to work on, when the listing is linked to more than one Vrbo unit.
    # @option opts [String] :channel The channel whose base rates to read or write. Weekday base rates and stay discounts are Vrbo&#39;s; any other value is &#x60;422 channel_not_supported&#x60;. (default to 'vrbo')
    # @return [UpdateVrboListingRates200Response]
    def update_listing_base_rates(id, update_listing_base_rates_request, opts = {})
      data, _status_code, _headers = update_listing_base_rates_with_http_info(id, update_listing_base_rates_request, opts)
      data
    end

    # Set the listing&#39;s base rates (Vrbo)
    # &#x60;startDate&#x60;, &#x60;endDate&#x60; (at most 3 years) and any of &#x60;nightlyRate&#x60; (one price), &#x60;weekdayPrices&#x60; (&#x60;{ sunday … saturday }&#x60;; &#x60;nightlyRates&#x60; is accepted), &#x60;weeklyDiscountPercent&#x60;, &#x60;monthlyDiscountPercent&#x60; (0–99). Written to Vrbo and read back. Nightly prices for every channel belong to &#x60;PUT /v1/availability/{propertyId}&#x60;, whose push to Vrbo may put back a price set here; use base rates for the weekday prices, the stay discounts and nights the calendar does not manage. Same Vrbo calls and the same answer as &#x60;/v1/channels/vrbo/listings/{id}/rates&#x60;. While the listing&#39;s calendar push is writing, the answer is &#x60;409 vrbo_calendar_busy&#x60; with &#x60;retry_after&#x60; and nothing is changed.
    # @param id [String] Repull listing id (numeric string) of a listing linked to Vrbo.
    # @param update_listing_base_rates_request [UpdateListingBaseRatesRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :vrbo_listing_number The Vrbo listing number to work on, when the listing is linked to more than one Vrbo unit.
    # @option opts [String] :channel The channel whose base rates to read or write. Weekday base rates and stay discounts are Vrbo&#39;s; any other value is &#x60;422 channel_not_supported&#x60;. (default to 'vrbo')
    # @return [Array<(UpdateVrboListingRates200Response, Integer, Hash)>] UpdateVrboListingRates200Response data, response status code and response headers
    def update_listing_base_rates_with_http_info(id, update_listing_base_rates_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: AvailabilityApi.update_listing_base_rates ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling AvailabilityApi.update_listing_base_rates"
      end
      # verify the required parameter 'update_listing_base_rates_request' is set
      if @api_client.config.client_side_validation && update_listing_base_rates_request.nil?
        fail ArgumentError, "Missing the required parameter 'update_listing_base_rates_request' when calling AvailabilityApi.update_listing_base_rates"
      end
      allowable_values = ["vrbo"]
      if @api_client.config.client_side_validation && opts[:'channel'] && !allowable_values.include?(opts[:'channel'])
        fail ArgumentError, "invalid value for \"channel\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/listings/{id}/base-rates'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'vrboListingNumber'] = opts[:'vrbo_listing_number'] if !opts[:'vrbo_listing_number'].nil?
      query_params[:'channel'] = opts[:'channel'] if !opts[:'channel'].nil?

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(update_listing_base_rates_request)

      # return_type
      return_type = opts[:debug_return_type] || 'UpdateVrboListingRates200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"AvailabilityApi.update_listing_base_rates",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PUT, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: AvailabilityApi#update_listing_base_rates\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
