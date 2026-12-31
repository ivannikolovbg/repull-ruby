=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'cgi'

module Repull
  class ReservationsApi
    attr_accessor :api_client

    def initialize(api_client = ApiClient.default)
      @api_client = api_client
    end
    # Accept a booking request
    # Accept a pending Airbnb, Vrbo or Booking.com booking request — a reservation with status `pending` and `pendingReason: host_approval`, made on a listing without Instant Book. Find them with `GET /v1/reservations?status=pending`. Airbnb, Vrbo and Booking.com expire a request the host has not answered within 24 hours (`respondBy`).  The channel confirms asynchronously: the reservation’s status moves to confirmed, and a `reservation.updated` webhook fires, when the channel’s update lands (usually within seconds). The response reports what the channel was asked to do.  **Airbnb**, for listings connected to Airbnb directly, and **Vrbo**, where the request is answered on Vrbo itself (the same as `POST /v1/channels/vrbo/reservations/{code}`). **Booking.com** (Request to Book), on the official Booking.com connection only — a Booking.com Extranet login cannot answer requests. A request of type `RTB` is booked the moment it is accepted. One of type `INQUIRY` is not: accepting it gives the guest 24 hours to book, and until then the reservation stays `pending` with `pendingReason: guest_payment` (it reads `cancelled` / `statusDetail: request_expired` if the guest does not book in time). **Booking.com requires the host to see its non-discrimination notice every time they accept or decline a request**, so an app that offers these actions for Booking.com must show it next to the buttons: “By accepting or declining this request, you acknowledge that you are doing so in accordance with Booking.com’s [non-discrimination policy](https://partner.booking.com/en-gb/help/legal-security/policies-local-laws/non-discrimination-guidelines-when-accepting-or-declining).” (Booking.com Request to Book onboarding: https://developers.booking.com/connectivity/docs/request-to-book/onboarding.) Other channels have no request step (`422 channel_not_supported`).  **A request relayed by a PMS** (Guesty, Hostaway, …) is answered in that PMS, whatever channel it came from; a PMS whose API cannot answer requests returns `422 pms_write_unsupported` naming it (Hostaway today), and `GET /v1/connect/{provider}` → `capabilities.pms.reservations.respond` says so beforehand. The response then carries `pms`. A reservation that is not pending is refused before the channel is contacted (`409 reservation_not_pending`); one the channel says already moved on is `409 request_no_longer_pending`. Neither is worth retrying.  Takes no body.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of acting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx, a `429 airbnb_rate_limited` or a `403 connection_reauth_required` is not stored — nothing was done — so retrying with the same key reaches Airbnb again.
    # @param id [Integer] Repull reservation id (from &#x60;GET /v1/reservations?status&#x3D;pending&#x60;) — not the Airbnb confirmation code.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [AcceptReservationRequest200Response]
    def accept_reservation_request(id, opts = {})
      data, _status_code, _headers = accept_reservation_request_with_http_info(id, opts)
      data
    end

    # Accept a booking request
    # Accept a pending Airbnb, Vrbo or Booking.com booking request — a reservation with status &#x60;pending&#x60; and &#x60;pendingReason: host_approval&#x60;, made on a listing without Instant Book. Find them with &#x60;GET /v1/reservations?status&#x3D;pending&#x60;. Airbnb, Vrbo and Booking.com expire a request the host has not answered within 24 hours (&#x60;respondBy&#x60;).  The channel confirms asynchronously: the reservation’s status moves to confirmed, and a &#x60;reservation.updated&#x60; webhook fires, when the channel’s update lands (usually within seconds). The response reports what the channel was asked to do.  **Airbnb**, for listings connected to Airbnb directly, and **Vrbo**, where the request is answered on Vrbo itself (the same as &#x60;POST /v1/channels/vrbo/reservations/{code}&#x60;). **Booking.com** (Request to Book), on the official Booking.com connection only — a Booking.com Extranet login cannot answer requests. A request of type &#x60;RTB&#x60; is booked the moment it is accepted. One of type &#x60;INQUIRY&#x60; is not: accepting it gives the guest 24 hours to book, and until then the reservation stays &#x60;pending&#x60; with &#x60;pendingReason: guest_payment&#x60; (it reads &#x60;cancelled&#x60; / &#x60;statusDetail: request_expired&#x60; if the guest does not book in time). **Booking.com requires the host to see its non-discrimination notice every time they accept or decline a request**, so an app that offers these actions for Booking.com must show it next to the buttons: “By accepting or declining this request, you acknowledge that you are doing so in accordance with Booking.com’s [non-discrimination policy](https://partner.booking.com/en-gb/help/legal-security/policies-local-laws/non-discrimination-guidelines-when-accepting-or-declining).” (Booking.com Request to Book onboarding: https://developers.booking.com/connectivity/docs/request-to-book/onboarding.) Other channels have no request step (&#x60;422 channel_not_supported&#x60;).  **A request relayed by a PMS** (Guesty, Hostaway, …) is answered in that PMS, whatever channel it came from; a PMS whose API cannot answer requests returns &#x60;422 pms_write_unsupported&#x60; naming it (Hostaway today), and &#x60;GET /v1/connect/{provider}&#x60; → &#x60;capabilities.pms.reservations.respond&#x60; says so beforehand. The response then carries &#x60;pms&#x60;. A reservation that is not pending is refused before the channel is contacted (&#x60;409 reservation_not_pending&#x60;); one the channel says already moved on is &#x60;409 request_no_longer_pending&#x60;. Neither is worth retrying.  Takes no body.  Send &#x60;Idempotency-Key&#x60;: a repeat with the same key replays the first response instead of acting twice (a &#x60;409 idempotency_key_in_use&#x60; while the first is still running). A 5xx, a &#x60;429 airbnb_rate_limited&#x60; or a &#x60;403 connection_reauth_required&#x60; is not stored — nothing was done — so retrying with the same key reaches Airbnb again.
    # @param id [Integer] Repull reservation id (from &#x60;GET /v1/reservations?status&#x3D;pending&#x60;) — not the Airbnb confirmation code.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(AcceptReservationRequest200Response, Integer, Hash)>] AcceptReservationRequest200Response data, response status code and response headers
    def accept_reservation_request_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.accept_reservation_request ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.accept_reservation_request"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ReservationsApi.accept_reservation_request, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/reservations/{id}/accept'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      header_params[:'Idempotency-Key'] = opts[:'idempotency_key'] if !opts[:'idempotency_key'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'AcceptReservationRequest200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.accept_reservation_request",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#accept_reservation_request\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Cancel a reservation
    # Cancels a reservation where it lives.  - **A booking managed in a connected PMS** (Mews, Cloudbeds, Hostaway, Guesty, Beds24, BookingSync, Lodgify, Smoobu, Hospitable, iGMS): cancelled in the PMS, then read back, so Repull and the PMS agree. No cancellation fee is charged. Lodgify *declines* the booking rather than deleting it. **OwnerRez's API cannot cancel** — `422 pms_write_unsupported`; cancel it in OwnerRez. `GET /v1/listings/{id}` → `capabilities.reservations.cancel` says which applies. - **Direct, website or owner bookings**: cancelled in Repull — the nights are released and `reservation.cancelled` fires. - **A channel booking** (Airbnb, Booking.com, Vrbo, tiket.com and every other channel), including one that came in through a PMS: `409 reservation_owned_by_channel`. Cancel it on the channel; the cancellation reaches Repull with the next sync. - **An Airbnb booking with `reasonCode`** (Airbnb connected directly, full access): cancelled **on Airbnb, as the host**, with that reason (`calendar_conflict`, `maintenance_issue`, `unable_to_host`, `other`). **Airbnb’s host cancellation penalties apply.** Only a confirmed booking can be cancelled this way (a pending request is declined: `POST /v1/reservations/{id}/decline`). Airbnb confirms by notification: the reservation reads `cancelled` and `reservation.cancelled` fires when it lands. The response says `cancelledIn: \"airbnb\"`, `status: \"cancellation_requested\"` and `channelCancelled: true` (a read right after still shows the booking until Airbnb's notification lands). Other channels with `reasonCode`: `422 channel_not_supported`. Without `reasonCode` nothing changes from the rules above. - **`\"dryRun\": true`** changes nothing anywhere. It answers where the reservation would be cancelled (`wouldCancelIn`: `airbnb`, `pms` or `repull`) or the refusal the real call would get (`refusal`), the cancellation policy, and `payoutAtStake` — what the booking pays you now (Airbnb: from Airbnb’s current pricing snapshot). `hostPenalty` is always `null`: Airbnb does not preview the host cancellation penalty. - **A channel booking with `\"scope\": \"repull\"`** (any channel connected directly: Airbnb, Booking.com, Vrbo, tiket.com and every other channel): cancelled **in Repull only**. For a guest who asked to cancel when the channel has not processed it yet. The nights reopen on your **other** channels; the booking stays on its own channel (which keeps those nights closed) until the channel cancels it. Later syncs that still show the booking as confirmed do not bring it back. `reservation.cancelled` fires with `cancelledIn: \"repull\"`; when the channel cancels it too, one more `reservation.cancelled` fires with `cancelledIn: \"channel\"` and the nights open on that channel as well. `channelBooking` in the response says where the nights were released. Changed your mind, or the guest kept the stay? `POST /v1/reservations/{id}/confirm` reinstates it. Not available for a channel booking that came in through a PMS (the PMS runs those channels' availability), nor for a block imported from an iCal feed (Repull cannot tell which channel holds it).  Cancelling an already-cancelled reservation is not an error: the response carries `alreadyCancelled: true`.  PMS integrations other than Mews and Cloudbeds are verified against the vendor's API documentation only.  `X-Account-Id` restricts the reservation to one connected account. Returns `403 listing_inactive` when the listing is inactive.
    # @param id [Integer] Reservation id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @option opts [CancelReservationRequest] :cancel_reservation_request 
    # @return [CancelReservation200Response]
    def cancel_reservation(id, opts = {})
      data, _status_code, _headers = cancel_reservation_with_http_info(id, opts)
      data
    end

    # Cancel a reservation
    # Cancels a reservation where it lives.  - **A booking managed in a connected PMS** (Mews, Cloudbeds, Hostaway, Guesty, Beds24, BookingSync, Lodgify, Smoobu, Hospitable, iGMS): cancelled in the PMS, then read back, so Repull and the PMS agree. No cancellation fee is charged. Lodgify *declines* the booking rather than deleting it. **OwnerRez&#39;s API cannot cancel** — &#x60;422 pms_write_unsupported&#x60;; cancel it in OwnerRez. &#x60;GET /v1/listings/{id}&#x60; → &#x60;capabilities.reservations.cancel&#x60; says which applies. - **Direct, website or owner bookings**: cancelled in Repull — the nights are released and &#x60;reservation.cancelled&#x60; fires. - **A channel booking** (Airbnb, Booking.com, Vrbo, tiket.com and every other channel), including one that came in through a PMS: &#x60;409 reservation_owned_by_channel&#x60;. Cancel it on the channel; the cancellation reaches Repull with the next sync. - **An Airbnb booking with &#x60;reasonCode&#x60;** (Airbnb connected directly, full access): cancelled **on Airbnb, as the host**, with that reason (&#x60;calendar_conflict&#x60;, &#x60;maintenance_issue&#x60;, &#x60;unable_to_host&#x60;, &#x60;other&#x60;). **Airbnb’s host cancellation penalties apply.** Only a confirmed booking can be cancelled this way (a pending request is declined: &#x60;POST /v1/reservations/{id}/decline&#x60;). Airbnb confirms by notification: the reservation reads &#x60;cancelled&#x60; and &#x60;reservation.cancelled&#x60; fires when it lands. The response says &#x60;cancelledIn: \&quot;airbnb\&quot;&#x60;, &#x60;status: \&quot;cancellation_requested\&quot;&#x60; and &#x60;channelCancelled: true&#x60; (a read right after still shows the booking until Airbnb&#39;s notification lands). Other channels with &#x60;reasonCode&#x60;: &#x60;422 channel_not_supported&#x60;. Without &#x60;reasonCode&#x60; nothing changes from the rules above. - **&#x60;\&quot;dryRun\&quot;: true&#x60;** changes nothing anywhere. It answers where the reservation would be cancelled (&#x60;wouldCancelIn&#x60;: &#x60;airbnb&#x60;, &#x60;pms&#x60; or &#x60;repull&#x60;) or the refusal the real call would get (&#x60;refusal&#x60;), the cancellation policy, and &#x60;payoutAtStake&#x60; — what the booking pays you now (Airbnb: from Airbnb’s current pricing snapshot). &#x60;hostPenalty&#x60; is always &#x60;null&#x60;: Airbnb does not preview the host cancellation penalty. - **A channel booking with &#x60;\&quot;scope\&quot;: \&quot;repull\&quot;&#x60;** (any channel connected directly: Airbnb, Booking.com, Vrbo, tiket.com and every other channel): cancelled **in Repull only**. For a guest who asked to cancel when the channel has not processed it yet. The nights reopen on your **other** channels; the booking stays on its own channel (which keeps those nights closed) until the channel cancels it. Later syncs that still show the booking as confirmed do not bring it back. &#x60;reservation.cancelled&#x60; fires with &#x60;cancelledIn: \&quot;repull\&quot;&#x60;; when the channel cancels it too, one more &#x60;reservation.cancelled&#x60; fires with &#x60;cancelledIn: \&quot;channel\&quot;&#x60; and the nights open on that channel as well. &#x60;channelBooking&#x60; in the response says where the nights were released. Changed your mind, or the guest kept the stay? &#x60;POST /v1/reservations/{id}/confirm&#x60; reinstates it. Not available for a channel booking that came in through a PMS (the PMS runs those channels&#39; availability), nor for a block imported from an iCal feed (Repull cannot tell which channel holds it).  Cancelling an already-cancelled reservation is not an error: the response carries &#x60;alreadyCancelled: true&#x60;.  PMS integrations other than Mews and Cloudbeds are verified against the vendor&#39;s API documentation only.  &#x60;X-Account-Id&#x60; restricts the reservation to one connected account. Returns &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [Integer] Reservation id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @option opts [CancelReservationRequest] :cancel_reservation_request 
    # @return [Array<(CancelReservation200Response, Integer, Hash)>] CancelReservation200Response data, response status code and response headers
    def cancel_reservation_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.cancel_reservation ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.cancel_reservation"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ReservationsApi.cancel_reservation, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/reservations/{id}/cancel'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'X-Account-Id'] = opts[:'x_account_id'] if !opts[:'x_account_id'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'cancel_reservation_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'CancelReservation200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.cancel_reservation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#cancel_reservation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Confirm a reservation cancelled in Repull
    # Reinstates a reservation that was cancelled **in Repull**: a channel booking cancelled with `POST /v1/reservations/{id}/cancel` `{\"scope\":\"repull\"}` (Airbnb, Booking.com, Vrbo, tiket.com and every other channel), or a direct, website or owner booking cancelled in Repull. For when the guest kept the stay after all, or the cancellation was a mistake.  - The booking goes back to the status it had before the cancellation. - Its nights close again in Repull and on every connected channel (`channels` says where). - Channel syncs apply to it normally again: a later cancellation by the channel cancels it as usual. - `reservation.updated` fires with `previousAttributes.status: \"cancelled\"` and `confirmedIn: \"repull\"`.  **Refused, nothing changed:** - `409 reservation_dates_taken` — another booking now holds some of the nights; `conflicts` lists them. Confirming would double-book, and there is no override. - `409 reservation_not_confirmable` — the booking was not cancelled in Repull: the channel cancelled it (`reason: cancelled_by_channel`), the channel has cancelled it too since (`channel_cancelled_too`), or a PMS cancelled it — restore it in the PMS (`cancelled_in_pms`). Also a booking that is not cancelled and not confirmed, such as a booking request (`not_cancelled`; answer it with accept or decline).  Money is not re-charged: a refund made when it was cancelled stays refunded. Confirming a reservation that is already confirmed is not an error: the response carries `alreadyConfirmed: true`.  `X-Account-Id` restricts the reservation to one connected account. Returns `403 listing_inactive` when the listing is inactive.
    # @param id [Integer] Reservation id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @option opts [ConfirmReservationRequest] :confirm_reservation_request 
    # @return [ConfirmReservation200Response]
    def confirm_reservation(id, opts = {})
      data, _status_code, _headers = confirm_reservation_with_http_info(id, opts)
      data
    end

    # Confirm a reservation cancelled in Repull
    # Reinstates a reservation that was cancelled **in Repull**: a channel booking cancelled with &#x60;POST /v1/reservations/{id}/cancel&#x60; &#x60;{\&quot;scope\&quot;:\&quot;repull\&quot;}&#x60; (Airbnb, Booking.com, Vrbo, tiket.com and every other channel), or a direct, website or owner booking cancelled in Repull. For when the guest kept the stay after all, or the cancellation was a mistake.  - The booking goes back to the status it had before the cancellation. - Its nights close again in Repull and on every connected channel (&#x60;channels&#x60; says where). - Channel syncs apply to it normally again: a later cancellation by the channel cancels it as usual. - &#x60;reservation.updated&#x60; fires with &#x60;previousAttributes.status: \&quot;cancelled\&quot;&#x60; and &#x60;confirmedIn: \&quot;repull\&quot;&#x60;.  **Refused, nothing changed:** - &#x60;409 reservation_dates_taken&#x60; — another booking now holds some of the nights; &#x60;conflicts&#x60; lists them. Confirming would double-book, and there is no override. - &#x60;409 reservation_not_confirmable&#x60; — the booking was not cancelled in Repull: the channel cancelled it (&#x60;reason: cancelled_by_channel&#x60;), the channel has cancelled it too since (&#x60;channel_cancelled_too&#x60;), or a PMS cancelled it — restore it in the PMS (&#x60;cancelled_in_pms&#x60;). Also a booking that is not cancelled and not confirmed, such as a booking request (&#x60;not_cancelled&#x60;; answer it with accept or decline).  Money is not re-charged: a refund made when it was cancelled stays refunded. Confirming a reservation that is already confirmed is not an error: the response carries &#x60;alreadyConfirmed: true&#x60;.  &#x60;X-Account-Id&#x60; restricts the reservation to one connected account. Returns &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param id [Integer] Reservation id.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @option opts [ConfirmReservationRequest] :confirm_reservation_request 
    # @return [Array<(ConfirmReservation200Response, Integer, Hash)>] ConfirmReservation200Response data, response status code and response headers
    def confirm_reservation_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.confirm_reservation ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.confirm_reservation"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ReservationsApi.confirm_reservation, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/reservations/{id}/confirm'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'X-Account-Id'] = opts[:'x_account_id'] if !opts[:'x_account_id'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'confirm_reservation_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ConfirmReservation200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.confirm_reservation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#confirm_reservation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Create a reservation
    # Creates a reservation — in the listing's PMS when it has one, otherwise as a direct booking in Repull.  ### Where the booking is made  - **A listing managed in a connected PMS** (Mews, Cloudbeds, Hostaway, Guesty, Beds24, BookingSync, Lodgify, Smoobu, Hospitable, iGMS, OwnerRez, Track, CiiRUS): the booking is created **in the PMS first**, then recorded in Repull from the PMS's own record, so the next sync lands on the same confirmation code and nothing is duplicated. A booking is **never** created only in Repull for such a listing — the PMS would keep selling the dates. What the PMS cannot do is refused (`422 pms_write_unsupported`), never faked. The PMS checks availability: taken dates answer `409 pms_unavailable`. - **Any other listing**: a direct booking made in Repull, with everything that hangs off one — the guest, the conversation, the calendar block and the `reservation.created` fan-out that issues the door code and starts the messaging automations. Priced by the listing's own rates; **availability is NOT checked** (call `GET /v1/availability/{propertyId}` first if that matters).  `GET /v1/listings/{id}` → `capabilities.reservations` says which applies to a listing and exactly what it supports (`create`, `modify`, `cancel`, `quote`, `customPrice`, plus `notes`).  ### Fields by listing kind  | Field | PMS listing | Direct-booking listing | |---|---|---| | `listingId`, `checkIn`, `checkOut`, `guest`, `guestCount`, `adults`, `children` | ✓ | ✓ | | `status` | `confirmed` (default) or `tentative` | ✓ | | `totalPrice` | ✓ where `capabilities.reservations.customPrice`; otherwise the PMS prices the stay | `422 unsupported_field` (priced from the listing's rates) | | `notes`, `unitId`, `sendConfirmationEmail` | ✓ | `422 unsupported_field` | | `units`, `groupHoldId` | ✓ where `capabilities.reservations.multiUnit` / `groupHoldBooking` (Cloudbeds), else `422 pms_write_unsupported` | `422 pms_write_unsupported` | | `checkInTime`, `checkOutTime`, `currency`, `guestId` | `422 unsupported_field` (the PMS's own settings apply) | ✓ | | `platform` | `direct` or `website` (`owner` → `422 pms_write_unsupported`; block owner stays in the PMS) | `direct`, `website` or `owner` |  A field a listing cannot take is refused by name, never silently dropped. `platform` never accepts `airbnb` / `booking` / `vrbo`: those reservations are owned by the channel and arrive through sync.  ### Several units in one booking  Send `units` instead of (or with) `listingId`: one line per room type with how many units, the adults/children in EACH unit, and optionally a named unit (`unitId`, quantity 1). All lines must be in one property. The PMS makes ONE booking; Repull records each unit as its own reservation and returns them all in `reservations` (the first is also the top-level reservation). `groupHoldId` books against a group hold (`/v1/group-holds`). Changing or cancelling one unit of such a booking is done in the PMS (`409 pms_group_booking`). See the Multi-unit bookings, blocks & holds guide.  ### Per-PMS limits  | PMS | create | change | cancel | quote | `totalPrice` | Limits | |---|---|---|---|---|---|---| | Mews | ✓ | ✓ | ✓ | – | ✓ | — | | Cloudbeds | ✓ | ✓ | ✓ | – | – | Books at the rate plan's price. Several rooms in one booking via `units` (adults/children per room) and bookings against a group hold (`groupHoldId`); one room of a multi-room booking is changed or cancelled in Cloudbeds (`409 pms_group_booking`). | | Hostaway | ✓ | ✓ | ✓ | ✓ | ✓ | Direct-channel bookings only; a specific unit is refused; a date change keeps the booked total. | | Guesty | ✓ | ✓ | ✓ | ✓ | ✓ | Cancels direct and Vrbo bookings; other channel bookings are cancelled on the channel. | | Beds24 | ✓ | ✓ | ✓ | ✓ | ✓ | Needs the `write:bookings` scope; a multi-room property needs `unitId`. | | BookingSync | ✓ | ✓ | ✓ | ✓ | ✓ | Needs `bookings_write`; fees and taxes are not itemized; no guest email. | | Lodgify | ✓ | ✓ | ✓ (declines) | ✓ | ✓ | Cancel declines the booking; single-room bookings. | | Smoobu | ✓ | ✓ (no dates) | ✓ | ✓ | ✓ | Dates cannot be changed through Smoobu's API — cancel and rebook, or change them in Smoobu. | | Hospitable | ✓ | ✓ | ✓ | ✓ (Direct plan) | ✓ | Manual reservations only; needs `reservation:write`; adds no fees or taxes. | | iGMS | ✓ | ✓ | ✓ | – | ✓ (required) | iGMS direct bookings only; a price is required; no tentative holds. | | OwnerRez | ✓ | ✓ | – | ✓ | – | No cancel through OwnerRez's API; priced by the property's own rates; needs the `full` scope. | | Track | ✓ | ✓ | ✓ | ✓ | ✓ | Track decides Hold vs Confirmed from the property's channel mode; a set price on a Channel Key needs \"Allow Custom Pricing\"; a unit change needs `moveReasonId` on the connection; a date change re-prices at Track's current rates. | | CiiRUS | ✓ | ✓ | ✓ | ✓ | ✓ | A set price is the rent, with CiiRUS adding its taxes; no tentative holds. | | Streamline | off | – | – | ✓ | ✓ | Quotes use Streamline's own price. Creating bookings through Repull is not switched on yet (`422 pms_write_unsupported`); Streamline's API has no change or cancel — do those in Streamline. |  Every PMS except Cloudbeds refuses group bookings, and every vacation-rental PMS refuses to change or cancel a booking that came from a channel (Airbnb, Booking.com, Vrbo…) — that is done on the channel.  **Verification.** Mews and Cloudbeds were run end to end on their vendors' sandboxes. Every other PMS is **verified against the vendor's API documentation only** — no live account has been written to yet. `capabilities.reservations.verifiedAgainst` says which.  ### Idempotency  **Send `Idempotency-Key`.** A network timeout here is exactly the case it exists for. The key is also sent to the PMS as the booking's reference, so even a retry that reaches the PMS again finds the booking instead of making a second one (`409 pms_duplicate` with `existing`, or the existing booking returned). A completed answer is replayed with `Idempotency-Status: cached` and the PMS is not called again. `502 pms_error` (the PMS could not be reached) is NOT stored — retry with the same key. `502 reservation_created_in_pms_only` IS stored, unlike every other 5xx: the booking exists in the PMS and arrives with the next sync, so a retry replays that answer rather than booking twice.  ### Partial success  When the PMS created the booking but a follow-up step did not apply (for example the notes, or a tentative state), the response is still `201`, with `pms.partial: true` and the steps in `pms.failedSections`. The booking exists — do not create it again.  `X-Account-Id` restricts the listing to one connected account. Returns `403 listing_inactive` when the listing is inactive.
    # @param reservation_create_request [ReservationCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [ReservationCreateResponse]
    def create_reservation(reservation_create_request, opts = {})
      data, _status_code, _headers = create_reservation_with_http_info(reservation_create_request, opts)
      data
    end

    # Create a reservation
    # Creates a reservation — in the listing&#39;s PMS when it has one, otherwise as a direct booking in Repull.  ### Where the booking is made  - **A listing managed in a connected PMS** (Mews, Cloudbeds, Hostaway, Guesty, Beds24, BookingSync, Lodgify, Smoobu, Hospitable, iGMS, OwnerRez, Track, CiiRUS): the booking is created **in the PMS first**, then recorded in Repull from the PMS&#39;s own record, so the next sync lands on the same confirmation code and nothing is duplicated. A booking is **never** created only in Repull for such a listing — the PMS would keep selling the dates. What the PMS cannot do is refused (&#x60;422 pms_write_unsupported&#x60;), never faked. The PMS checks availability: taken dates answer &#x60;409 pms_unavailable&#x60;. - **Any other listing**: a direct booking made in Repull, with everything that hangs off one — the guest, the conversation, the calendar block and the &#x60;reservation.created&#x60; fan-out that issues the door code and starts the messaging automations. Priced by the listing&#39;s own rates; **availability is NOT checked** (call &#x60;GET /v1/availability/{propertyId}&#x60; first if that matters).  &#x60;GET /v1/listings/{id}&#x60; → &#x60;capabilities.reservations&#x60; says which applies to a listing and exactly what it supports (&#x60;create&#x60;, &#x60;modify&#x60;, &#x60;cancel&#x60;, &#x60;quote&#x60;, &#x60;customPrice&#x60;, plus &#x60;notes&#x60;).  ### Fields by listing kind  | Field | PMS listing | Direct-booking listing | |---|---|---| | &#x60;listingId&#x60;, &#x60;checkIn&#x60;, &#x60;checkOut&#x60;, &#x60;guest&#x60;, &#x60;guestCount&#x60;, &#x60;adults&#x60;, &#x60;children&#x60; | ✓ | ✓ | | &#x60;status&#x60; | &#x60;confirmed&#x60; (default) or &#x60;tentative&#x60; | ✓ | | &#x60;totalPrice&#x60; | ✓ where &#x60;capabilities.reservations.customPrice&#x60;; otherwise the PMS prices the stay | &#x60;422 unsupported_field&#x60; (priced from the listing&#39;s rates) | | &#x60;notes&#x60;, &#x60;unitId&#x60;, &#x60;sendConfirmationEmail&#x60; | ✓ | &#x60;422 unsupported_field&#x60; | | &#x60;units&#x60;, &#x60;groupHoldId&#x60; | ✓ where &#x60;capabilities.reservations.multiUnit&#x60; / &#x60;groupHoldBooking&#x60; (Cloudbeds), else &#x60;422 pms_write_unsupported&#x60; | &#x60;422 pms_write_unsupported&#x60; | | &#x60;checkInTime&#x60;, &#x60;checkOutTime&#x60;, &#x60;currency&#x60;, &#x60;guestId&#x60; | &#x60;422 unsupported_field&#x60; (the PMS&#39;s own settings apply) | ✓ | | &#x60;platform&#x60; | &#x60;direct&#x60; or &#x60;website&#x60; (&#x60;owner&#x60; → &#x60;422 pms_write_unsupported&#x60;; block owner stays in the PMS) | &#x60;direct&#x60;, &#x60;website&#x60; or &#x60;owner&#x60; |  A field a listing cannot take is refused by name, never silently dropped. &#x60;platform&#x60; never accepts &#x60;airbnb&#x60; / &#x60;booking&#x60; / &#x60;vrbo&#x60;: those reservations are owned by the channel and arrive through sync.  ### Several units in one booking  Send &#x60;units&#x60; instead of (or with) &#x60;listingId&#x60;: one line per room type with how many units, the adults/children in EACH unit, and optionally a named unit (&#x60;unitId&#x60;, quantity 1). All lines must be in one property. The PMS makes ONE booking; Repull records each unit as its own reservation and returns them all in &#x60;reservations&#x60; (the first is also the top-level reservation). &#x60;groupHoldId&#x60; books against a group hold (&#x60;/v1/group-holds&#x60;). Changing or cancelling one unit of such a booking is done in the PMS (&#x60;409 pms_group_booking&#x60;). See the Multi-unit bookings, blocks &amp; holds guide.  ### Per-PMS limits  | PMS | create | change | cancel | quote | &#x60;totalPrice&#x60; | Limits | |---|---|---|---|---|---|---| | Mews | ✓ | ✓ | ✓ | – | ✓ | — | | Cloudbeds | ✓ | ✓ | ✓ | – | – | Books at the rate plan&#39;s price. Several rooms in one booking via &#x60;units&#x60; (adults/children per room) and bookings against a group hold (&#x60;groupHoldId&#x60;); one room of a multi-room booking is changed or cancelled in Cloudbeds (&#x60;409 pms_group_booking&#x60;). | | Hostaway | ✓ | ✓ | ✓ | ✓ | ✓ | Direct-channel bookings only; a specific unit is refused; a date change keeps the booked total. | | Guesty | ✓ | ✓ | ✓ | ✓ | ✓ | Cancels direct and Vrbo bookings; other channel bookings are cancelled on the channel. | | Beds24 | ✓ | ✓ | ✓ | ✓ | ✓ | Needs the &#x60;write:bookings&#x60; scope; a multi-room property needs &#x60;unitId&#x60;. | | BookingSync | ✓ | ✓ | ✓ | ✓ | ✓ | Needs &#x60;bookings_write&#x60;; fees and taxes are not itemized; no guest email. | | Lodgify | ✓ | ✓ | ✓ (declines) | ✓ | ✓ | Cancel declines the booking; single-room bookings. | | Smoobu | ✓ | ✓ (no dates) | ✓ | ✓ | ✓ | Dates cannot be changed through Smoobu&#39;s API — cancel and rebook, or change them in Smoobu. | | Hospitable | ✓ | ✓ | ✓ | ✓ (Direct plan) | ✓ | Manual reservations only; needs &#x60;reservation:write&#x60;; adds no fees or taxes. | | iGMS | ✓ | ✓ | ✓ | – | ✓ (required) | iGMS direct bookings only; a price is required; no tentative holds. | | OwnerRez | ✓ | ✓ | – | ✓ | – | No cancel through OwnerRez&#39;s API; priced by the property&#39;s own rates; needs the &#x60;full&#x60; scope. | | Track | ✓ | ✓ | ✓ | ✓ | ✓ | Track decides Hold vs Confirmed from the property&#39;s channel mode; a set price on a Channel Key needs \&quot;Allow Custom Pricing\&quot;; a unit change needs &#x60;moveReasonId&#x60; on the connection; a date change re-prices at Track&#39;s current rates. | | CiiRUS | ✓ | ✓ | ✓ | ✓ | ✓ | A set price is the rent, with CiiRUS adding its taxes; no tentative holds. | | Streamline | off | – | – | ✓ | ✓ | Quotes use Streamline&#39;s own price. Creating bookings through Repull is not switched on yet (&#x60;422 pms_write_unsupported&#x60;); Streamline&#39;s API has no change or cancel — do those in Streamline. |  Every PMS except Cloudbeds refuses group bookings, and every vacation-rental PMS refuses to change or cancel a booking that came from a channel (Airbnb, Booking.com, Vrbo…) — that is done on the channel.  **Verification.** Mews and Cloudbeds were run end to end on their vendors&#39; sandboxes. Every other PMS is **verified against the vendor&#39;s API documentation only** — no live account has been written to yet. &#x60;capabilities.reservations.verifiedAgainst&#x60; says which.  ### Idempotency  **Send &#x60;Idempotency-Key&#x60;.** A network timeout here is exactly the case it exists for. The key is also sent to the PMS as the booking&#39;s reference, so even a retry that reaches the PMS again finds the booking instead of making a second one (&#x60;409 pms_duplicate&#x60; with &#x60;existing&#x60;, or the existing booking returned). A completed answer is replayed with &#x60;Idempotency-Status: cached&#x60; and the PMS is not called again. &#x60;502 pms_error&#x60; (the PMS could not be reached) is NOT stored — retry with the same key. &#x60;502 reservation_created_in_pms_only&#x60; IS stored, unlike every other 5xx: the booking exists in the PMS and arrives with the next sync, so a retry replays that answer rather than booking twice.  ### Partial success  When the PMS created the booking but a follow-up step did not apply (for example the notes, or a tentative state), the response is still &#x60;201&#x60;, with &#x60;pms.partial: true&#x60; and the steps in &#x60;pms.failedSections&#x60;. The booking exists — do not create it again.  &#x60;X-Account-Id&#x60; restricts the listing to one connected account. Returns &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param reservation_create_request [ReservationCreateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [Array<(ReservationCreateResponse, Integer, Hash)>] ReservationCreateResponse data, response status code and response headers
    def create_reservation_with_http_info(reservation_create_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.create_reservation ...'
      end
      # verify the required parameter 'reservation_create_request' is set
      if @api_client.config.client_side_validation && reservation_create_request.nil?
        fail ArgumentError, "Missing the required parameter 'reservation_create_request' when calling ReservationsApi.create_reservation"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ReservationsApi.create_reservation, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/reservations'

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
      header_params[:'X-Account-Id'] = opts[:'x_account_id'] if !opts[:'x_account_id'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(reservation_create_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ReservationCreateResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.create_reservation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#create_reservation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Decline a booking request
    # Decline a pending Airbnb, Vrbo or Booking.com booking request (a reservation with status `pending`; find them with `GET /v1/reservations?status=pending`).  `reason` is one of Airbnb’s own decline reasons — `dates_not_available`, `not_a_good_fit`, `waiting_for_better_reservation`, `not_comfortable` — or one of the older values (`listing_not_ready`, `different_dates_needed`, `spam`, `other`), which are still accepted and sent to Airbnb as the nearest of Airbnb’s (see `reason`). `message` is required: the channel sends it to the guest with the decline (Airbnb: at most 500 characters; Vrbo: 250; Booking.com: as a message in the request’s conversation). It is not defaulted — a canned message would put words in your mouth.  **Airbnb** also takes an optional private note, `messageToAirbnb` (at most 500 characters). Airbnb sees it; the guest never does. It is refused on other channels rather than dropped.  **Booking.com** takes the same reasons, each sent as Booking’s own rejection reason: `dates_not_available` and `different_dates_needed` → `DATES_NOT_AVAILABLE`; `not_a_good_fit`, `waiting_for_better_reservation` and `listing_not_ready` → `POLICY_DONT_FIT_NEEDS`; `not_comfortable` and `spam` → `NOT_COMFORTABLE`; `other` → `MISSING_INFORMATION`. Booking.com’s rejection carries no text to the guest, so `message` is posted to the guest in the request’s conversation. Official Booking.com connection only (an Extranet login cannot answer requests), and the host must see Booking.com’s non-discrimination notice when declining — see `POST /v1/reservations/{id}/accept`.  **Vrbo** has its own decline reasons: `dates_not_available` is sent as Vrbo’s “dates unavailable” (and blocks the dates, as Vrbo does); any other reason is refused with `422 invalid_params` pointing at `POST /v1/channels/vrbo/reservations/{code}`, which takes Vrbo’s reasons directly.  The channel confirms asynchronously; the reservation’s status moves, and `reservation.updated` fires, when its update lands. Same channel and status rules as `POST /v1/reservations/{id}/accept`.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of acting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx, a `429 airbnb_rate_limited` or a `403 connection_reauth_required` is not stored — nothing was done — so retrying with the same key reaches Airbnb again.
    # @param id [Integer] Repull reservation id (from &#x60;GET /v1/reservations?status&#x3D;pending&#x60;) — not the Airbnb confirmation code.
    # @param decline_reservation_request_request [DeclineReservationRequestRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [AcceptReservationRequest200Response]
    def decline_reservation_request(id, decline_reservation_request_request, opts = {})
      data, _status_code, _headers = decline_reservation_request_with_http_info(id, decline_reservation_request_request, opts)
      data
    end

    # Decline a booking request
    # Decline a pending Airbnb, Vrbo or Booking.com booking request (a reservation with status &#x60;pending&#x60;; find them with &#x60;GET /v1/reservations?status&#x3D;pending&#x60;).  &#x60;reason&#x60; is one of Airbnb’s own decline reasons — &#x60;dates_not_available&#x60;, &#x60;not_a_good_fit&#x60;, &#x60;waiting_for_better_reservation&#x60;, &#x60;not_comfortable&#x60; — or one of the older values (&#x60;listing_not_ready&#x60;, &#x60;different_dates_needed&#x60;, &#x60;spam&#x60;, &#x60;other&#x60;), which are still accepted and sent to Airbnb as the nearest of Airbnb’s (see &#x60;reason&#x60;). &#x60;message&#x60; is required: the channel sends it to the guest with the decline (Airbnb: at most 500 characters; Vrbo: 250; Booking.com: as a message in the request’s conversation). It is not defaulted — a canned message would put words in your mouth.  **Airbnb** also takes an optional private note, &#x60;messageToAirbnb&#x60; (at most 500 characters). Airbnb sees it; the guest never does. It is refused on other channels rather than dropped.  **Booking.com** takes the same reasons, each sent as Booking’s own rejection reason: &#x60;dates_not_available&#x60; and &#x60;different_dates_needed&#x60; → &#x60;DATES_NOT_AVAILABLE&#x60;; &#x60;not_a_good_fit&#x60;, &#x60;waiting_for_better_reservation&#x60; and &#x60;listing_not_ready&#x60; → &#x60;POLICY_DONT_FIT_NEEDS&#x60;; &#x60;not_comfortable&#x60; and &#x60;spam&#x60; → &#x60;NOT_COMFORTABLE&#x60;; &#x60;other&#x60; → &#x60;MISSING_INFORMATION&#x60;. Booking.com’s rejection carries no text to the guest, so &#x60;message&#x60; is posted to the guest in the request’s conversation. Official Booking.com connection only (an Extranet login cannot answer requests), and the host must see Booking.com’s non-discrimination notice when declining — see &#x60;POST /v1/reservations/{id}/accept&#x60;.  **Vrbo** has its own decline reasons: &#x60;dates_not_available&#x60; is sent as Vrbo’s “dates unavailable” (and blocks the dates, as Vrbo does); any other reason is refused with &#x60;422 invalid_params&#x60; pointing at &#x60;POST /v1/channels/vrbo/reservations/{code}&#x60;, which takes Vrbo’s reasons directly.  The channel confirms asynchronously; the reservation’s status moves, and &#x60;reservation.updated&#x60; fires, when its update lands. Same channel and status rules as &#x60;POST /v1/reservations/{id}/accept&#x60;.  Send &#x60;Idempotency-Key&#x60;: a repeat with the same key replays the first response instead of acting twice (a &#x60;409 idempotency_key_in_use&#x60; while the first is still running). A 5xx, a &#x60;429 airbnb_rate_limited&#x60; or a &#x60;403 connection_reauth_required&#x60; is not stored — nothing was done — so retrying with the same key reaches Airbnb again.
    # @param id [Integer] Repull reservation id (from &#x60;GET /v1/reservations?status&#x3D;pending&#x60;) — not the Airbnb confirmation code.
    # @param decline_reservation_request_request [DeclineReservationRequestRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @return [Array<(AcceptReservationRequest200Response, Integer, Hash)>] AcceptReservationRequest200Response data, response status code and response headers
    def decline_reservation_request_with_http_info(id, decline_reservation_request_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.decline_reservation_request ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.decline_reservation_request"
      end
      # verify the required parameter 'decline_reservation_request_request' is set
      if @api_client.config.client_side_validation && decline_reservation_request_request.nil?
        fail ArgumentError, "Missing the required parameter 'decline_reservation_request_request' when calling ReservationsApi.decline_reservation_request"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ReservationsApi.decline_reservation_request, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/reservations/{id}/decline'.sub('{id}', CGI.escape(id.to_s))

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
      post_body = opts[:debug_body] || @api_client.object_to_http_body(decline_reservation_request_request)

      # return_type
      return_type = opts[:debug_return_type] || 'AcceptReservationRequest200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.decline_reservation_request",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#decline_reservation_request\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get reservation details
    # Returns the full record for a single reservation, scoped to the authenticated workspace. Response shape is identical to a single row in `GET /v1/reservations` so SDK consumers can use the same type for both, plus `capabilities`: which reservation actions (accept, decline, cancel, report a no-show or an invalid card, change the stay, report misconduct) work on it right now, and the channel's time window for the window-bound ones. Returns **404** if the id does not exist OR belongs to a different workspace — the API never differentiates the two so caller can't enumerate other workspaces' ids.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Internal Repull reservation ID. The booking&#39;s channel number (an Airbnb code such as &#x60;HMABCD1234&#x60;, a Booking.com reservation number) is also accepted here, so &#x60;/v1/reservations/HMABCD1234&#x60; replaces &#x60;GET /v1/channels/airbnb/reservations/{code}&#x60;; typed SDKs can use &#x60;list_reservations&#x60; with &#x60;confirmation_code&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :include &#x60;channel_data&#x60; adds &#x60;channelData&#x60;: the booking as its channel describes it, from the same read as the channel&#39;s own endpoint. Airbnb: what &#x60;GET /v1/channels/airbnb/reservations/{code}&#x60; returns (stored; raw Airbnb status, Airbnb ids, account, payout). Booking.com: the reservation as Booking.com returns it, read live (a property connected through the Extranet login: Repull&#39;s stored copy). tiket.com: the rows of &#x60;GET /v1/channels/tiket/reservations&#x60; (one per room). Vrbo and Expedia: their live view (&#x60;GET /v1/channels/vrbo/reservations/{code}&#x60;, &#x60;GET /v1/channels/expedia/reservations/{code}&#x60;). &#x60;null&#x60; for a direct booking or a stay that came through a PMS. When a live read fails, &#x60;channelData&#x60; is &#x60;null&#x60; and &#x60;channelDataError&#x60; says why; the reservation is still returned.
    # @return [GetReservation200Response]
    def get_reservation(id, opts = {})
      data, _status_code, _headers = get_reservation_with_http_info(id, opts)
      data
    end

    # Get reservation details
    # Returns the full record for a single reservation, scoped to the authenticated workspace. Response shape is identical to a single row in &#x60;GET /v1/reservations&#x60; so SDK consumers can use the same type for both, plus &#x60;capabilities&#x60;: which reservation actions (accept, decline, cancel, report a no-show or an invalid card, change the stay, report misconduct) work on it right now, and the channel&#39;s time window for the window-bound ones. Returns **404** if the id does not exist OR belongs to a different workspace — the API never differentiates the two so caller can&#39;t enumerate other workspaces&#39; ids.  Returns &#x60;403 listing_inactive&#x60; when the listing this resolves to is inactive. An inactive listing&#39;s data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.
    # @param id [Integer] Internal Repull reservation ID. The booking&#39;s channel number (an Airbnb code such as &#x60;HMABCD1234&#x60;, a Booking.com reservation number) is also accepted here, so &#x60;/v1/reservations/HMABCD1234&#x60; replaces &#x60;GET /v1/channels/airbnb/reservations/{code}&#x60;; typed SDKs can use &#x60;list_reservations&#x60; with &#x60;confirmation_code&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [String] :include &#x60;channel_data&#x60; adds &#x60;channelData&#x60;: the booking as its channel describes it, from the same read as the channel&#39;s own endpoint. Airbnb: what &#x60;GET /v1/channels/airbnb/reservations/{code}&#x60; returns (stored; raw Airbnb status, Airbnb ids, account, payout). Booking.com: the reservation as Booking.com returns it, read live (a property connected through the Extranet login: Repull&#39;s stored copy). tiket.com: the rows of &#x60;GET /v1/channels/tiket/reservations&#x60; (one per room). Vrbo and Expedia: their live view (&#x60;GET /v1/channels/vrbo/reservations/{code}&#x60;, &#x60;GET /v1/channels/expedia/reservations/{code}&#x60;). &#x60;null&#x60; for a direct booking or a stay that came through a PMS. When a live read fails, &#x60;channelData&#x60; is &#x60;null&#x60; and &#x60;channelDataError&#x60; says why; the reservation is still returned.
    # @return [Array<(GetReservation200Response, Integer, Hash)>] GetReservation200Response data, response status code and response headers
    def get_reservation_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.get_reservation ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.get_reservation"
      end
      allowable_values = ["channel_data"]
      if @api_client.config.client_side_validation && opts[:'include'] && !allowable_values.include?(opts[:'include'])
        fail ArgumentError, "invalid value for \"include\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/reservations/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      return_type = opts[:debug_return_type] || 'GetReservation200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.get_reservation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#get_reservation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Summarize reservations for a period
    # Bookings, nights, revenue, payout, average nightly rate, occupancy and cancellations for a period, in one small response — optionally grouped by `month`, `listing` and/or `channel`. Use it for reporting instead of paging through `GET /v1/reservations`.  **Counting (`basis`):** `stay` (default) counts the nights that fall inside `from`–`to` and splits each reservation’s money across its nights, so a stay crossing the window or a month edge brings only its share. `check_in` and `booked` count whole reservations by their check-in or booking date.  **Pace (`as_of`):** keeps only what was on the books at the end of that day — booked by then and not yet cancelled. To compare the next three months with the same months last year like for like, ask for last year’s window with `as_of` set to today’s date one year ago.  Owner stays are reported apart and never count as revenue or occupancy. Pending requests are counted in `pending` only. Reservations on inactive listings are left out.
    # @param from [Date] First day of the period.
    # @param to [Date] Last day of the period (inclusive). At most 732 days after &#x60;from&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account Only the records of one connected account, as &#x60;provider:externalAccountId&#x60; — the pair from a webhook &#x60;account&#x60; block, &#x60;connect.session.completed&#x60;, or &#x60;GET /v1/connect/{provider}&#x60; → &#x60;accounts&#x60;. &#x60;externalAccountId&#x60; is the platform&#39;s own id (e.g. &#x60;airbnb:11110001&#x60;, &#x60;booking:12340004&#x60;, &#x60;booking_extranet:20123456&#x60;). The old Extranet / Vrbo login ids (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still work until 2027-02-12. A record belongs to an account when it is on that account&#39;s listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page.
    # @option opts [String] :basis Which date puts a reservation in the period: the nights stayed (&#x60;stay&#x60;), the check-in date, or the booking date. (default to 'stay')
    # @option opts [String] :group_by Up to two of &#x60;month&#x60;, &#x60;listing&#x60;, &#x60;channel&#x60;, comma-separated. Omit for totals only.
    # @option opts [Date] :as_of Count only what was on the books at the end of this day. A reservation cancelled without a reported cancellation date counts as cancelled.
    # @option opts [Integer] :listing_id One listing only.
    # @option opts [String] :platform One channel only.
    # @return [GetReservationSummary200Response]
    def get_reservation_summary(from, to, opts = {})
      data, _status_code, _headers = get_reservation_summary_with_http_info(from, to, opts)
      data
    end

    # Summarize reservations for a period
    # Bookings, nights, revenue, payout, average nightly rate, occupancy and cancellations for a period, in one small response — optionally grouped by &#x60;month&#x60;, &#x60;listing&#x60; and/or &#x60;channel&#x60;. Use it for reporting instead of paging through &#x60;GET /v1/reservations&#x60;.  **Counting (&#x60;basis&#x60;):** &#x60;stay&#x60; (default) counts the nights that fall inside &#x60;from&#x60;–&#x60;to&#x60; and splits each reservation’s money across its nights, so a stay crossing the window or a month edge brings only its share. &#x60;check_in&#x60; and &#x60;booked&#x60; count whole reservations by their check-in or booking date.  **Pace (&#x60;as_of&#x60;):** keeps only what was on the books at the end of that day — booked by then and not yet cancelled. To compare the next three months with the same months last year like for like, ask for last year’s window with &#x60;as_of&#x60; set to today’s date one year ago.  Owner stays are reported apart and never count as revenue or occupancy. Pending requests are counted in &#x60;pending&#x60; only. Reservations on inactive listings are left out.
    # @param from [Date] First day of the period.
    # @param to [Date] Last day of the period (inclusive). At most 732 days after &#x60;from&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account Only the records of one connected account, as &#x60;provider:externalAccountId&#x60; — the pair from a webhook &#x60;account&#x60; block, &#x60;connect.session.completed&#x60;, or &#x60;GET /v1/connect/{provider}&#x60; → &#x60;accounts&#x60;. &#x60;externalAccountId&#x60; is the platform&#39;s own id (e.g. &#x60;airbnb:11110001&#x60;, &#x60;booking:12340004&#x60;, &#x60;booking_extranet:20123456&#x60;). The old Extranet / Vrbo login ids (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still work until 2027-02-12. A record belongs to an account when it is on that account&#39;s listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page.
    # @option opts [String] :basis Which date puts a reservation in the period: the nights stayed (&#x60;stay&#x60;), the check-in date, or the booking date. (default to 'stay')
    # @option opts [String] :group_by Up to two of &#x60;month&#x60;, &#x60;listing&#x60;, &#x60;channel&#x60;, comma-separated. Omit for totals only.
    # @option opts [Date] :as_of Count only what was on the books at the end of this day. A reservation cancelled without a reported cancellation date counts as cancelled.
    # @option opts [Integer] :listing_id One listing only.
    # @option opts [String] :platform One channel only.
    # @return [Array<(GetReservationSummary200Response, Integer, Hash)>] GetReservationSummary200Response data, response status code and response headers
    def get_reservation_summary_with_http_info(from, to, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.get_reservation_summary ...'
      end
      # verify the required parameter 'from' is set
      if @api_client.config.client_side_validation && from.nil?
        fail ArgumentError, "Missing the required parameter 'from' when calling ReservationsApi.get_reservation_summary"
      end
      # verify the required parameter 'to' is set
      if @api_client.config.client_side_validation && to.nil?
        fail ArgumentError, "Missing the required parameter 'to' when calling ReservationsApi.get_reservation_summary"
      end
      allowable_values = ["stay", "check_in", "booked"]
      if @api_client.config.client_side_validation && opts[:'basis'] && !allowable_values.include?(opts[:'basis'])
        fail ArgumentError, "invalid value for \"basis\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/reservations/summary'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'from'] = from
      query_params[:'to'] = to
      query_params[:'account'] = opts[:'account'] if !opts[:'account'].nil?
      query_params[:'basis'] = opts[:'basis'] if !opts[:'basis'].nil?
      query_params[:'group_by'] = opts[:'group_by'] if !opts[:'group_by'].nil?
      query_params[:'as_of'] = opts[:'as_of'] if !opts[:'as_of'].nil?
      query_params[:'listing_id'] = opts[:'listing_id'] if !opts[:'listing_id'].nil?
      query_params[:'platform'] = opts[:'platform'] if !opts[:'platform'].nil?

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetReservationSummary200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.get_reservation_summary",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#get_reservation_summary\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Get a reservation's virtual card
    # The one-off virtual card a channel issued to pay for this booking — full number, expiry, security code, holder, the day it can be charged from and the amount — so you can charge it. For bookings the channel collects and pays by virtual card, such as **Expedia Collect**; also Booking.com bookings whose card is stored.  `paymentCollection.virtualCard.detailsAvailable` on `GET /v1/reservations/{id}` says beforehand whether a card is here, and `detailsUrl` is this path. The card is read-only and is never sent in webhooks or kept in your request logs.  Card details are delivered only to workspaces with **Card access** on (dashboard → Settings → Security; every member needs two-factor authentication): `403 card_access_disabled` otherwise. Returns **404** `not_found` when the reservation is not in this workspace, and **404** `virtual_card_not_found` when it has no card with its full details stored. `403 listing_inactive` when the reservation is on an inactive listing.
    # @param id [Integer] The Repull reservation id (&#x60;id&#x60; from &#x60;GET /v1/reservations&#x60;).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [GetReservationVirtualCard200Response]
    def get_reservation_virtual_card(id, opts = {})
      data, _status_code, _headers = get_reservation_virtual_card_with_http_info(id, opts)
      data
    end

    # Get a reservation&#39;s virtual card
    # The one-off virtual card a channel issued to pay for this booking — full number, expiry, security code, holder, the day it can be charged from and the amount — so you can charge it. For bookings the channel collects and pays by virtual card, such as **Expedia Collect**; also Booking.com bookings whose card is stored.  &#x60;paymentCollection.virtualCard.detailsAvailable&#x60; on &#x60;GET /v1/reservations/{id}&#x60; says beforehand whether a card is here, and &#x60;detailsUrl&#x60; is this path. The card is read-only and is never sent in webhooks or kept in your request logs.  Card details are delivered only to workspaces with **Card access** on (dashboard → Settings → Security; every member needs two-factor authentication): &#x60;403 card_access_disabled&#x60; otherwise. Returns **404** &#x60;not_found&#x60; when the reservation is not in this workspace, and **404** &#x60;virtual_card_not_found&#x60; when it has no card with its full details stored. &#x60;403 listing_inactive&#x60; when the reservation is on an inactive listing.
    # @param id [Integer] The Repull reservation id (&#x60;id&#x60; from &#x60;GET /v1/reservations&#x60;).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [Array<(GetReservationVirtualCard200Response, Integer, Hash)>] GetReservationVirtualCard200Response data, response status code and response headers
    def get_reservation_virtual_card_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.get_reservation_virtual_card ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.get_reservation_virtual_card"
      end
      # resource path
      local_var_path = '/v1/reservations/{id}/virtual-card'.sub('{id}', CGI.escape(id.to_s))

      # query parameters
      query_params = opts[:query_params] || {}

      # header parameters
      header_params = opts[:header_params] || {}
      # HTTP header 'Accept' (if needed)
      header_params['Accept'] = @api_client.select_header_accept(['application/json']) unless header_params['Accept']
      header_params[:'X-Account-Id'] = opts[:'x_account_id'] if !opts[:'x_account_id'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body]

      # return_type
      return_type = opts[:debug_return_type] || 'GetReservationVirtualCard200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.get_reservation_virtual_card",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#get_reservation_virtual_card\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List guest misconduct categories
    # Booking.com's guest misconduct categories, with their subcategories and the extra fields a category takes (the property-damage category takes `damage` on `POST /v1/reservations/{id}/guest-misconduct`). The list is Booking.com's and the same for every property; Repull reads it from Booking.com at most once a day (`fetchedAt`).  `?channel=expedia`: Expedia's categories (Partner Central's \"Report this guest\" dialog) — `violated_policies`, `drug_activity`, `aggressive_behavior`, `damaged_property`, `fraud` — with no subcategories or extra fields, and `fetchedAt: null` (the list is fixed, not read live).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel Whose categories: &#x60;booking&#x60; (default) or &#x60;expedia&#x60;. (default to 'booking')
    # @return [ListGuestMisconductCategories200Response]
    def list_guest_misconduct_categories(opts = {})
      data, _status_code, _headers = list_guest_misconduct_categories_with_http_info(opts)
      data
    end

    # List guest misconduct categories
    # Booking.com&#39;s guest misconduct categories, with their subcategories and the extra fields a category takes (the property-damage category takes &#x60;damage&#x60; on &#x60;POST /v1/reservations/{id}/guest-misconduct&#x60;). The list is Booking.com&#39;s and the same for every property; Repull reads it from Booking.com at most once a day (&#x60;fetchedAt&#x60;).  &#x60;?channel&#x3D;expedia&#x60;: Expedia&#39;s categories (Partner Central&#39;s \&quot;Report this guest\&quot; dialog) — &#x60;violated_policies&#x60;, &#x60;drug_activity&#x60;, &#x60;aggressive_behavior&#x60;, &#x60;damaged_property&#x60;, &#x60;fraud&#x60; — with no subcategories or extra fields, and &#x60;fetchedAt: null&#x60; (the list is fixed, not read live).
    # @param [Hash] opts the optional parameters
    # @option opts [String] :channel Whose categories: &#x60;booking&#x60; (default) or &#x60;expedia&#x60;. (default to 'booking')
    # @return [Array<(ListGuestMisconductCategories200Response, Integer, Hash)>] ListGuestMisconductCategories200Response data, response status code and response headers
    def list_guest_misconduct_categories_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.list_guest_misconduct_categories ...'
      end
      allowable_values = ["booking", "expedia"]
      if @api_client.config.client_side_validation && opts[:'channel'] && !allowable_values.include?(opts[:'channel'])
        fail ArgumentError, "invalid value for \"channel\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/reservations/guest-misconduct-categories'

      # query parameters
      query_params = opts[:query_params] || {}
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
      return_type = opts[:debug_return_type] || 'ListGuestMisconductCategories200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.list_guest_misconduct_categories",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#list_guest_misconduct_categories\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # List reservations
    # Cursor-paginated list of reservations across all connected PMS platforms. Filter by platform, status, listing, or check-in date range.  **Pagination:** Walk pages with `?cursor=` — pass `pagination.nextCursor` from one response back as `?cursor=` on the next request. Stop when `pagination.hasMore` is `false`. `limit` defaults to 50, max 100; requesting more returns 422 (no silent truncation).  `?offset=` is also accepted as a first-class alias for shallow paging (0..10000) — see the `offset` parameter below. Mutually exclusive with `cursor`. For deep pagination cursor remains O(1) per page; offset > 10000 returns 422 with a docs link.  **Incremental sync (only changes since last poll):** pass `?updated_since=<ISO8601>` to receive only reservations amended, cancelled, or created at or after that instant — no full re-walk. Each row carries `updatedAt`; the last row of the final page is your next watermark. Note that `updated_since` changes the page ordering to `updatedAt ASC, id ASC` (and the cursor with it) so mid-walk amendments cannot be skipped — see the parameter description for the full contract.  Reservations on inactive listings are left out (counts and cursors included); they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (`listing_id`) returns `403 listing_inactive`.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account Only the records of one connected account, as &#x60;provider:externalAccountId&#x60; — the pair from a webhook &#x60;account&#x60; block, &#x60;connect.session.completed&#x60;, or &#x60;GET /v1/connect/{provider}&#x60; → &#x60;accounts&#x60;. &#x60;externalAccountId&#x60; is the platform&#39;s own id (e.g. &#x60;airbnb:11110001&#x60;, &#x60;booking:12340004&#x60;, &#x60;booking_extranet:20123456&#x60;). The old Extranet / Vrbo login ids (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still work until 2027-02-12. A record belongs to an account when it is on that account&#39;s listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page.
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [Integer] :limit Page size (max 100). Requests over the cap return 422. (default to 50)
    # @option opts [String] :cursor Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [String] :platform Filter by booking platform
    # @option opts [String] :status Filter by lifecycle status. Airbnb&#39;s own status names are accepted too, so a filter moved from &#x60;GET /v1/channels/airbnb/reservations&#x60; keeps working: &#x60;accepted&#x60; (&#x3D; &#x60;confirmed&#x60;), &#x60;denied&#x60; (the host declined the request), &#x60;request_voided&#x60;, &#x60;expired&#x60; (a request nobody answered in time) and &#x60;failed_verification&#x60;. **Case-insensitive** — &#x60;confirmed&#x60;, &#x60;Confirmed&#x60;, and &#x60;CONFIRMED&#x60; all match. Each public value expands to the full set of internal sub-states server-side: &#x60;confirmed&#x60; matches &#x60;accept&#x60;/&#x60;confirmed&#x60;/&#x60;modified&#x60;, &#x60;cancelled&#x60; matches every cancellation sub-state (&#x60;cancelled_by_host&#x60;, &#x60;declined&#x60;, &#x60;expired&#x60;, etc.), &#x60;pending&#x60; covers three different situations, told apart by &#x60;pendingReason&#x60; on each reservation: a booking **request** awaiting the host (&#x60;host_approval&#x60; — answer it with &#x60;POST /v1/reservations/{id}/accept&#x60; or &#x60;/decline&#x60; before its &#x60;respondBy&#x60;), and a booking Airbnb is holding for the guest to pay (&#x60;guest_payment&#x60;) or to complete identity verification (&#x60;guest_verification&#x60;), which need no action from the host. &#x60;completed&#x60; is a derived state — combine &#x60;status&#x3D;confirmed&#x60; with &#x60;check_out_before&#x3D;&lt;today&gt;&#x60; to filter for past stays. &#x60;pending&#x60; lists only bookings that can still go ahead: a request the channel already let lapse (Airbnb expires a request 24 hours after the guest asks) and any pending booking whose check-in date has passed are left out and appear under &#x60;cancelled&#x60; with &#x60;statusDetail: \&quot;request_expired\&quot;&#x60; instead. The stored record is not changed — this is derived when you read it. Airbnb **inquiries** (questions before booking) are not reservations: list them with &#x60;GET /v1/inquiries&#x60;.
    # @option opts [Integer] :listing_id Filter to a single listing
    # @option opts [Date] :check_in_after Check-in date &gt;&#x3D; this value
    # @option opts [Date] :check_in_before Check-in date &lt;&#x3D; this value
    # @option opts [Date] :check_out_after Check-out date &gt;&#x3D; this value
    # @option opts [Date] :check_out_before Check-out date &lt;&#x3D; this value
    # @option opts [Date] :check_in_from Deprecated alias for &#x60;check_in_after&#x60;.
    # @option opts [Date] :check_in_to Deprecated alias for &#x60;check_in_before&#x60;.
    # @option opts [Date] :check_in_after2 Use &#x60;check_in_after&#x60; (snake_case) instead.
    # @option opts [Date] :check_in_before2 Use &#x60;check_in_before&#x60; (snake_case) instead.
    # @option opts [Date] :check_out_after2 Use &#x60;check_out_after&#x60; (snake_case) instead.
    # @option opts [Date] :check_out_before2 Use &#x60;check_out_before&#x60; (snake_case) instead.
    # @option opts [String] :confirmation_code One booking by its channel number: an Airbnb confirmation code, a Booking.com reservation number (also matched as the canonical number of a Booking.com booking imported through the Extranet), a Vrbo or Expedia confirmation. Replaces &#x60;GET /v1/channels/{channel}/reservations/{code}&#x60;.
    # @option opts [String] :confirmation_code2 Use &#x60;confirmation_code&#x60; (snake_case) instead.
    # @option opts [String] :airbnb_listing_id Airbnb&#39;s own listing id: the Airbnb bookings of the listing linked to it. This is what &#x60;listing_id&#x60; meant on &#x60;GET /v1/channels/airbnb/reservations&#x60;; here &#x60;listing_id&#x60; is the Repull listing id. An Airbnb id not linked in this workspace returns an empty page.
    # @option opts [String] :include &#x60;channel_data&#x60; adds &#x60;channelData&#x60; to each row: the booking as its channel describes it, from Repull&#39;s stored copy — for Airbnb the row &#x60;GET /v1/channels/airbnb/reservations&#x60; returns (raw Airbnb status, Airbnb listing and guest ids, account, payout), for tiket.com the rows of &#x60;GET /v1/channels/tiket/reservations&#x60; (one per room). Other rows carry &#x60;channelData: null&#x60; on the list; &#x60;GET /v1/reservations/{id}?include&#x3D;channel_data&#x60; also reads Booking.com, Vrbo and Expedia live.
    # @option opts [Date] :start_date Alias for &#x60;check_in_after&#x60;, the name &#x60;GET /v1/channels/airbnb/reservations&#x60; takes. Use &#x60;check_in_after&#x60;.
    # @option opts [Date] :end_date Alias for &#x60;check_in_before&#x60;, the name &#x60;GET /v1/channels/airbnb/reservations&#x60; takes. Use &#x60;check_in_before&#x60;.
    # @option opts [Time] :updated_since Incremental sync: return only records whose &#x60;updatedAt&#x60; is at or after this instant. This is the only filter on record **mutation** time — every &#x60;check_*&#x60; filter targets guest **stay** dates.  **Accepted formats.** ISO 8601, with &#x60;Z&#x60; or a numeric offset — both work: - &#x60;2026-08-01T00:00:00Z&#x60; - &#x60;2026-08-01T00:00:00.123Z&#x60; - &#x60;2026-08-01T00:00:00+00:00&#x60; - &#x60;2026-08-01T02:30:00-07:00&#x60; (offset colon optional: &#x60;-0700&#x60;) - &#x60;2026-08-01T00:00&#x60; (seconds optional) - &#x60;2026-08-01T00:00:00&#x60; — no zone designator, interpreted as **UTC** - &#x60;2026-08-01&#x60; — date only, means midnight UTC  Anything else returns 422 &#x60;invalid_params&#x60; naming the field; the value is never silently ignored.  **Ordering changes when you pass this.** Results are ordered &#x60;updatedAt ASC, id ASC&#x60; (instead of the endpoint default) and the cursor keys on the same pair. That is required for correctness: under the default ordering a record amended mid-walk can move behind the cursor and never be emitted — which is exactly the event you are polling for. Ascending mutation time is monotonic with the cursor, so anything touched during a walk resurfaces later in it or on the next poll.  **Cursors are not interchangeable between the two orderings.** Keep &#x60;updated_since&#x60; on every page of an incremental walk; replaying a cursor from the other ordering returns 422 rather than a page that silently skips rows.  **Watermark.** The bound is inclusive (&#x60;updatedAt &gt;&#x3D; value&#x60;), so the last row of the final page is the watermark for the next poll — re-polling with it re-emits that row. Delivery is at-least-once; upsert by &#x60;id&#x60;.
    # @option opts [Boolean] :include_total When &#x60;true&#x60; (default), the response&#39;s &#x60;pagination.total&#x60; carries the count of rows matching the current filter, across all pages. Pass &#x60;false&#x60; to skip the count for very large workspaces where the per-page COUNT(*) cost matters. (default to true)
    # @return [ReservationListResponse]
    def list_reservations(opts = {})
      data, _status_code, _headers = list_reservations_with_http_info(opts)
      data
    end

    # List reservations
    # Cursor-paginated list of reservations across all connected PMS platforms. Filter by platform, status, listing, or check-in date range.  **Pagination:** Walk pages with &#x60;?cursor&#x3D;&#x60; — pass &#x60;pagination.nextCursor&#x60; from one response back as &#x60;?cursor&#x3D;&#x60; on the next request. Stop when &#x60;pagination.hasMore&#x60; is &#x60;false&#x60;. &#x60;limit&#x60; defaults to 50, max 100; requesting more returns 422 (no silent truncation).  &#x60;?offset&#x3D;&#x60; is also accepted as a first-class alias for shallow paging (0..10000) — see the &#x60;offset&#x60; parameter below. Mutually exclusive with &#x60;cursor&#x60;. For deep pagination cursor remains O(1) per page; offset &gt; 10000 returns 422 with a docs link.  **Incremental sync (only changes since last poll):** pass &#x60;?updated_since&#x3D;&lt;ISO8601&gt;&#x60; to receive only reservations amended, cancelled, or created at or after that instant — no full re-walk. Each row carries &#x60;updatedAt&#x60;; the last row of the final page is your next watermark. Note that &#x60;updated_since&#x60; changes the page ordering to &#x60;updatedAt ASC, id ASC&#x60; (and the cursor with it) so mid-walk amendments cannot be skipped — see the parameter description for the full contract.  Reservations on inactive listings are left out (counts and cursors included); they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (&#x60;listing_id&#x60;) returns &#x60;403 listing_inactive&#x60;.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :account Only the records of one connected account, as &#x60;provider:externalAccountId&#x60; — the pair from a webhook &#x60;account&#x60; block, &#x60;connect.session.completed&#x60;, or &#x60;GET /v1/connect/{provider}&#x60; → &#x60;accounts&#x60;. &#x60;externalAccountId&#x60; is the platform&#39;s own id (e.g. &#x60;airbnb:11110001&#x60;, &#x60;booking:12340004&#x60;, &#x60;booking_extranet:20123456&#x60;). The old Extranet / Vrbo login ids (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still work until 2027-02-12. A record belongs to an account when it is on that account&#39;s listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page.
    # @option opts [String] :x_schema Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;.
    # @option opts [Integer] :limit Page size (max 100). Requests over the cap return 422. (default to 50)
    # @option opts [String] :cursor Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page.
    # @option opts [Integer] :offset First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. (default to 0)
    # @option opts [String] :platform Filter by booking platform
    # @option opts [String] :status Filter by lifecycle status. Airbnb&#39;s own status names are accepted too, so a filter moved from &#x60;GET /v1/channels/airbnb/reservations&#x60; keeps working: &#x60;accepted&#x60; (&#x3D; &#x60;confirmed&#x60;), &#x60;denied&#x60; (the host declined the request), &#x60;request_voided&#x60;, &#x60;expired&#x60; (a request nobody answered in time) and &#x60;failed_verification&#x60;. **Case-insensitive** — &#x60;confirmed&#x60;, &#x60;Confirmed&#x60;, and &#x60;CONFIRMED&#x60; all match. Each public value expands to the full set of internal sub-states server-side: &#x60;confirmed&#x60; matches &#x60;accept&#x60;/&#x60;confirmed&#x60;/&#x60;modified&#x60;, &#x60;cancelled&#x60; matches every cancellation sub-state (&#x60;cancelled_by_host&#x60;, &#x60;declined&#x60;, &#x60;expired&#x60;, etc.), &#x60;pending&#x60; covers three different situations, told apart by &#x60;pendingReason&#x60; on each reservation: a booking **request** awaiting the host (&#x60;host_approval&#x60; — answer it with &#x60;POST /v1/reservations/{id}/accept&#x60; or &#x60;/decline&#x60; before its &#x60;respondBy&#x60;), and a booking Airbnb is holding for the guest to pay (&#x60;guest_payment&#x60;) or to complete identity verification (&#x60;guest_verification&#x60;), which need no action from the host. &#x60;completed&#x60; is a derived state — combine &#x60;status&#x3D;confirmed&#x60; with &#x60;check_out_before&#x3D;&lt;today&gt;&#x60; to filter for past stays. &#x60;pending&#x60; lists only bookings that can still go ahead: a request the channel already let lapse (Airbnb expires a request 24 hours after the guest asks) and any pending booking whose check-in date has passed are left out and appear under &#x60;cancelled&#x60; with &#x60;statusDetail: \&quot;request_expired\&quot;&#x60; instead. The stored record is not changed — this is derived when you read it. Airbnb **inquiries** (questions before booking) are not reservations: list them with &#x60;GET /v1/inquiries&#x60;.
    # @option opts [Integer] :listing_id Filter to a single listing
    # @option opts [Date] :check_in_after Check-in date &gt;&#x3D; this value
    # @option opts [Date] :check_in_before Check-in date &lt;&#x3D; this value
    # @option opts [Date] :check_out_after Check-out date &gt;&#x3D; this value
    # @option opts [Date] :check_out_before Check-out date &lt;&#x3D; this value
    # @option opts [Date] :check_in_from Deprecated alias for &#x60;check_in_after&#x60;.
    # @option opts [Date] :check_in_to Deprecated alias for &#x60;check_in_before&#x60;.
    # @option opts [Date] :check_in_after2 Use &#x60;check_in_after&#x60; (snake_case) instead.
    # @option opts [Date] :check_in_before2 Use &#x60;check_in_before&#x60; (snake_case) instead.
    # @option opts [Date] :check_out_after2 Use &#x60;check_out_after&#x60; (snake_case) instead.
    # @option opts [Date] :check_out_before2 Use &#x60;check_out_before&#x60; (snake_case) instead.
    # @option opts [String] :confirmation_code One booking by its channel number: an Airbnb confirmation code, a Booking.com reservation number (also matched as the canonical number of a Booking.com booking imported through the Extranet), a Vrbo or Expedia confirmation. Replaces &#x60;GET /v1/channels/{channel}/reservations/{code}&#x60;.
    # @option opts [String] :confirmation_code2 Use &#x60;confirmation_code&#x60; (snake_case) instead.
    # @option opts [String] :airbnb_listing_id Airbnb&#39;s own listing id: the Airbnb bookings of the listing linked to it. This is what &#x60;listing_id&#x60; meant on &#x60;GET /v1/channels/airbnb/reservations&#x60;; here &#x60;listing_id&#x60; is the Repull listing id. An Airbnb id not linked in this workspace returns an empty page.
    # @option opts [String] :include &#x60;channel_data&#x60; adds &#x60;channelData&#x60; to each row: the booking as its channel describes it, from Repull&#39;s stored copy — for Airbnb the row &#x60;GET /v1/channels/airbnb/reservations&#x60; returns (raw Airbnb status, Airbnb listing and guest ids, account, payout), for tiket.com the rows of &#x60;GET /v1/channels/tiket/reservations&#x60; (one per room). Other rows carry &#x60;channelData: null&#x60; on the list; &#x60;GET /v1/reservations/{id}?include&#x3D;channel_data&#x60; also reads Booking.com, Vrbo and Expedia live.
    # @option opts [Date] :start_date Alias for &#x60;check_in_after&#x60;, the name &#x60;GET /v1/channels/airbnb/reservations&#x60; takes. Use &#x60;check_in_after&#x60;.
    # @option opts [Date] :end_date Alias for &#x60;check_in_before&#x60;, the name &#x60;GET /v1/channels/airbnb/reservations&#x60; takes. Use &#x60;check_in_before&#x60;.
    # @option opts [Time] :updated_since Incremental sync: return only records whose &#x60;updatedAt&#x60; is at or after this instant. This is the only filter on record **mutation** time — every &#x60;check_*&#x60; filter targets guest **stay** dates.  **Accepted formats.** ISO 8601, with &#x60;Z&#x60; or a numeric offset — both work: - &#x60;2026-08-01T00:00:00Z&#x60; - &#x60;2026-08-01T00:00:00.123Z&#x60; - &#x60;2026-08-01T00:00:00+00:00&#x60; - &#x60;2026-08-01T02:30:00-07:00&#x60; (offset colon optional: &#x60;-0700&#x60;) - &#x60;2026-08-01T00:00&#x60; (seconds optional) - &#x60;2026-08-01T00:00:00&#x60; — no zone designator, interpreted as **UTC** - &#x60;2026-08-01&#x60; — date only, means midnight UTC  Anything else returns 422 &#x60;invalid_params&#x60; naming the field; the value is never silently ignored.  **Ordering changes when you pass this.** Results are ordered &#x60;updatedAt ASC, id ASC&#x60; (instead of the endpoint default) and the cursor keys on the same pair. That is required for correctness: under the default ordering a record amended mid-walk can move behind the cursor and never be emitted — which is exactly the event you are polling for. Ascending mutation time is monotonic with the cursor, so anything touched during a walk resurfaces later in it or on the next poll.  **Cursors are not interchangeable between the two orderings.** Keep &#x60;updated_since&#x60; on every page of an incremental walk; replaying a cursor from the other ordering returns 422 rather than a page that silently skips rows.  **Watermark.** The bound is inclusive (&#x60;updatedAt &gt;&#x3D; value&#x60;), so the last row of the final page is the watermark for the next poll — re-polling with it re-emits that row. Delivery is at-least-once; upsert by &#x60;id&#x60;.
    # @option opts [Boolean] :include_total When &#x60;true&#x60; (default), the response&#39;s &#x60;pagination.total&#x60; carries the count of rows matching the current filter, across all pages. Pass &#x60;false&#x60; to skip the count for very large workspaces where the per-page COUNT(*) cost matters. (default to true)
    # @return [Array<(ReservationListResponse, Integer, Hash)>] ReservationListResponse data, response status code and response headers
    def list_reservations_with_http_info(opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.list_reservations ...'
      end
      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] > 100
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling ReservationsApi.list_reservations, must be smaller than or equal to 100.'
      end

      if @api_client.config.client_side_validation && !opts[:'limit'].nil? && opts[:'limit'] < 1
        fail ArgumentError, 'invalid value for "opts[:"limit"]" when calling ReservationsApi.list_reservations, must be greater than or equal to 1.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] > 10000
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling ReservationsApi.list_reservations, must be smaller than or equal to 10000.'
      end

      if @api_client.config.client_side_validation && !opts[:'offset'].nil? && opts[:'offset'] < 0
        fail ArgumentError, 'invalid value for "opts[:"offset"]" when calling ReservationsApi.list_reservations, must be greater than or equal to 0.'
      end

      allowable_values = ["confirmed", "pending", "cancelled", "completed", "accepted", "denied", "request_voided", "expired", "failed_verification"]
      if @api_client.config.client_side_validation && opts[:'status'] && !allowable_values.include?(opts[:'status'])
        fail ArgumentError, "invalid value for \"status\", must be one of #{allowable_values}"
      end
      pattern = Regexp.new(/^[0-9]{1,20}$/)
      if @api_client.config.client_side_validation && !opts[:'airbnb_listing_id'].nil? && opts[:'airbnb_listing_id'] !~ pattern
        fail ArgumentError, "invalid value for 'opts[:\"airbnb_listing_id\"]' when calling ReservationsApi.list_reservations, must conform to the pattern #{pattern}."
      end

      allowable_values = ["channel_data"]
      if @api_client.config.client_side_validation && opts[:'include'] && !allowable_values.include?(opts[:'include'])
        fail ArgumentError, "invalid value for \"include\", must be one of #{allowable_values}"
      end
      # resource path
      local_var_path = '/v1/reservations'

      # query parameters
      query_params = opts[:query_params] || {}
      query_params[:'account'] = opts[:'account'] if !opts[:'account'].nil?
      query_params[:'limit'] = opts[:'limit'] if !opts[:'limit'].nil?
      query_params[:'cursor'] = opts[:'cursor'] if !opts[:'cursor'].nil?
      query_params[:'offset'] = opts[:'offset'] if !opts[:'offset'].nil?
      query_params[:'platform'] = opts[:'platform'] if !opts[:'platform'].nil?
      query_params[:'status'] = opts[:'status'] if !opts[:'status'].nil?
      query_params[:'listingId'] = opts[:'listing_id'] if !opts[:'listing_id'].nil?
      query_params[:'check_in_after'] = opts[:'check_in_after'] if !opts[:'check_in_after'].nil?
      query_params[:'check_in_before'] = opts[:'check_in_before'] if !opts[:'check_in_before'].nil?
      query_params[:'check_out_after'] = opts[:'check_out_after'] if !opts[:'check_out_after'].nil?
      query_params[:'check_out_before'] = opts[:'check_out_before'] if !opts[:'check_out_before'].nil?
      query_params[:'checkInFrom'] = opts[:'check_in_from'] if !opts[:'check_in_from'].nil?
      query_params[:'checkInTo'] = opts[:'check_in_to'] if !opts[:'check_in_to'].nil?
      query_params[:'checkInAfter'] = opts[:'check_in_after2'] if !opts[:'check_in_after2'].nil?
      query_params[:'checkInBefore'] = opts[:'check_in_before2'] if !opts[:'check_in_before2'].nil?
      query_params[:'checkOutAfter'] = opts[:'check_out_after2'] if !opts[:'check_out_after2'].nil?
      query_params[:'checkOutBefore'] = opts[:'check_out_before2'] if !opts[:'check_out_before2'].nil?
      query_params[:'confirmation_code'] = opts[:'confirmation_code'] if !opts[:'confirmation_code'].nil?
      query_params[:'confirmationCode'] = opts[:'confirmation_code2'] if !opts[:'confirmation_code2'].nil?
      query_params[:'airbnb_listing_id'] = opts[:'airbnb_listing_id'] if !opts[:'airbnb_listing_id'].nil?
      query_params[:'include'] = opts[:'include'] if !opts[:'include'].nil?
      query_params[:'start_date'] = opts[:'start_date'] if !opts[:'start_date'].nil?
      query_params[:'end_date'] = opts[:'end_date'] if !opts[:'end_date'].nil?
      query_params[:'updated_since'] = opts[:'updated_since'] if !opts[:'updated_since'].nil?
      query_params[:'include_total'] = opts[:'include_total'] if !opts[:'include_total'].nil?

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
      return_type = opts[:debug_return_type] || 'ReservationListResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.list_reservations",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:GET, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#list_reservations\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Quote a reservation in the PMS
    # Prices a stay and checks its availability **in the PMS that manages the listing**, without booking anything. It is the same check `POST /v1/reservations` makes before booking when no `totalPrice` is sent, so `available: true` with a `total` is what that create would be priced at (dates can still be taken in between).  `available: false` is an answer, not an error: the PMS's reasons are in `restrictions` (minimum stay, closed to arrival, taken dates…).  - A listing **not managed in a PMS** answers `422 pms_not_linked`. Book it directly with `POST /v1/reservations`, or price it with `GET /v1/quotes`. - A PMS **without a quote API** (Mews, Cloudbeds, iGMS) answers `422 pms_write_unsupported`. You can still create the booking; on iGMS a `totalPrice` is required.  `GET /v1/listings/{id}` → `capabilities.reservations.quote` says whether a listing can be quoted.  ### Per-PMS limits  | PMS | create | change | cancel | quote | `totalPrice` | Limits | |---|---|---|---|---|---|---| | Mews | ✓ | ✓ | ✓ | – | ✓ | — | | Cloudbeds | ✓ | ✓ | ✓ | – | – | Books at the rate plan's price. Several rooms in one booking via `units` (adults/children per room) and bookings against a group hold (`groupHoldId`); one room of a multi-room booking is changed or cancelled in Cloudbeds (`409 pms_group_booking`). | | Hostaway | ✓ | ✓ | ✓ | ✓ | ✓ | Direct-channel bookings only; a specific unit is refused; a date change keeps the booked total. | | Guesty | ✓ | ✓ | ✓ | ✓ | ✓ | Cancels direct and Vrbo bookings; other channel bookings are cancelled on the channel. | | Beds24 | ✓ | ✓ | ✓ | ✓ | ✓ | Needs the `write:bookings` scope; a multi-room property needs `unitId`. | | BookingSync | ✓ | ✓ | ✓ | ✓ | ✓ | Needs `bookings_write`; fees and taxes are not itemized; no guest email. | | Lodgify | ✓ | ✓ | ✓ (declines) | ✓ | ✓ | Cancel declines the booking; single-room bookings. | | Smoobu | ✓ | ✓ (no dates) | ✓ | ✓ | ✓ | Dates cannot be changed through Smoobu's API — cancel and rebook, or change them in Smoobu. | | Hospitable | ✓ | ✓ | ✓ | ✓ (Direct plan) | ✓ | Manual reservations only; needs `reservation:write`; adds no fees or taxes. | | iGMS | ✓ | ✓ | ✓ | – | ✓ (required) | iGMS direct bookings only; a price is required; no tentative holds. | | OwnerRez | ✓ | ✓ | – | ✓ | – | No cancel through OwnerRez's API; priced by the property's own rates; needs the `full` scope. | | Track | ✓ | ✓ | ✓ | ✓ | ✓ | Track decides Hold vs Confirmed from the property's channel mode; a set price on a Channel Key needs \"Allow Custom Pricing\"; a unit change needs `moveReasonId` on the connection; a date change re-prices at Track's current rates. | | CiiRUS | ✓ | ✓ | ✓ | ✓ | ✓ | A set price is the rent, with CiiRUS adding its taxes; no tentative holds. | | Streamline | off | – | – | ✓ | ✓ | Quotes use Streamline's own price. Creating bookings through Repull is not switched on yet (`422 pms_write_unsupported`); Streamline's API has no change or cancel — do those in Streamline. |  Every PMS except Cloudbeds refuses group bookings, and every vacation-rental PMS refuses to change or cancel a booking that came from a channel (Airbnb, Booking.com, Vrbo…) — that is done on the channel.  **Verification.** Mews and Cloudbeds were run end to end on their vendors' sandboxes. Every other PMS is **verified against the vendor's API documentation only** — no live account has been written to yet. `capabilities.reservations.verifiedAgainst` says which.  `X-Account-Id` restricts the listing to one connected account. Returns `403 listing_inactive` when the listing is inactive.
    # @param reservation_quote_request [ReservationQuoteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [ReservationQuoteResponse]
    def quote_reservation(reservation_quote_request, opts = {})
      data, _status_code, _headers = quote_reservation_with_http_info(reservation_quote_request, opts)
      data
    end

    # Quote a reservation in the PMS
    # Prices a stay and checks its availability **in the PMS that manages the listing**, without booking anything. It is the same check &#x60;POST /v1/reservations&#x60; makes before booking when no &#x60;totalPrice&#x60; is sent, so &#x60;available: true&#x60; with a &#x60;total&#x60; is what that create would be priced at (dates can still be taken in between).  &#x60;available: false&#x60; is an answer, not an error: the PMS&#39;s reasons are in &#x60;restrictions&#x60; (minimum stay, closed to arrival, taken dates…).  - A listing **not managed in a PMS** answers &#x60;422 pms_not_linked&#x60;. Book it directly with &#x60;POST /v1/reservations&#x60;, or price it with &#x60;GET /v1/quotes&#x60;. - A PMS **without a quote API** (Mews, Cloudbeds, iGMS) answers &#x60;422 pms_write_unsupported&#x60;. You can still create the booking; on iGMS a &#x60;totalPrice&#x60; is required.  &#x60;GET /v1/listings/{id}&#x60; → &#x60;capabilities.reservations.quote&#x60; says whether a listing can be quoted.  ### Per-PMS limits  | PMS | create | change | cancel | quote | &#x60;totalPrice&#x60; | Limits | |---|---|---|---|---|---|---| | Mews | ✓ | ✓ | ✓ | – | ✓ | — | | Cloudbeds | ✓ | ✓ | ✓ | – | – | Books at the rate plan&#39;s price. Several rooms in one booking via &#x60;units&#x60; (adults/children per room) and bookings against a group hold (&#x60;groupHoldId&#x60;); one room of a multi-room booking is changed or cancelled in Cloudbeds (&#x60;409 pms_group_booking&#x60;). | | Hostaway | ✓ | ✓ | ✓ | ✓ | ✓ | Direct-channel bookings only; a specific unit is refused; a date change keeps the booked total. | | Guesty | ✓ | ✓ | ✓ | ✓ | ✓ | Cancels direct and Vrbo bookings; other channel bookings are cancelled on the channel. | | Beds24 | ✓ | ✓ | ✓ | ✓ | ✓ | Needs the &#x60;write:bookings&#x60; scope; a multi-room property needs &#x60;unitId&#x60;. | | BookingSync | ✓ | ✓ | ✓ | ✓ | ✓ | Needs &#x60;bookings_write&#x60;; fees and taxes are not itemized; no guest email. | | Lodgify | ✓ | ✓ | ✓ (declines) | ✓ | ✓ | Cancel declines the booking; single-room bookings. | | Smoobu | ✓ | ✓ (no dates) | ✓ | ✓ | ✓ | Dates cannot be changed through Smoobu&#39;s API — cancel and rebook, or change them in Smoobu. | | Hospitable | ✓ | ✓ | ✓ | ✓ (Direct plan) | ✓ | Manual reservations only; needs &#x60;reservation:write&#x60;; adds no fees or taxes. | | iGMS | ✓ | ✓ | ✓ | – | ✓ (required) | iGMS direct bookings only; a price is required; no tentative holds. | | OwnerRez | ✓ | ✓ | – | ✓ | – | No cancel through OwnerRez&#39;s API; priced by the property&#39;s own rates; needs the &#x60;full&#x60; scope. | | Track | ✓ | ✓ | ✓ | ✓ | ✓ | Track decides Hold vs Confirmed from the property&#39;s channel mode; a set price on a Channel Key needs \&quot;Allow Custom Pricing\&quot;; a unit change needs &#x60;moveReasonId&#x60; on the connection; a date change re-prices at Track&#39;s current rates. | | CiiRUS | ✓ | ✓ | ✓ | ✓ | ✓ | A set price is the rent, with CiiRUS adding its taxes; no tentative holds. | | Streamline | off | – | – | ✓ | ✓ | Quotes use Streamline&#39;s own price. Creating bookings through Repull is not switched on yet (&#x60;422 pms_write_unsupported&#x60;); Streamline&#39;s API has no change or cancel — do those in Streamline. |  Every PMS except Cloudbeds refuses group bookings, and every vacation-rental PMS refuses to change or cancel a booking that came from a channel (Airbnb, Booking.com, Vrbo…) — that is done on the channel.  **Verification.** Mews and Cloudbeds were run end to end on their vendors&#39; sandboxes. Every other PMS is **verified against the vendor&#39;s API documentation only** — no live account has been written to yet. &#x60;capabilities.reservations.verifiedAgainst&#x60; says which.  &#x60;X-Account-Id&#x60; restricts the listing to one connected account. Returns &#x60;403 listing_inactive&#x60; when the listing is inactive.
    # @param reservation_quote_request [ReservationQuoteRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [Array<(ReservationQuoteResponse, Integer, Hash)>] ReservationQuoteResponse data, response status code and response headers
    def quote_reservation_with_http_info(reservation_quote_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.quote_reservation ...'
      end
      # verify the required parameter 'reservation_quote_request' is set
      if @api_client.config.client_side_validation && reservation_quote_request.nil?
        fail ArgumentError, "Missing the required parameter 'reservation_quote_request' when calling ReservationsApi.quote_reservation"
      end
      # resource path
      local_var_path = '/v1/reservations/quote'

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
      header_params[:'X-Account-Id'] = opts[:'x_account_id'] if !opts[:'x_account_id'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(reservation_quote_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ReservationQuoteResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.quote_reservation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#quote_reservation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Report guest misconduct
    # Report a guest's misconduct — property damage, house rules broken, and the other categories Booking.com lists — to **Booking.com**, on the official Booking.com connection. Pick the category (and subcategory) from `GET /v1/reservations/guest-misconduct-categories`; the property-damage category also takes `damage`. Booking.com takes it from the check-in date until 7 days after the check-out date. The booking itself does not change.  **Expedia** (Partner Central's \"Report this guest\"): send `categoryId` — one of `GET /v1/reservations/guest-misconduct-categories?channel=expedia` (`violated_policies`, `drug_activity`, `aggressive_behavior`, `damaged_property`, `fraud`) — and `details` (up to 1000 characters). `subcategoryId`, `escalate`, `allowRebooking` and `damage` are Booking.com only. Expedia records the report at once (it cannot be undone) and takes one per booking: a second answers `409 already_reported`. Its refusal comes back as `422 channel_rejected` with its words.  Other channels: `422 channel_not_supported`. A property connected only through the Booking.com Extranet login: `422 not_available_on_extranet`. `GET /v1/reservations/{id}` → `capabilities.canReportMisconduct` says beforehand whether it applies.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of reporting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx is not stored — nothing was reported — so retrying with the same key reaches the channel again.
    # @param id [Integer] Repull reservation id (&#x60;GET /v1/reservations&#x60; → &#x60;id&#x60;) — not the channel confirmation code.
    # @param report_guest_misconduct_request [ReportGuestMisconductRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [ReportGuestMisconduct200Response]
    def report_guest_misconduct(id, report_guest_misconduct_request, opts = {})
      data, _status_code, _headers = report_guest_misconduct_with_http_info(id, report_guest_misconduct_request, opts)
      data
    end

    # Report guest misconduct
    # Report a guest&#39;s misconduct — property damage, house rules broken, and the other categories Booking.com lists — to **Booking.com**, on the official Booking.com connection. Pick the category (and subcategory) from &#x60;GET /v1/reservations/guest-misconduct-categories&#x60;; the property-damage category also takes &#x60;damage&#x60;. Booking.com takes it from the check-in date until 7 days after the check-out date. The booking itself does not change.  **Expedia** (Partner Central&#39;s \&quot;Report this guest\&quot;): send &#x60;categoryId&#x60; — one of &#x60;GET /v1/reservations/guest-misconduct-categories?channel&#x3D;expedia&#x60; (&#x60;violated_policies&#x60;, &#x60;drug_activity&#x60;, &#x60;aggressive_behavior&#x60;, &#x60;damaged_property&#x60;, &#x60;fraud&#x60;) — and &#x60;details&#x60; (up to 1000 characters). &#x60;subcategoryId&#x60;, &#x60;escalate&#x60;, &#x60;allowRebooking&#x60; and &#x60;damage&#x60; are Booking.com only. Expedia records the report at once (it cannot be undone) and takes one per booking: a second answers &#x60;409 already_reported&#x60;. Its refusal comes back as &#x60;422 channel_rejected&#x60; with its words.  Other channels: &#x60;422 channel_not_supported&#x60;. A property connected only through the Booking.com Extranet login: &#x60;422 not_available_on_extranet&#x60;. &#x60;GET /v1/reservations/{id}&#x60; → &#x60;capabilities.canReportMisconduct&#x60; says beforehand whether it applies.  Send &#x60;Idempotency-Key&#x60;: a repeat with the same key replays the first response instead of reporting twice (a &#x60;409 idempotency_key_in_use&#x60; while the first is still running). A 5xx is not stored — nothing was reported — so retrying with the same key reaches the channel again.
    # @param id [Integer] Repull reservation id (&#x60;GET /v1/reservations&#x60; → &#x60;id&#x60;) — not the channel confirmation code.
    # @param report_guest_misconduct_request [ReportGuestMisconductRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [Array<(ReportGuestMisconduct200Response, Integer, Hash)>] ReportGuestMisconduct200Response data, response status code and response headers
    def report_guest_misconduct_with_http_info(id, report_guest_misconduct_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.report_guest_misconduct ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.report_guest_misconduct"
      end
      # verify the required parameter 'report_guest_misconduct_request' is set
      if @api_client.config.client_side_validation && report_guest_misconduct_request.nil?
        fail ArgumentError, "Missing the required parameter 'report_guest_misconduct_request' when calling ReservationsApi.report_guest_misconduct"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ReservationsApi.report_guest_misconduct, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/reservations/{id}/guest-misconduct'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'X-Account-Id'] = opts[:'x_account_id'] if !opts[:'x_account_id'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(report_guest_misconduct_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ReportGuestMisconduct200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.report_guest_misconduct",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#report_guest_misconduct\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Report an invalid card
    # Report that the guest's card is invalid (expired, wrong number, declined), or cancel the booking because it is. On **Booking.com** (official Booking.com connection) and **Expedia**.  **Expedia** (Partner Central's \"Request updated card\"): send `reason` (why the card is invalid: `invalid_card_number`, `invalid_expiration_date`, `invalid_security_code`, `insufficient_funds`, `invalid_account`, `other`) and, optionally, `message` for the guest. Expedia asks the guest for a new card at once; it cannot be undone. Expedia decides per booking whether it takes the report (for example, once per booking); its refusal comes back as `422 channel_rejected` with its words. `cancel` is Booking.com only.  **Booking.com**:  - **`{}`** (or `\"cancel\": false`): Booking.com emails and texts the guest asking for a new card. Booking.com takes it from the booking until 00:00 on the check-in date (property time), for the whole reservation. `financials.cardStatus` and `reservation.card.status_changed` follow what Booking.com does next. - **`\"cancel\": true`**: Booking.com cancels the booking because the card is invalid (usually after the guest did not give a new one). The reservation becomes `status: cancelled` with `statusDetail: cancelled_invalid_card`, its nights reopen on your other channels (`released`), and `reservation.cancelled` fires with `cancelledIn: \"channel\"`.  Other channels: `422 channel_not_supported`. A property connected only through the Booking.com Extranet login: `422 not_available_on_extranet`. `GET /v1/reservations/{id}` → `capabilities.canReportInvalidCard` says beforehand whether it applies.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of reporting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx is not stored — nothing was reported — so retrying with the same key reaches the channel again.
    # @param id [Integer] Repull reservation id (&#x60;GET /v1/reservations&#x60; → &#x60;id&#x60;) — not the channel confirmation code.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @option opts [ReportInvalidCardRequest] :report_invalid_card_request 
    # @return [ReportGuestMisconduct200Response]
    def report_invalid_card(id, opts = {})
      data, _status_code, _headers = report_invalid_card_with_http_info(id, opts)
      data
    end

    # Report an invalid card
    # Report that the guest&#39;s card is invalid (expired, wrong number, declined), or cancel the booking because it is. On **Booking.com** (official Booking.com connection) and **Expedia**.  **Expedia** (Partner Central&#39;s \&quot;Request updated card\&quot;): send &#x60;reason&#x60; (why the card is invalid: &#x60;invalid_card_number&#x60;, &#x60;invalid_expiration_date&#x60;, &#x60;invalid_security_code&#x60;, &#x60;insufficient_funds&#x60;, &#x60;invalid_account&#x60;, &#x60;other&#x60;) and, optionally, &#x60;message&#x60; for the guest. Expedia asks the guest for a new card at once; it cannot be undone. Expedia decides per booking whether it takes the report (for example, once per booking); its refusal comes back as &#x60;422 channel_rejected&#x60; with its words. &#x60;cancel&#x60; is Booking.com only.  **Booking.com**:  - **&#x60;{}&#x60;** (or &#x60;\&quot;cancel\&quot;: false&#x60;): Booking.com emails and texts the guest asking for a new card. Booking.com takes it from the booking until 00:00 on the check-in date (property time), for the whole reservation. &#x60;financials.cardStatus&#x60; and &#x60;reservation.card.status_changed&#x60; follow what Booking.com does next. - **&#x60;\&quot;cancel\&quot;: true&#x60;**: Booking.com cancels the booking because the card is invalid (usually after the guest did not give a new one). The reservation becomes &#x60;status: cancelled&#x60; with &#x60;statusDetail: cancelled_invalid_card&#x60;, its nights reopen on your other channels (&#x60;released&#x60;), and &#x60;reservation.cancelled&#x60; fires with &#x60;cancelledIn: \&quot;channel\&quot;&#x60;.  Other channels: &#x60;422 channel_not_supported&#x60;. A property connected only through the Booking.com Extranet login: &#x60;422 not_available_on_extranet&#x60;. &#x60;GET /v1/reservations/{id}&#x60; → &#x60;capabilities.canReportInvalidCard&#x60; says beforehand whether it applies.  Send &#x60;Idempotency-Key&#x60;: a repeat with the same key replays the first response instead of reporting twice (a &#x60;409 idempotency_key_in_use&#x60; while the first is still running). A 5xx is not stored — nothing was reported — so retrying with the same key reaches the channel again.
    # @param id [Integer] Repull reservation id (&#x60;GET /v1/reservations&#x60; → &#x60;id&#x60;) — not the channel confirmation code.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @option opts [ReportInvalidCardRequest] :report_invalid_card_request 
    # @return [Array<(ReportGuestMisconduct200Response, Integer, Hash)>] ReportGuestMisconduct200Response data, response status code and response headers
    def report_invalid_card_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.report_invalid_card ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.report_invalid_card"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ReservationsApi.report_invalid_card, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/reservations/{id}/invalid-card'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'X-Account-Id'] = opts[:'x_account_id'] if !opts[:'x_account_id'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'report_invalid_card_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ReportGuestMisconduct200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.report_invalid_card",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#report_invalid_card\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Report a no-show
    # Report that the guest did not show up.  **Booking.com** (official Booking.com connection): sent to Booking.com as a no-show, for the whole reservation or for some of its rooms (`rooms`), optionally waiving the no-show fee (`waiveFees` — Booking.com then charges no commission for the booking). Booking.com takes it from 00:00 on the check-in date (property time) until 48 hours after the check-out date. **A no-show is final:** Booking.com releases the room and the booking cannot change any more, so the reservation becomes `status: cancelled` with `statusDetail: no_show`, its nights reopen on your other channels (`released`), and `reservation.cancelled` fires with `cancelledIn: \"channel\"`.  **Expedia**: Partner Central's no-show, the same as `POST /v1/channels/expedia/reservations/{code}` with `{\"action\":\"no_show\"}` (from check-in day). Send no body. While Partner Central is still working the answer is `202` with a `jobId` to read at `GET /v1/channels/expedia/jobs/{jobId}`.  Other channels: `422 channel_not_supported`. A property connected only through the Booking.com Extranet login: `422 not_available_on_extranet`. `GET /v1/reservations/{id}` → `capabilities.canReportNoShow` says beforehand whether it applies, and `capabilities.windows.canReportNoShow` when.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of reporting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx is not stored — nothing was reported — so retrying with the same key reaches the channel again.
    # @param id [Integer] Repull reservation id (&#x60;GET /v1/reservations&#x60; → &#x60;id&#x60;) — not the channel confirmation code.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @option opts [ReportNoShowRequest] :report_no_show_request 
    # @return [ReportGuestMisconduct200Response]
    def report_no_show(id, opts = {})
      data, _status_code, _headers = report_no_show_with_http_info(id, opts)
      data
    end

    # Report a no-show
    # Report that the guest did not show up.  **Booking.com** (official Booking.com connection): sent to Booking.com as a no-show, for the whole reservation or for some of its rooms (&#x60;rooms&#x60;), optionally waiving the no-show fee (&#x60;waiveFees&#x60; — Booking.com then charges no commission for the booking). Booking.com takes it from 00:00 on the check-in date (property time) until 48 hours after the check-out date. **A no-show is final:** Booking.com releases the room and the booking cannot change any more, so the reservation becomes &#x60;status: cancelled&#x60; with &#x60;statusDetail: no_show&#x60;, its nights reopen on your other channels (&#x60;released&#x60;), and &#x60;reservation.cancelled&#x60; fires with &#x60;cancelledIn: \&quot;channel\&quot;&#x60;.  **Expedia**: Partner Central&#39;s no-show, the same as &#x60;POST /v1/channels/expedia/reservations/{code}&#x60; with &#x60;{\&quot;action\&quot;:\&quot;no_show\&quot;}&#x60; (from check-in day). Send no body. While Partner Central is still working the answer is &#x60;202&#x60; with a &#x60;jobId&#x60; to read at &#x60;GET /v1/channels/expedia/jobs/{jobId}&#x60;.  Other channels: &#x60;422 channel_not_supported&#x60;. A property connected only through the Booking.com Extranet login: &#x60;422 not_available_on_extranet&#x60;. &#x60;GET /v1/reservations/{id}&#x60; → &#x60;capabilities.canReportNoShow&#x60; says beforehand whether it applies, and &#x60;capabilities.windows.canReportNoShow&#x60; when.  Send &#x60;Idempotency-Key&#x60;: a repeat with the same key replays the first response instead of reporting twice (a &#x60;409 idempotency_key_in_use&#x60; while the first is still running). A 5xx is not stored — nothing was reported — so retrying with the same key reaches the channel again.
    # @param id [Integer] Repull reservation id (&#x60;GET /v1/reservations&#x60; → &#x60;id&#x60;) — not the channel confirmation code.
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @option opts [ReportNoShowRequest] :report_no_show_request 
    # @return [Array<(ReportGuestMisconduct200Response, Integer, Hash)>] ReportGuestMisconduct200Response data, response status code and response headers
    def report_no_show_with_http_info(id, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.report_no_show ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.report_no_show"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ReservationsApi.report_no_show, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/reservations/{id}/no-show'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'X-Account-Id'] = opts[:'x_account_id'] if !opts[:'x_account_id'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(opts[:'report_no_show_request'])

      # return_type
      return_type = opts[:debug_return_type] || 'ReportGuestMisconduct200Response'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.report_no_show",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:POST, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#report_no_show\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end

    # Update a reservation
    # Changes the dates, the occupancy, or the unit.  **A stay managed in a connected PMS is changed in the PMS first**, then Repull's copy is refreshed from the PMS's record — changing only Repull's copy would be reverted by the next sync. On such a stay, `checkIn`, `checkOut` and `guestCount` are changed; moving it to another listing and changing its check-in/check-out times are done in the PMS (`422 pms_write_unsupported`), as is anything the PMS's API cannot change (for example dates on Smoobu). A channel booking that came in through the PMS (Airbnb, Booking.com, …) is changed on the channel (`409 reservation_owned_by_channel`). The PMS checks availability: taken dates answer `409 pms_unavailable`. The PMS's outcome comes back as `pms`. `GET /v1/listings/{id}` → `capabilities.reservations.modify` says whether a listing's PMS supports changes.  **Any other stay** drives the same command path the dashboard does, so the side effects come with it: the change audit is appended, bound task due dates re-sync, the old calendar dates unblock and the new ones block, the conversation's cached listing is invalidated, and `reservation.updated` fires — which is what revokes and re-issues the door code.  **A Booking.com booking after check-in** (connected directly on the official Booking.com connection, confirmed, check-in date today or earlier in the property's time zone): `checkOut` and/or `total` — and nothing else — change the stay **on Booking.com** (a stay change: the guest leaves earlier or later, at a new total for the whole stay). Booking.com does not recount availability for it, so Repull reprices and recounts the nights and pushes them to your channels; the response carries `stayChange` with Booking.com's answer. Booking.com refuses it for properties on Booking.com payments (Repull cannot see which those are): that comes back as `422 channel_rejected` with Booking.com's text, as does any other refusal. A property connected only through the Booking.com Extranet login answers `422 not_available_on_extranet`. Any other change to a Booking.com booking, and every change before check-in, is the channel's (`409 reservation_owned_by_channel`). `total` on any other reservation is refused by name (`422 unsupported_field`). `GET /v1/reservations/{id}` → `capabilities.canChangeStay` says whether it applies.  Supply at least one field; an empty body returns 422 rather than a 200 that changed nothing.  **Moving and re-dating in one call is one operation.** Send `listingId` together with `checkIn`/`checkOut` and it is applied as a single move, so the access code is re-issued once rather than twice.  ### Fields this endpoint deliberately does NOT accept  Each is rejected by name with the reason, never accepted and ignored:  | Field | Why | |---|---| | `guest` / `guestDetails` | Guest name, email and phone live on the guest record. The underlying command has no branch for them, so accepting them would return a success that changed nothing. | | `pricing` / `totalPrice` / `currency` | Repricing writes the price breakdown, the pricing row and a pricing-history entry. It belongs to its own endpoint. (The one exception is `total` in a Booking.com stay change, above.) | | `status` | Not a field. Cancelling, confirming and checking out are separate operations with materially different side effects — cancellation issues a credit refund and revokes access codes. | | `platform` | Immutable: it records where the booking actually originated. | | `notes` | `internal_notes` is an append-only audit trail the system writes on every change. |  **Availability is NOT checked for stays outside a PMS.** A date change that overlaps another booking will be written. Call `GET /v1/availability/{propertyId}` first if that matters.  `X-Account-Id` restricts the reservation (and a listing it is moved to) to one connected account. Returns `403 listing_inactive` when the reservation is on an inactive listing, or when a `listingId` move targets one; nothing is changed.
    # @param id [Integer] Internal Repull reservation ID.
    # @param reservation_update_request [ReservationUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [ReservationUpdateResponse]
    def update_reservation(id, reservation_update_request, opts = {})
      data, _status_code, _headers = update_reservation_with_http_info(id, reservation_update_request, opts)
      data
    end

    # Update a reservation
    # Changes the dates, the occupancy, or the unit.  **A stay managed in a connected PMS is changed in the PMS first**, then Repull&#39;s copy is refreshed from the PMS&#39;s record — changing only Repull&#39;s copy would be reverted by the next sync. On such a stay, &#x60;checkIn&#x60;, &#x60;checkOut&#x60; and &#x60;guestCount&#x60; are changed; moving it to another listing and changing its check-in/check-out times are done in the PMS (&#x60;422 pms_write_unsupported&#x60;), as is anything the PMS&#39;s API cannot change (for example dates on Smoobu). A channel booking that came in through the PMS (Airbnb, Booking.com, …) is changed on the channel (&#x60;409 reservation_owned_by_channel&#x60;). The PMS checks availability: taken dates answer &#x60;409 pms_unavailable&#x60;. The PMS&#39;s outcome comes back as &#x60;pms&#x60;. &#x60;GET /v1/listings/{id}&#x60; → &#x60;capabilities.reservations.modify&#x60; says whether a listing&#39;s PMS supports changes.  **Any other stay** drives the same command path the dashboard does, so the side effects come with it: the change audit is appended, bound task due dates re-sync, the old calendar dates unblock and the new ones block, the conversation&#39;s cached listing is invalidated, and &#x60;reservation.updated&#x60; fires — which is what revokes and re-issues the door code.  **A Booking.com booking after check-in** (connected directly on the official Booking.com connection, confirmed, check-in date today or earlier in the property&#39;s time zone): &#x60;checkOut&#x60; and/or &#x60;total&#x60; — and nothing else — change the stay **on Booking.com** (a stay change: the guest leaves earlier or later, at a new total for the whole stay). Booking.com does not recount availability for it, so Repull reprices and recounts the nights and pushes them to your channels; the response carries &#x60;stayChange&#x60; with Booking.com&#39;s answer. Booking.com refuses it for properties on Booking.com payments (Repull cannot see which those are): that comes back as &#x60;422 channel_rejected&#x60; with Booking.com&#39;s text, as does any other refusal. A property connected only through the Booking.com Extranet login answers &#x60;422 not_available_on_extranet&#x60;. Any other change to a Booking.com booking, and every change before check-in, is the channel&#39;s (&#x60;409 reservation_owned_by_channel&#x60;). &#x60;total&#x60; on any other reservation is refused by name (&#x60;422 unsupported_field&#x60;). &#x60;GET /v1/reservations/{id}&#x60; → &#x60;capabilities.canChangeStay&#x60; says whether it applies.  Supply at least one field; an empty body returns 422 rather than a 200 that changed nothing.  **Moving and re-dating in one call is one operation.** Send &#x60;listingId&#x60; together with &#x60;checkIn&#x60;/&#x60;checkOut&#x60; and it is applied as a single move, so the access code is re-issued once rather than twice.  ### Fields this endpoint deliberately does NOT accept  Each is rejected by name with the reason, never accepted and ignored:  | Field | Why | |---|---| | &#x60;guest&#x60; / &#x60;guestDetails&#x60; | Guest name, email and phone live on the guest record. The underlying command has no branch for them, so accepting them would return a success that changed nothing. | | &#x60;pricing&#x60; / &#x60;totalPrice&#x60; / &#x60;currency&#x60; | Repricing writes the price breakdown, the pricing row and a pricing-history entry. It belongs to its own endpoint. (The one exception is &#x60;total&#x60; in a Booking.com stay change, above.) | | &#x60;status&#x60; | Not a field. Cancelling, confirming and checking out are separate operations with materially different side effects — cancellation issues a credit refund and revokes access codes. | | &#x60;platform&#x60; | Immutable: it records where the booking actually originated. | | &#x60;notes&#x60; | &#x60;internal_notes&#x60; is an append-only audit trail the system writes on every change. |  **Availability is NOT checked for stays outside a PMS.** A date change that overlaps another booking will be written. Call &#x60;GET /v1/availability/{propertyId}&#x60; first if that matters.  &#x60;X-Account-Id&#x60; restricts the reservation (and a listing it is moved to) to one connected account. Returns &#x60;403 listing_inactive&#x60; when the reservation is on an inactive listing, or when a &#x60;listingId&#x60; move targets one; nothing is changed.
    # @param id [Integer] Internal Repull reservation ID.
    # @param reservation_update_request [ReservationUpdateRequest] 
    # @param [Hash] opts the optional parameters
    # @option opts [String] :idempotency_key Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed.
    # @option opts [String] :x_account_id Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide.
    # @return [Array<(ReservationUpdateResponse, Integer, Hash)>] ReservationUpdateResponse data, response status code and response headers
    def update_reservation_with_http_info(id, reservation_update_request, opts = {})
      if @api_client.config.debugging
        @api_client.config.logger.debug 'Calling API: ReservationsApi.update_reservation ...'
      end
      # verify the required parameter 'id' is set
      if @api_client.config.client_side_validation && id.nil?
        fail ArgumentError, "Missing the required parameter 'id' when calling ReservationsApi.update_reservation"
      end
      # verify the required parameter 'reservation_update_request' is set
      if @api_client.config.client_side_validation && reservation_update_request.nil?
        fail ArgumentError, "Missing the required parameter 'reservation_update_request' when calling ReservationsApi.update_reservation"
      end
      if @api_client.config.client_side_validation && !opts[:'idempotency_key'].nil? && opts[:'idempotency_key'].to_s.length > 255
        fail ArgumentError, 'invalid value for "opts[:"idempotency_key"]" when calling ReservationsApi.update_reservation, the character length must be smaller than or equal to 255.'
      end

      # resource path
      local_var_path = '/v1/reservations/{id}'.sub('{id}', CGI.escape(id.to_s))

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
      header_params[:'X-Account-Id'] = opts[:'x_account_id'] if !opts[:'x_account_id'].nil?

      # form parameters
      form_params = opts[:form_params] || {}

      # http body (model)
      post_body = opts[:debug_body] || @api_client.object_to_http_body(reservation_update_request)

      # return_type
      return_type = opts[:debug_return_type] || 'ReservationUpdateResponse'

      # auth_names
      auth_names = opts[:debug_auth_names] || ['bearerAuth']

      new_options = opts.merge(
        :operation => :"ReservationsApi.update_reservation",
        :header_params => header_params,
        :query_params => query_params,
        :form_params => form_params,
        :body => post_body,
        :auth_names => auth_names,
        :return_type => return_type
      )

      data, status_code, headers = @api_client.call_api(:PATCH, local_var_path, new_options)
      if @api_client.config.debugging
        @api_client.config.logger.debug "API called: ReservationsApi#update_reservation\nData: #{data.inspect}\nStatus code: #{status_code}\nHeaders: #{headers}"
      end
      return data, status_code, headers
    end
  end
end
