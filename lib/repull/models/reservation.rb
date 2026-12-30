=begin
#Repull API

#The unified API for vacation rental tech. Connect Airbnb, Booking.com, Vrbo and more channels, plus 15 PMS platforms, through one REST API.  ## Designed for AI agents Every error response on this API includes machine-parseable fields so an LLM (Claude in MCP, Cursor, Cline, GPT, etc.) can self-recover without escalating to a human: - `error.code` — stable string identifier (e.g. `invalid_params`, `rate_limit_exceeded`) - `error.message` — human-readable cause - `error.fix` — exact recovery steps (e.g. \"Pass `check_in_after` as ISO 8601: `?check_in_after=2026-01-15`\") - `error.docs_url` — link to the canonical write-up at `https://repull.dev/docs/errors/{code}` - `error.request_id` — id to correlate with server-side logs - `error.field` / `error.value_received` / `error.valid_values` / `error.did_you_mean` — when the error is parameter-specific - `error.retry_after` — seconds to wait before retrying (rate-limit + transient upstream)  `Access-Control-Expose-Headers` lists `x-request-id` and the `X-RateLimit-*` family so browsers can read them on cross-origin responses.  ## Quick Start 1. Get an API key at https://repull.dev/dashboard 2. Connect a PMS: `POST /v1/connect/{provider}` 3. List properties: `GET /v1/properties` 4. Get reservations: `GET /v1/reservations`  ## Authentication All requests require a Bearer token: ``` Authorization: Bearer sk_live_YOUR_API_KEY ```  ## Request Correlation (X-Request-ID) Every response carries an `X-Request-ID` header, e.g. `X-Request-ID: req_01HXY...`. Include this id in support tickets and bug reports — we can trace the full request lifecycle (auth, rate limit, handler, downstream calls, log row) from a single id.  You may set the header on the inbound request to forward your own trace id; we will echo it back instead of generating a new one. Accepted format: `^[\\\\w.-]{1,128}$`.  The id is also embedded in error envelopes as `request_id` so server-side log diffs work even when the response headers are stripped by an intermediate proxy.  ## Rate Limits The public API enforces a per-API-key sliding-window rate limit on top of the per-tier monthly + daily-AI quotas.  **Default policy:** 600 requests per 60 seconds, per API key. Sliding window — there is no fixed-minute boundary you can burst across.  Every response includes:  | Header | Meaning | |---|---| | `X-RateLimit-Limit` | Requests permitted in the current window. | | `X-RateLimit-Remaining` | Requests left in the current window after this call. | | `X-RateLimit-Reset` | Unix epoch (seconds) when the next slot opens. | | `X-RateLimit-Policy` | Machine-readable policy descriptor, e.g. `600;w=60`. | | `Retry-After` | Seconds to wait before retrying. **Only present on 429 responses.** |  **On 429 (rate_limit_exceeded):** the response body matches the standard error envelope with `code: \"rate_limit_exceeded\"`, plus `limit`, `window_seconds`, `retry_after`, and `request_id` fields. SDKs MUST honor `Retry-After` and use exponential backoff with jitter on subsequent retries — never a tight loop.  Recommended backoff: ``` sleep_ms = (Retry-After * 1000) + random(0..250) ```  Monthly + daily-AI tier quotas (`free`, `starter`, `custom`) are enforced separately and also surface as 429s; they include `tier`, `scope`, `limit`, `used` and `resets_at` fields.  **The way past a request quota.** The monthly quota refusal (`429 rate_limit_exceeded` with `scope: \"monthly\"`), `402 credits_exhausted` and `429 daily_limit_exceeded` also carry `upgrade` (the cheapest plan that covers your usage: its exact monthly price for your listings, its request quotas and a `checkout_url` that opens checkout for that price; `plan: \"custom\"` with a `contact_email` when no self-serve plan covers it), `credits` (pay-as-you-go: `usd_per_1000_requests`, `top_up_url`, your `balance_usd`), `resets_at` and `projected_monthly_requests`. The per-minute 429 (`scope: \"per_api_key\"`) carries none of these: wait `Retry-After`.  **Monthly spend cap.** You can cap what you spend each month on requests beyond your plan (`PUT /v1/usage/spend-cap`, or Dashboard → Billing). Once the cap is reached, requests past the quota get **`402 spend_cap_reached`** (with `spend_cap_usd`, `spent_usd` and `resets_at`) until you raise or remove the cap, or the month resets. Usage, billing, Connect and webhook deliveries are never blocked. `GET /v1/usage/summary` reports it as `spendCap`.  **Billing required.** An account can be marked as needing a paid plan for how it uses Repull. While its plan is Free, or its paid plan has an unpaid invoice, its API requests get **`402 billing_required`** with `billing_url` (where to pay), and its webhook deliveries are paused, until the plan is paid; requests resume within a minute of payment and the held webhook events are delivered then. Billing (`GET`/`POST /v1/billing`), usage, health and read-only Connect calls keep working, and connections keep syncing meanwhile.  ## Plan listing limits Each plan includes a number of **active listings**:  | Tier | Active listings | |---|---| | `free` | 3 | | `starter` | no cap: 10 included, then billed per listing | | `custom` | no cap |  Going over the plan never blocks your API calls. Listings beyond the plan are **held back**: they stay connected and keep syncing, but they are not served: all their data (reservations, messages, calendar, transactions, payouts, reviews) is hidden until they are activated. A held-back listing answers `403 listing_inactive` with `reason: \"plan_limit\"`, and collection routes leave it out. Every JSON response then carries a `planNotice` and the `X-Repull-Listings-Held-Back` header, so you know there is more to see.  Choose which listings are active with `POST /v1/listings/status`. Upgrading at `https://repull.dev/dashboard/billing` lifts the cap but does not switch held-back listings on: you choose which to activate afterwards, with the same call or from the dashboard, and each one you switch on is billed from then.  Only a call that would itself take you over the plan is refused, with **`402 listings_limit_exceeded`**: activating listings (`PATCH /v1/listings/{id}` with `{ \"active\": true }`, `POST /v1/listings/status`) or creating one (`POST /v1/listings`). Nothing else changes. The envelope carries the tier, the limit, the active count and an upgrade link next to the standard `code` / `message` / `fix` / `docs_url` / `request_id`.  If an account has more active listings than its plan (for example after a downgrade), calls are still served and `planNotice` says so (code \"listings_over_plan\").  ## Imports in progress While a connected account is still being imported (right after connecting, a room mapping or a reconnect), every data read — reservations, conversations and messages, listings, calendar, transactions and payouts, reviews, guests, summaries — carries an `importNotice` saying which account, what is still importing and how far it is, and its `dataFreshness` says `reason: \"importing\"`. Lists and totals in those responses are not final. The notice disappears when the import completes (`account.import.completed`).  ## Failed payments If your plan's renewal payment fails, nothing is blocked: your API calls keep working while Stripe retries the card. Every successful JSON response then carries a `billingNotice` (code `payment_failed`) with the amount, when it failed, the next automatic retry (`nextRetryAt`) and `payUrl`, the invoice to pay. It disappears once the invoice is paid.

