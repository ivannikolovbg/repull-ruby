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
  # One Airbnb reservation: the unified reservation (the same record as `GET /v1/reservations/{reservationId}`, as stored), the connected account and payout, and `airbnb` — the row `GET /v1/channels/airbnb/reservations` returns for it.
  class AirbnbReservationDetail < ApiModelBase
    # The unified reservation id (same as `reservationId`).
    attr_accessor :id

    # The unified reservation id: `GET /v1/reservations/{id}`.
    attr_accessor :reservation_id

    attr_accessor :confirmation_code

    # The Repull listing id.
    attr_accessor :listing_id

    # Airbnb's own listing id.
    attr_accessor :airbnb_listing_id

    # The connected Airbnb account (host id, as a string).
    attr_accessor :account_id

    attr_accessor :account_name

    # The guest in Repull: `GET /v1/guests/{id}`.
    attr_accessor :guest_id

    # The guest's Airbnb user id, as a string — the number in the guest's airbnb.com profile URL. Same as `airbnb.guestAirbnbId`. `null` when Airbnb has not given it.
    attr_accessor :guest_airbnb_id

    attr_accessor :platform

    attr_accessor :pms_source

    attr_accessor :booking_reservation_number

    attr_accessor :unit_external_id

    attr_accessor :unit_name

    # Airbnb's status as stored on the reservation (`accept`, `cancelled`, `decline`, `pending_voided`, …). The normalised value is `airbnb.status`.
    attr_accessor :status

    attr_accessor :payment_status

    attr_accessor :check_in

    attr_accessor :check_out

    # Guest counts: `numberOfGuests`, `numberOfAdults`, `numberOfChildren`, `numberOfInfants`, `numberOfPets`.
    attr_accessor :guest_details

    attr_accessor :guest_name

    attr_accessor :guest_count

    # Total as a decimal string, in `currency`.
    attr_accessor :total_price

    attr_accessor :currency

    # What the host is expected to receive, in `payoutCurrency`.
    attr_accessor :payout

    attr_accessor :payout_currency

    # Nightly rates, fees, taxes, discounts, `hostPayout`.
    attr_accessor :price_breakdown

    attr_accessor :custom_fields

    attr_accessor :cancellation_policy

    attr_accessor :cancellation_reason

    attr_accessor :cancellation_date

    # The last moment the guest can cancel free of charge; null when not stated. Same value as `financials.freeCancellationUntil` on `GET /v1/reservations/{id}`.
    attr_accessor :free_cancellation_until

    # The rate plan id the booking was sold on, from the source it was read from (the channel, or the PMS for a booking through a PMS); null when not stated. Same as `financials.ratePlan.id` on `GET /v1/reservations/{id}`.
    attr_accessor :rate_plan_id

    # The rate plan's name; null when not stated. Same as `financials.ratePlan.name` on `GET /v1/reservations/{id}`.
    attr_accessor :rate_plan_name

    attr_accessor :host_notes

    attr_accessor :guest_notes

    attr_accessor :internal_notes

    attr_accessor :time_zone

    attr_accessor :check_in_time

    attr_accessor :check_out_time

    attr_accessor :customer_id

    # Use `accountId`.
    attr_accessor :airbnb_host_id

    attr_accessor :booked_at

    # When Repull first stored this reservation.
    attr_accessor :created_at

    # When Repull last changed this reservation.
    attr_accessor :updated_at

    # The Airbnb record, in the list endpoint's shape. Null only while it is still being imported.
    attr_accessor :airbnb

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'id' => :'id',
        :'reservation_id' => :'reservationId',
        :'confirmation_code' => :'confirmationCode',
        :'listing_id' => :'listingId',
        :'airbnb_listing_id' => :'airbnbListingId',
        :'account_id' => :'accountId',
        :'account_name' => :'accountName',
        :'guest_id' => :'guestId',
        :'guest_airbnb_id' => :'guestAirbnbId',
        :'platform' => :'platform',
        :'pms_source' => :'pmsSource',
        :'booking_reservation_number' => :'bookingReservationNumber',
        :'unit_external_id' => :'unitExternalId',
        :'unit_name' => :'unitName',
        :'status' => :'status',
        :'payment_status' => :'paymentStatus',
        :'check_in' => :'checkIn',
        :'check_out' => :'checkOut',
        :'guest_details' => :'guestDetails',
        :'guest_name' => :'guestName',
        :'guest_count' => :'guestCount',
        :'total_price' => :'totalPrice',
        :'currency' => :'currency',
        :'payout' => :'payout',
        :'payout_currency' => :'payoutCurrency',
        :'price_breakdown' => :'priceBreakdown',
        :'custom_fields' => :'customFields',
        :'cancellation_policy' => :'cancellationPolicy',
        :'cancellation_reason' => :'cancellationReason',
        :'cancellation_date' => :'cancellationDate',
        :'free_cancellation_until' => :'freeCancellationUntil',
        :'rate_plan_id' => :'ratePlanId',
        :'rate_plan_name' => :'ratePlanName',
        :'host_notes' => :'hostNotes',
        :'guest_notes' => :'guestNotes',
        :'internal_notes' => :'internalNotes',
        :'time_zone' => :'timeZone',
        :'check_in_time' => :'checkInTime',
        :'check_out_time' => :'checkOutTime',
        :'customer_id' => :'customerId',
        :'airbnb_host_id' => :'airbnbHostId',
        :'booked_at' => :'bookedAt',
        :'created_at' => :'createdAt',
        :'updated_at' => :'updatedAt',
        :'airbnb' => :'airbnb'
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
        :'id' => :'String',
        :'reservation_id' => :'String',
        :'confirmation_code' => :'String',
        :'listing_id' => :'String',
        :'airbnb_listing_id' => :'String',
        :'account_id' => :'String',
        :'account_name' => :'String',
        :'guest_id' => :'String',
        :'guest_airbnb_id' => :'String',
        :'platform' => :'String',
        :'pms_source' => :'String',
        :'booking_reservation_number' => :'String',
        :'unit_external_id' => :'String',
        :'unit_name' => :'String',
        :'status' => :'String',
        :'payment_status' => :'String',
        :'check_in' => :'Date',
        :'check_out' => :'Date',
        :'guest_details' => :'Hash<String, Object>',
        :'guest_name' => :'String',
        :'guest_count' => :'Integer',
        :'total_price' => :'String',
        :'currency' => :'String',
        :'payout' => :'Float',
        :'payout_currency' => :'String',
        :'price_breakdown' => :'Hash<String, Object>',
        :'custom_fields' => :'Hash<String, Object>',
        :'cancellation_policy' => :'String',
        :'cancellation_reason' => :'String',
        :'cancellation_date' => :'Time',
        :'free_cancellation_until' => :'Time',
        :'rate_plan_id' => :'String',
        :'rate_plan_name' => :'String',
        :'host_notes' => :'String',
        :'guest_notes' => :'String',
        :'internal_notes' => :'String',
        :'time_zone' => :'String',
        :'check_in_time' => :'String',
        :'check_out_time' => :'String',
        :'customer_id' => :'String',
        :'airbnb_host_id' => :'String',
        :'booked_at' => :'Time',
        :'created_at' => :'Time',
        :'updated_at' => :'Time',
        :'airbnb' => :'AirbnbReservation'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'airbnb_listing_id',
        :'account_id',
        :'account_name',
        :'guest_id',
        :'guest_airbnb_id',
        :'platform',
        :'pms_source',
        :'booking_reservation_number',
        :'unit_external_id',
        :'unit_name',
        :'payment_status',
        :'guest_details',
        :'guest_name',
        :'guest_count',
        :'total_price',
        :'currency',
        :'payout',
        :'payout_currency',
        :'price_breakdown',
        :'custom_fields',
        :'cancellation_policy',
        :'cancellation_reason',
        :'cancellation_date',
        :'free_cancellation_until',
        :'rate_plan_id',
        :'rate_plan_name',
        :'host_notes',
        :'guest_notes',
        :'internal_notes',
        :'time_zone',
        :'check_in_time',
        :'check_out_time',
        :'customer_id',
        :'airbnb_host_id',
        :'booked_at',
        :'airbnb'
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::AirbnbReservationDetail` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::AirbnbReservationDetail`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'id')
        self.id = attributes[:'id']
      else
        self.id = nil
      end

      if attributes.key?(:'reservation_id')
        self.reservation_id = attributes[:'reservation_id']
      else
        self.reservation_id = nil
      end

      if attributes.key?(:'confirmation_code')
        self.confirmation_code = attributes[:'confirmation_code']
      else
        self.confirmation_code = nil
      end

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      else
        self.listing_id = nil
      end

      if attributes.key?(:'airbnb_listing_id')
        self.airbnb_listing_id = attributes[:'airbnb_listing_id']
      else
        self.airbnb_listing_id = nil
      end

      if attributes.key?(:'account_id')
        self.account_id = attributes[:'account_id']
      else
        self.account_id = nil
      end

      if attributes.key?(:'account_name')
        self.account_name = attributes[:'account_name']
      else
        self.account_name = nil
      end

      if attributes.key?(:'guest_id')
        self.guest_id = attributes[:'guest_id']
      end

      if attributes.key?(:'guest_airbnb_id')
        self.guest_airbnb_id = attributes[:'guest_airbnb_id']
      else
        self.guest_airbnb_id = nil
      end

      if attributes.key?(:'platform')
        self.platform = attributes[:'platform']
      end

      if attributes.key?(:'pms_source')
        self.pms_source = attributes[:'pms_source']
      end

      if attributes.key?(:'booking_reservation_number')
        self.booking_reservation_number = attributes[:'booking_reservation_number']
      end

      if attributes.key?(:'unit_external_id')
        self.unit_external_id = attributes[:'unit_external_id']
      end

      if attributes.key?(:'unit_name')
        self.unit_name = attributes[:'unit_name']
      end

      if attributes.key?(:'status')
        self.status = attributes[:'status']
      else
        self.status = nil
      end

      if attributes.key?(:'payment_status')
        self.payment_status = attributes[:'payment_status']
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

      if attributes.key?(:'guest_details')
        if (value = attributes[:'guest_details']).is_a?(Hash)
          self.guest_details = value
        end
      end

      if attributes.key?(:'guest_name')
        self.guest_name = attributes[:'guest_name']
      else
        self.guest_name = nil
      end

      if attributes.key?(:'guest_count')
        self.guest_count = attributes[:'guest_count']
      else
        self.guest_count = nil
      end

      if attributes.key?(:'total_price')
        self.total_price = attributes[:'total_price']
      else
        self.total_price = nil
      end

      if attributes.key?(:'currency')
        self.currency = attributes[:'currency']
      else
        self.currency = nil
      end

      if attributes.key?(:'payout')
        self.payout = attributes[:'payout']
      else
        self.payout = nil
      end

      if attributes.key?(:'payout_currency')
        self.payout_currency = attributes[:'payout_currency']
      else
        self.payout_currency = nil
      end

      if attributes.key?(:'price_breakdown')
        if (value = attributes[:'price_breakdown']).is_a?(Hash)
          self.price_breakdown = value
        end
      end

      if attributes.key?(:'custom_fields')
        if (value = attributes[:'custom_fields']).is_a?(Hash)
          self.custom_fields = value
        end
      end

      if attributes.key?(:'cancellation_policy')
        self.cancellation_policy = attributes[:'cancellation_policy']
      end

      if attributes.key?(:'cancellation_reason')
        self.cancellation_reason = attributes[:'cancellation_reason']
      end

      if attributes.key?(:'cancellation_date')
        self.cancellation_date = attributes[:'cancellation_date']
      end

      if attributes.key?(:'free_cancellation_until')
        self.free_cancellation_until = attributes[:'free_cancellation_until']
      end

      if attributes.key?(:'rate_plan_id')
        self.rate_plan_id = attributes[:'rate_plan_id']
      end

      if attributes.key?(:'rate_plan_name')
        self.rate_plan_name = attributes[:'rate_plan_name']
      end

      if attributes.key?(:'host_notes')
        self.host_notes = attributes[:'host_notes']
      end

      if attributes.key?(:'guest_notes')
        self.guest_notes = attributes[:'guest_notes']
      end

      if attributes.key?(:'internal_notes')
        self.internal_notes = attributes[:'internal_notes']
      end

      if attributes.key?(:'time_zone')
        self.time_zone = attributes[:'time_zone']
      end

      if attributes.key?(:'check_in_time')
        self.check_in_time = attributes[:'check_in_time']
      end

      if attributes.key?(:'check_out_time')
        self.check_out_time = attributes[:'check_out_time']
      end

      if attributes.key?(:'customer_id')
        self.customer_id = attributes[:'customer_id']
      end

      if attributes.key?(:'airbnb_host_id')
        self.airbnb_host_id = attributes[:'airbnb_host_id']
      end

      if attributes.key?(:'booked_at')
        self.booked_at = attributes[:'booked_at']
      end

      if attributes.key?(:'created_at')
        self.created_at = attributes[:'created_at']
      end

      if attributes.key?(:'updated_at')
        self.updated_at = attributes[:'updated_at']
      end

      if attributes.key?(:'airbnb')
        self.airbnb = attributes[:'airbnb']
      else
        self.airbnb = nil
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

      if @reservation_id.nil?
        invalid_properties.push('invalid value for "reservation_id", reservation_id cannot be nil.')
      end

      if @confirmation_code.nil?
        invalid_properties.push('invalid value for "confirmation_code", confirmation_code cannot be nil.')
      end

      if @listing_id.nil?
        invalid_properties.push('invalid value for "listing_id", listing_id cannot be nil.')
      end

      if @status.nil?
        invalid_properties.push('invalid value for "status", status cannot be nil.')
      end

      if @check_in.nil?
        invalid_properties.push('invalid value for "check_in", check_in cannot be nil.')
      end

      if @check_out.nil?
        invalid_properties.push('invalid value for "check_out", check_out cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @id.nil?
      return false if @reservation_id.nil?
      return false if @confirmation_code.nil?
      return false if @listing_id.nil?
      return false if @status.nil?
      return false if @check_in.nil?
      return false if @check_out.nil?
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
    # @param [Object] reservation_id Value to be assigned
    def reservation_id=(reservation_id)
      if reservation_id.nil?
        fail ArgumentError, 'reservation_id cannot be nil'
      end

      @reservation_id = reservation_id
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
    # @param [Object] listing_id Value to be assigned
    def listing_id=(listing_id)
      if listing_id.nil?
        fail ArgumentError, 'listing_id cannot be nil'
      end

      @listing_id = listing_id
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

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          id == o.id &&
          reservation_id == o.reservation_id &&
          confirmation_code == o.confirmation_code &&
          listing_id == o.listing_id &&
          airbnb_listing_id == o.airbnb_listing_id &&
          account_id == o.account_id &&
          account_name == o.account_name &&
          guest_id == o.guest_id &&
          guest_airbnb_id == o.guest_airbnb_id &&
          platform == o.platform &&
          pms_source == o.pms_source &&
          booking_reservation_number == o.booking_reservation_number &&
          unit_external_id == o.unit_external_id &&
          unit_name == o.unit_name &&
          status == o.status &&
          payment_status == o.payment_status &&
          check_in == o.check_in &&
          check_out == o.check_out &&
          guest_details == o.guest_details &&
          guest_name == o.guest_name &&
          guest_count == o.guest_count &&
          total_price == o.total_price &&
          currency == o.currency &&
          payout == o.payout &&
          payout_currency == o.payout_currency &&
          price_breakdown == o.price_breakdown &&
          custom_fields == o.custom_fields &&
          cancellation_policy == o.cancellation_policy &&
          cancellation_reason == o.cancellation_reason &&
          cancellation_date == o.cancellation_date &&
          free_cancellation_until == o.free_cancellation_until &&
          rate_plan_id == o.rate_plan_id &&
          rate_plan_name == o.rate_plan_name &&
          host_notes == o.host_notes &&
          guest_notes == o.guest_notes &&
          internal_notes == o.internal_notes &&
          time_zone == o.time_zone &&
          check_in_time == o.check_in_time &&
          check_out_time == o.check_out_time &&
          customer_id == o.customer_id &&
          airbnb_host_id == o.airbnb_host_id &&
          booked_at == o.booked_at &&
          created_at == o.created_at &&
          updated_at == o.updated_at &&
          airbnb == o.airbnb
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [id, reservation_id, confirmation_code, listing_id, airbnb_listing_id, account_id, account_name, guest_id, guest_airbnb_id, platform, pms_source, booking_reservation_number, unit_external_id, unit_name, status, payment_status, check_in, check_out, guest_details, guest_name, guest_count, total_price, currency, payout, payout_currency, price_breakdown, custom_fields, cancellation_policy, cancellation_reason, cancellation_date, free_cancellation_until, rate_plan_id, rate_plan_name, host_notes, guest_notes, internal_notes, time_zone, check_in_time, check_out_time, customer_id, airbnb_host_id, booked_at, created_at, updated_at, airbnb].hash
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