The version of the OpenAPI document: 1.0.0

Generated by: https://openapi-generator.tech
Generator version: 7.22.0

=end

require 'date'
require 'time'

module Repull
  # A booking/reservation from a connected PMS. Identical shape between list-row (`GET /v1/reservations`) and detail (`GET /v1/reservations/{id}`) — SDK consumers can use the same type for both.  The canonical (post-2026-05) shape uses nested `primaryGuest`, `occupancy`, `financials` blocks. The legacy flat fields (`guestId`, `totalPrice`, `currency`, `guestDetails`) remain populated for back-compat and are marked `deprecated` here. New consumers should read from the nested blocks; existing consumers continue to work unchanged.
  class Reservation < ApiModelBase
    # The connected account this reservation belongs to. On the list and on `GET /v1/reservations/{id}`, resolved the same way for every platform. Null when it cannot be resolved.
    attr_accessor :account

    # Only with `?include=channel_data`. The booking as its channel describes it, from the same read as the channel's own endpoint: Airbnb — `GET /v1/channels/airbnb/reservations/{code}` (on the list: a row of `GET /v1/channels/airbnb/reservations`); Booking.com — the reservation as Booking.com returns it (detail only, read live); tiket.com — the rows of `GET /v1/channels/tiket/reservations`; Vrbo / Expedia — their live view (detail only). `null` for a direct booking, a stay that came through a PMS, or (on the list) a channel read live.
    attr_accessor :channel_data

    attr_accessor :channel_data_error

    # Internal Repull reservation ID
    attr_accessor :id

    # Internal Repull listing ID this reservation is on.
    attr_accessor :listing_id

    # Name of the listing this reservation is on, so a report or message can name it without a second lookup.
    attr_accessor :listing_name

    # DEPRECATED — use `primaryGuest.id`. Internal Repull guest ID. Kept populated for back-compat.
    attr_accessor :guest_id

    attr_accessor :check_in

    attr_accessor :check_out

    # Local check-in time for this stay, `HH:MM` on a 24-hour clock in the **property's own timezone** — not UTC. Usually inherited from the listing policy, overridden per reservation where an early check-in was agreed. `null` when unknown. This is the same field `PATCH /v1/reservations/{id}` writes.
    attr_accessor :check_in_time

    # Local check-out time for this stay, `HH:MM` on a 24-hour clock in the property's own timezone. Pair with `checkOut` to schedule the turnover clean. `null` when unknown. This is the same field `PATCH /v1/reservations/{id}` writes.
    attr_accessor :check_out_time

    # What the guest wrote with the booking, as the channel sent it. Booking.com puts the estimated arrival time and special requests here; on a Booking.com Request to Book (or inquiry) it is the message the guest asked with. Free text, never parsed. `null` when the guest left none.
    attr_accessor :guest_notes

    # The conversation with this guest — pass it to `GET /v1/conversations/{id}` and `/v1/conversations/{id}/messages`. It is the same conversation from inquiry through pre-approval to the confirmed booking, and the same id the message webhooks carry, so a booking links straight to the messages that led to it. `null` when the channel has no conversation for this booking.
    attr_accessor :conversation_id

    # The channel's own id for that conversation (Airbnb thread id, Booking.com conversation id, …). `null` when there is none.
    attr_accessor :external_thread_id

    # The inquiry this booking came from (`GET /v1/inquiries`), when the guest asked before booking. When an inquiry turns into a booking, `inquiry.updated` fires with `status: \"booked\"` and this reservation's id. `null` for bookings with no inquiry.
    attr_accessor :inquiry_id

    # Lifecycle status. The API normalises a multi-decade internal taxonomy down to these four buckets, so the value you receive is always one of the enum constants. `completed` is derived from `checkOut < today`. A `pending` booking request the channel already let lapse — Airbnb, Vrbo and Booking.com expire an unanswered request 24 hours after the guest asks, Booking.com gives the guest 24 hours to book an inquiry the host approved, and no request can be answered once its check-in has passed — is reported as `cancelled` with `statusDetail: \"request_expired\"`, even when the channel never told us. Every `cancelled` reservation says how it ended in `statusDetail` when the channel tells us.
    attr_accessor :status

    # On a `cancelled` reservation: how it ended. `no_show` — the host reported a no-show (`POST /v1/reservations/{id}/no-show`); Booking.com released the room and the booking cannot change any more. `cancelled_invalid_card` — the booking was cancelled because the guest's card was invalid (`POST /v1/reservations/{id}/invalid-card` with `cancel: true`). `request_expired` — a booking request nobody answered in time (the channel's 24-hour window passed — Airbnb, Vrbo, Booking.com — or the check-in did), whether the channel reported it or we derived it. `declined` — the host declined the request. `request_voided` — the request was withdrawn or voided before anyone answered it. `verification_failed` — the guest failed Airbnb's identity verification. `hold_voided` — Airbnb voided a booking it was holding for the guest's payment or verification. `cancelled_by_guest` / `cancelled_by_host` / `cancelled_by_platform` — a booking cancelled by that party (`platform` is the channel itself, e.g. Airbnb support). Matches what the webhooks report for the same change. Absent on every other status, and on a cancellation whose channel gives no reason.
    attr_accessor :status_detail

    # Why a `pending` reservation is pending — who has to act next. `host_approval`: a booking request the host must accept or decline (see `respondBy`). `guest_payment`: Airbnb is waiting for the guest to pay, or the host approved a Booking.com inquiry and the guest has 24 hours to book (it reads `cancelled` / `request_expired` after that). `guest_verification`: Airbnb is holding the booking while the guest completes identity verification. The last two need no action from the host, and no `respondBy` is reported for them. Present only while `status` is `pending`; when it changes you receive `reservation.updated` with the previous raw status in `previousAttributes.status`, even if `status` stays `pending`.
    attr_accessor :pending_reason

    # On a `pending` Airbnb, Vrbo or Booking.com booking request (`pendingReason: host_approval`) that can still be answered: when it lapses (24 hours after the guest asked; on Booking.com, Booking's own request time). Accept or decline before then with `POST /v1/reservations/{id}/accept` / `/decline`. Absent on every other reservation, including bookings held for the guest's payment or verification — those have no host deadline.
    attr_accessor :respond_by

    # Booking source / channel. Lowercase. May be null on legacy rows. Booking.com reservations are `booking`. Canonical name as of 2026-05; `platform` is kept as an alias.
    attr_accessor :source

    # DEPRECATED alias for `source`. Same value, kept for back-compat.
    attr_accessor :platform

    # Channel-side confirmation code (Airbnb HMxxx, Booking.com numeric, etc.).
    attr_accessor :confirmation_code

    attr_accessor :unit

    # The PMS's own id for this reservation (for example Guesty's reservation `_id`), so you can look it up in the PMS. `null` when the reservation did not come from a PMS.
    attr_accessor :pms_reservation_id

    # Door codes for the stay from the PMS's lock manager (today: Guesty Locks Manager), refreshed about every 30 minutes for stays checking in within 14 days that have not checked out. `null` when the reservation's codes are not read from a PMS. `[]` when they are and there is none yet, and for a cancelled stay.
    attr_accessor :access_codes

    # Airbnb reservations only, when Airbnb sends it: the door code Airbnb suggests — the last 4 digits of the booker's verified phone number, or random digits when there is none. Use it instead of deriving a code from the guest's phone, which Airbnb no longer shares. Omitted on every other reservation.
    attr_accessor :suggested_door_code

    attr_accessor :channel_details

    # Inline guest summary. May be undefined for owner-blocks / pre-arrival rows.
    attr_accessor :primary_guest

    # Normalized guest counts. May be undefined when the source channel did not provide counts.
    attr_accessor :occupancy

    # Normalized money block. Always populated for paid reservations.
    attr_accessor :financials

    # DEPRECATED — use `financials.totalPrice` (a number). Decimal-as-string (precision 10, scale 2) kept for back-compat.
    attr_accessor :total_price

    # DEPRECATED — use `financials.currency`. ISO 4217 currency code.
    attr_accessor :currency

    # DEPRECATED — use `occupancy` for normalized counts and `primaryGuest` for guest identity. Raw guest details from the source channel; shape varies by platform.
    attr_accessor :guest_details

    # When the reservation row was created in Repull (not the booking-on-channel timestamp).
    attr_accessor :created_at

    # Last time this reservation was modified (dates, status, price, or guest details). Advances on every amendment or cancellation — poll or compare this value to reconcile changes instead of fingerprinting individual fields.
    attr_accessor :updated_at

    # When the booking was made on the source channel (when reported by the channel).
    attr_accessor :booked_at

    # Pre-resolved display name (`firstName lastName`) from the joined guest row. Undefined when no first name is available.
    attr_accessor :guest_name

    # The rate plan the booking was sold on, with what it includes. `null` when the channel did not state it. Filled for Booking.com reservations that carry their rate plan (`benefits` is then `[]`), and whenever the channel stated a meal plan (`mealPlan`: Booking.com, Expedia, bookings through Cloudbeds) — then `id` and `name` may be null. `financials.ratePlan` keeps serving the id and name.
    attr_accessor :rate_plan

    # The channel's own sales sub-channel the booking came through (e.g. its mobile app). Not the platform — that is `source`. `null` when the channel does not report one.
    attr_accessor :sales_channel

    # Promotions the channel applied to the booking. `[]` when none were applied or the channel does not report them. For the discount amounts see `financials.host.discounts`.
    attr_accessor :promotions

    # Extra beds booked with the stay, and their charge. `null` when none were booked or the channel does not report them.
    attr_accessor :extra_beds

    # The guest's special requests as separate items (e.g. `Non-smoking room`, `Late check-in`), when the channel sends them as a list. `[]` otherwise. Free-text remarks stay in `guestNotes`.
    attr_accessor :special_requests

    # Who collects the guest's payment, and the virtual card the channel pays with. Filled for Expedia reservations paid by an Expedia virtual card (Expedia Collect → `channel` with the card's summary; the full card is at `virtualCard.detailsUrl`) and Booking.com reservations (Payments by Booking.com or a virtual card → `channel`; paid to the property → `property`; a virtual card's fields are `null` when Booking.com did not share its details). `null` when the channel did not state it.
    attr_accessor :payment_collection

    # Only for workspaces with the card vault on (`PATCH /v1/workspace/settings`); absent otherwise. The card stored on the reservation, masked, with its token: show it once with `POST /v1/cards/{token}/reveal`, wipe it with `DELETE /v1/cards/{token}`. Never the number or security code. `null` when the reservation has no stored card.
    attr_accessor :card

    # Only on `GET /v1/reservations/{id}` (absent on list rows and webhooks): which reservation actions work on it right now, and when the window-bound ones open and close.
    attr_accessor :capabilities

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'account' => :'account',
        :'channel_data' => :'channelData',
        :'channel_data_error' => :'channelDataError',
        :'id' => :'id',
        :'listing_id' => :'listingId',
        :'listing_name' => :'listingName',
        :'guest_id' => :'guestId',
        :'check_in' => :'checkIn',
        :'check_out' => :'checkOut',
        :'check_in_time' => :'checkInTime',
        :'check_out_time' => :'checkOutTime',
        :'guest_notes' => :'guestNotes',
        :'conversation_id' => :'conversationId',
        :'external_thread_id' => :'externalThreadId',
        :'inquiry_id' => :'inquiryId',
        :'status' => :'status',
        :'status_detail' => :'statusDetail',
        :'pending_reason' => :'pendingReason',
        :'respond_by' => :'respondBy',
        :'source' => :'source',
        :'platform' => :'platform',
        :'confirmation_code' => :'confirmationCode',
        :'unit' => :'unit',
        :'pms_reservation_id' => :'pmsReservationId',
        :'access_codes' => :'accessCodes',
        :'suggested_door_code' => :'suggestedDoorCode',
        :'channel_details' => :'channelDetails',
        :'primary_guest' => :'primaryGuest',
        :'occupancy' => :'occupancy',
        :'financials' => :'financials',
        :'total_price' => :'totalPrice',
        :'currency' => :'currency',
        :'guest_details' => :'guestDetails',
        :'created_at' => :'createdAt',
        :'updated_at' => :'updatedAt',
        :'booked_at' => :'bookedAt',
        :'guest_name' => :'guestName',
        :'rate_plan' => :'ratePlan',
        :'sales_channel' => :'salesChannel',
        :'promotions' => :'promotions',
        :'extra_beds' => :'extraBeds',
        :'special_requests' => :'specialRequests',
        :'payment_collection' => :'paymentCollection',
        :'card' => :'card',
        :'capabilities' => :'capabilities'
      }
    end

    # Returns attribute mapping this model knows about
    def self.acceptable_attribute_map
      attribute_map
    end

    # Returns all the JSON keys this model knows about
    def self.acceptable_attributes
      acceptable_attribute_map.values
    end

    # Attribute type mapping.
    def self.openapi_types
      {
        :'account' => :'RecordAccount',
        :'channel_data' => :'Object',
        :'channel_data_error' => :'ReservationChannelDataError',
        :'id' => :'String',
        :'listing_id' => :'String',
        :'listing_name' => :'String',
        :'guest_id' => :'String',
        :'check_in' => :'Date',
        :'check_out' => :'Date',
        :'check_in_time' => :'String',
        :'check_out_time' => :'String',
        :'guest_notes' => :'String',
        :'conversation_id' => :'String',
        :'external_thread_id' => :'String',
        :'inquiry_id' => :'String',
        :'status' => :'String',
        :'status_detail' => :'String',
        :'pending_reason' => :'String',
        :'respond_by' => :'Time',
        :'source' => :'String',
        :'platform' => :'String',
        :'confirmation_code' => :'String',
        :'unit' => :'ReservationUnit',
        :'pms_reservation_id' => :'String',
        :'access_codes' => :'Array<ReservationAccessCode>',
        :'suggested_door_code' => :'String',
        :'channel_details' => :'ReservationChannelDetails',
        :'primary_guest' => :'ReservationPrimaryGuest',
        :'occupancy' => :'ReservationOccupancy',
        :'financials' => :'ReservationFinancials',
        :'total_price' => :'String',
        :'currency' => :'String',
        :'guest_details' => :'Hash<String, Object>',
        :'created_at' => :'Time',
        :'updated_at' => :'Time',
        :'booked_at' => :'Time',
        :'guest_name' => :'String',
        :'rate_plan' => :'ReservationBookingRatePlan',
        :'sales_channel' => :'ReservationSalesChannel',
        :'promotions' => :'Array<ReservationPromotion>',
        :'extra_beds' => :'ReservationExtraBeds',
        :'special_requests' => :'Array<String>',
        :'payment_collection' => :'ReservationPaymentCollection',
        :'card' => :'VaultCard',
        :'capabilities' => :'ReservationActionCapabilities'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'account',
        :'channel_data',
        :'listing_name',
        :'check_in_time',
        :'check_out_time',
        :'guest_notes',
        :'conversation_id',
        :'external_thread_id',
        :'inquiry_id',
        :'source',
        :'platform',
        :'unit',
        :'pms_reservation_id',
        :'access_codes',
        :'booked_at',
        :'guest_name',
        :'rate_plan',
        :'sales_channel',
        :'extra_beds',
        :'payment_collection',
        :'card',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::Reservation` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::Reservation`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'account')
        self.account = attributes[:'account']
      end

      if attributes.key?(:'channel_data')
        self.channel_data = attributes[:'channel_data']
      end

      if attributes.key?(:'channel_data_error')
        self.channel_data_error = attributes[:'channel_data_error']
      end

      if attributes.key?(:'id')
        self.id = attributes[:'id']
      else
        self.id = nil
      end

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      else
        self.listing_id = nil
      end

      if attributes.key?(:'listing_name')
        self.listing_name = attributes[:'listing_name']
      end

      if attributes.key?(:'guest_id')
        self.guest_id = attributes[:'guest_id']
      end

      if attributes.key?(:'check_in')
        self.check_in = attributes[:'check_in']
      else
        self.check_in = nil
      end

      if attributes.key?(:'check_out')
        self.check_out = attributes[:'check_out']
      else
        self.check_out = nil
      end

      if attributes.key?(:'check_in_time')
        self.check_in_time = attributes[:'check_in_time']
      end

      if attributes.key?(:'check_out_time')
        self.check_out_time = attributes[:'check_out_time']
      end

      if attributes.key?(:'guest_notes')
        self.guest_notes = attributes[:'guest_notes']
      end

      if attributes.key?(:'conversation_id')
        self.conversation_id = attributes[:'conversation_id']
      end

      if attributes.key?(:'external_thread_id')
        self.external_thread_id = attributes[:'external_thread_id']
      end

      if attributes.key?(:'inquiry_id')
        self.inquiry_id = attributes[:'inquiry_id']
      end

      if attributes.key?(:'status')
        self.status = attributes[:'status']
      else
        self.status = nil
      end

      if attributes.key?(:'status_detail')
        self.status_detail = attributes[:'status_detail']
      end

      if attributes.key?(:'pending_reason')
        self.pending_reason = attributes[:'pending_reason']
      end

      if attributes.key?(:'respond_by')
        self.respond_by = attributes[:'respond_by']
      end

      if attributes.key?(:'source')
        self.source = attributes[:'source']
      end

      if attributes.key?(:'platform')
        self.platform = attributes[:'platform']
      end

      if attributes.key?(:'confirmation_code')
        self.confirmation_code = attributes[:'confirmation_code']
      else
        self.confirmation_code = nil
      end

      if attributes.key?(:'unit')
        self.unit = attributes[:'unit']
      end

      if attributes.key?(:'pms_reservation_id')
        self.pms_reservation_id = attributes[:'pms_reservation_id']
      end

      if attributes.key?(:'access_codes')
        if (value = attributes[:'access_codes']).is_a?(Array)
          self.access_codes = value
        end
      end

      if attributes.key?(:'suggested_door_code')
        self.suggested_door_code = attributes[:'suggested_door_code']
      end

      if attributes.key?(:'channel_details')
        self.channel_details = attributes[:'channel_details']
      end

      if attributes.key?(:'primary_guest')
        self.primary_guest = attributes[:'primary_guest']
      end

      if attributes.key?(:'occupancy')
        self.occupancy = attributes[:'occupancy']
      end

      if attributes.key?(:'financials')
        self.financials = attributes[:'financials']
      end

      if attributes.key?(:'total_price')
        self.total_price = attributes[:'total_price']
      end

      if attributes.key?(:'currency')
        self.currency = attributes[:'currency']
      end

      if attributes.key?(:'guest_details')
        if (value = attributes[:'guest_details']).is_a?(Hash)
          self.guest_details = value
        end
      end

      if attributes.key?(:'created_at')
        self.created_at = attributes[:'created_at']
      else
        self.created_at = nil
      end

      if attributes.key?(:'updated_at')
        self.updated_at = attributes[:'updated_at']
      else
        self.updated_at = nil
      end

      if attributes.key?(:'booked_at')
        self.booked_at = attributes[:'booked_at']
      end

      if attributes.key?(:'guest_name')
        self.guest_name = attributes[:'guest_name']
      end

      if attributes.key?(:'rate_plan')
        self.rate_plan = attributes[:'rate_plan']
      end

      if attributes.key?(:'sales_channel')
        self.sales_channel = attributes[:'sales_channel']
      end

      if attributes.key?(:'promotions')
        if (value = attributes[:'promotions']).is_a?(Array)
          self.promotions = value
        end
      end

      if attributes.key?(:'extra_beds')
        self.extra_beds = attributes[:'extra_beds']
      end

      if attributes.key?(:'special_requests')
        if (value = attributes[:'special_requests']).is_a?(Array)
          self.special_requests = value
        end
      end

      if attributes.key?(:'payment_collection')
        self.payment_collection = attributes[:'payment_collection']
      end

      if attributes.key?(:'card')
        self.card = attributes[:'card']
      end

      if attributes.key?(:'capabilities')
        self.capabilities = attributes[:'capabilities']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @id.nil?
        invalid_properties.push('invalid value for "id", id cannot be nil.')
      end

      if @listing_id.nil?
        invalid_properties.push('invalid value for "listing_id", listing_id cannot be nil.')
      end

      if @check_in.nil?
        invalid_properties.push('invalid value for "check_in", check_in cannot be nil.')
      end

      if @check_out.nil?
        invalid_properties.push('invalid value for "check_out", check_out cannot be nil.')
      end

      if @status.nil?
        invalid_properties.push('invalid value for "status", status cannot be nil.')
      end

      if @confirmation_code.nil?
        invalid_properties.push('invalid value for "confirmation_code", confirmation_code cannot be nil.')
      end

      if @created_at.nil?
        invalid_properties.push('invalid value for "created_at", created_at cannot be nil.')
      end

      if @updated_at.nil?
        invalid_properties.push('invalid value for "updated_at", updated_at cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @id.nil?
      return false if @listing_id.nil?
      return false if @check_in.nil?
      return false if @check_out.nil?
      return false if @status.nil?
      return false if @confirmation_code.nil?
      return false if @created_at.nil?
      return false if @updated_at.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] id Value to be assigned
    def id=(id)
      if id.nil?
        fail ArgumentError, 'id cannot be nil'
      end

      @id = id
    end

    # Custom attribute writer method with validation
    # @param [Object] listing_id Value to be assigned
    def listing_id=(listing_id)
      if listing_id.nil?
        fail ArgumentError, 'listing_id cannot be nil'
      end

      @listing_id = listing_id
    end

    # Custom attribute writer method with validation
    # @param [Object] check_in Value to be assigned
    def check_in=(check_in)
      if check_in.nil?
        fail ArgumentError, 'check_in cannot be nil'
      end

      @check_in = check_in
    end

    # Custom attribute writer method with validation
    # @param [Object] check_out Value to be assigned
    def check_out=(check_out)
      if check_out.nil?
        fail ArgumentError, 'check_out cannot be nil'
      end

      @check_out = check_out
    end

    # Custom attribute writer method with validation
    # @param [Object] status Value to be assigned
    def status=(status)
      if status.nil?
        fail ArgumentError, 'status cannot be nil'
      end

      @status = status
    end

    # Custom attribute writer method with validation
    # @param [Object] confirmation_code Value to be assigned
    def confirmation_code=(confirmation_code)
      if confirmation_code.nil?
        fail ArgumentError, 'confirmation_code cannot be nil'
      end

      @confirmation_code = confirmation_code
    end

    # Custom attribute writer method with validation
    # @param [Object] created_at Value to be assigned
    def created_at=(created_at)
      if created_at.nil?
        fail ArgumentError, 'created_at cannot be nil'
      end

      @created_at = created_at
    end

    # Custom attribute writer method with validation
    # @param [Object] updated_at Value to be assigned
    def updated_at=(updated_at)
      if updated_at.nil?
        fail ArgumentError, 'updated_at cannot be nil'
      end

      @updated_at = updated_at
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          account == o.account &&
          channel_data == o.channel_data &&
          channel_data_error == o.channel_data_error &&
          id == o.id &&
          listing_id == o.listing_id &&
          listing_name == o.listing_name &&
          guest_id == o.guest_id &&
          check_in == o.check_in &&
          check_out == o.check_out &&
          check_in_time == o.check_in_time &&
          check_out_time == o.check_out_time &&
          guest_notes == o.guest_notes &&
          conversation_id == o.conversation_id &&
          external_thread_id == o.external_thread_id &&
          inquiry_id == o.inquiry_id &&
          status == o.status &&
          status_detail == o.status_detail &&
          pending_reason == o.pending_reason &&
          respond_by == o.respond_by &&
          source == o.source &&
          platform == o.platform &&
          confirmation_code == o.confirmation_code &&
          unit == o.unit &&
          pms_reservation_id == o.pms_reservation_id &&
          access_codes == o.access_codes &&
          suggested_door_code == o.suggested_door_code &&
          channel_details == o.channel_details &&
          primary_guest == o.primary_guest &&
          occupancy == o.occupancy &&
          financials == o.financials &&
          total_price == o.total_price &&
          currency == o.currency &&
          guest_details == o.guest_details &&
          created_at == o.created_at &&
          updated_at == o.updated_at &&
          booked_at == o.booked_at &&
          guest_name == o.guest_name &&
          rate_plan == o.rate_plan &&
          sales_channel == o.sales_channel &&
          promotions == o.promotions &&
          extra_beds == o.extra_beds &&
          special_requests == o.special_requests &&
          payment_collection == o.payment_collection &&
          card == o.card &&
          capabilities == o.capabilities
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [account, channel_data, channel_data_error, id, listing_id, listing_name, guest_id, check_in, check_out, check_in_time, check_out_time, guest_notes, conversation_id, external_thread_id, inquiry_id, status, status_detail, pending_reason, respond_by, source, platform, confirmation_code, unit, pms_reservation_id, access_codes, suggested_door_code, channel_details, primary_guest, occupancy, financials, total_price, currency, guest_details, created_at, updated_at, booked_at, guest_name, rate_plan, sales_channel, promotions, extra_beds, special_requests, payment_collection, card, capabilities].hash
    end

    # Builds the object from hash
    # @param [Hash] attributes Model attributes in the form of hash
    # @return [Object] Returns the model itself
    def self.build_from_hash(attributes)
      return nil unless attributes.is_a?(Hash)
      attributes = attributes.transform_keys(&:to_sym)
      transformed_hash = {}
      openapi_types.each_pair do |key, type|
        if attributes.key?(attribute_map[key]) && attributes[attribute_map[key]].nil?
          transformed_hash["#{key}"] = nil
        elsif type =~ /\AArray<(.*)>/i
          # check to ensure the input is an array given that the attribute
          # is documented as an array but the input is not
          if attributes[attribute_map[key]].is_a?(Array)
            transformed_hash["#{key}"] = attributes[attribute_map[key]].map { |v| _deserialize($1, v) }
          end
        elsif !attributes[attribute_map[key]].nil?
          transformed_hash["#{key}"] = _deserialize(type, attributes[attribute_map[key]])
        end
      end
      new(transformed_hash)
    end

    # Returns the object in the form of hash
    # @return [Hash] Returns the object in the form of hash
    def to_hash
      hash = {}
      self.class.attribute_map.each_pair do |attr, param|
        value = self.send(attr)
        if value.nil?
          is_nullable = self.class.openapi_nullable.include?(attr)
          next if !is_nullable || (is_nullable && !instance_variable_defined?(:"@#{attr}"))
        end

        hash[param] = _to_hash(value)
      end
      hash
    end

  end

end
