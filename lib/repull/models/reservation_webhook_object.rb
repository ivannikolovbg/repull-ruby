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
  # Lightweight reservation snapshot delivered as `data.object` on every reservation webhook event. Stable across `reservation.created`, `reservation.updated`, and `reservation.cancelled`. Fetch the full reservation via `GET /v1/reservations/{id}` if you need pricing, guest contact info, or audit history — those are deliberately omitted to keep deliveries small.  **Stay terms are the one exception to that rule.** `cancellationPolicy`, `checkInTime` and `checkOutTime` ride on every delivery, because the decisions they drive — is a refund owed, when can housekeeping turn the unit over — are made at the moment the webhook lands, not on a follow-up fetch. They are operational parameters of the booking, not contact or payment data. Guest email, payment method and payment reference stay off the snapshot; see `GET /v1/reservations/{id}`.  All three are `null` when the source channel did not supply them. They are never defaulted: a fabricated policy is worse than a missing one.
  class ReservationWebhookObject < ApiModelBase
    # Repull-internal reservation id. Pass to `GET /v1/reservations/{id}`.
    attr_accessor :id

    # Channel-side confirmation code (Airbnb HM-prefixed, Booking.com numeric, etc.). Stable across the lifetime of the reservation.
    attr_accessor :uid

    # Source channel — `airbnb`, `booking`, `vrbo`, `direct`, `owner`, `mid_stay_clean`, etc.
    attr_accessor :channel

    # Repull listing id this reservation is on.
    attr_accessor :listing_id

    # Workspace (customer) id this reservation belongs to.
    attr_accessor :customer_id

    # Check-in date (local property date, no timezone).
    attr_accessor :checkin_date

    # Check-out date (local property date, no timezone).
    attr_accessor :checkout_date

    # Lifecycle status — typically `confirmed`, `cancelled`, `pending`, `inquiry`.
    attr_accessor :status

    # On a `cancelled` reservation: how it ended, as `Reservation.statusDetail` — including `no_show` (a reported no-show) and `cancelled_invalid_card` (cancelled because the card was invalid). Absent otherwise.
    attr_accessor :status_detail

    # Cancellation policy the booking was made under, **verbatim from the source channel** — not normalised, because the codes do not mean the same thing across channels.  - Airbnb, Vrbo, direct and owner bookings carry a named code: `flexible`, `moderate`, `firm_14`, `strict_14_with_grace_period`, `better_strict_with_grace_period`, `super_strict_30`, `super_strict_60`, `tiered_pricing_non_refundable`, `long_term_flexible`, `flexible_new`. - **Booking.com carries its numeric policy id as a string** (`\"1\"`, `\"74\"`, `\"121\"`). It is not self-describing — resolve it against the property's policy set on Booking.com.  `null` when the channel supplied none (iCal-imported bookings, some legacy direct rows).
    attr_accessor :cancellation_policy

    # Local check-in time, `HH:MM` on a 24-hour clock in the **property's own timezone** — not UTC, and not the subscriber's. Usually inherited from the listing policy, but per-reservation where the channel or an agreed early check-in overrides it. `null` when unknown.
    attr_accessor :check_in_time

    # Local check-out time, `HH:MM` on a 24-hour clock in the property's own timezone. Pair it with `checkoutDate` to schedule the turnover. `null` when unknown.
    attr_accessor :check_out_time

    # What the guest wrote with the booking — on Booking.com, the estimated arrival time and special requests, or on a Request to Book the message the guest asked with. Free text. `null` when there were none.
    attr_accessor :guest_notes

    # The conversation with this guest — pass it to `GET /v1/conversations/{id}` and `/v1/conversations/{id}/messages`. It is the same conversation from inquiry through pre-approval to the confirmed booking, and the same id the message webhooks carry, so a booking links straight to the messages that led to it. `null` when the channel has no conversation for this booking.
    attr_accessor :conversation_id

    # The channel's own id for that conversation (Airbnb thread id, Booking.com conversation id, …). `null` when there is none.
    attr_accessor :external_thread_id

    # The inquiry this booking came from (`GET /v1/inquiries`), when the guest asked before booking. When an inquiry turns into a booking, `inquiry.updated` fires with `status: \"booked\"` and this reservation's id. `null` for bookings with no inquiry.
    attr_accessor :inquiry_id

    # Same as `ratePlan` on `GET /v1/reservations/{id}`.
    attr_accessor :rate_plan

    # Same as `salesChannel` on `GET /v1/reservations/{id}`.
    attr_accessor :sales_channel

    # Same as `promotions` on `GET /v1/reservations/{id}`.
    attr_accessor :promotions

    # Same as `extraBeds` on `GET /v1/reservations/{id}`.
    attr_accessor :extra_beds

    # Same as `specialRequests` on `GET /v1/reservations/{id}`.
    attr_accessor :special_requests

    # Same as `paymentCollection` on `GET /v1/reservations/{id}`.
    attr_accessor :payment_collection

    # Same as `card` on `GET /v1/reservations/{id}`: only with the card vault on.
    attr_accessor :card

    attr_accessor :primary_guest

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'id' => :'id',
        :'uid' => :'uid',
        :'channel' => :'channel',
        :'listing_id' => :'listingId',
        :'customer_id' => :'customerId',
        :'checkin_date' => :'checkinDate',
        :'checkout_date' => :'checkoutDate',
        :'status' => :'status',
        :'status_detail' => :'statusDetail',
        :'cancellation_policy' => :'cancellationPolicy',
        :'check_in_time' => :'checkInTime',
        :'check_out_time' => :'checkOutTime',
        :'guest_notes' => :'guestNotes',
        :'conversation_id' => :'conversationId',
        :'external_thread_id' => :'externalThreadId',
        :'inquiry_id' => :'inquiryId',
        :'rate_plan' => :'ratePlan',
        :'sales_channel' => :'salesChannel',
        :'promotions' => :'promotions',
        :'extra_beds' => :'extraBeds',
        :'special_requests' => :'specialRequests',
        :'payment_collection' => :'paymentCollection',
        :'card' => :'card',
        :'primary_guest' => :'primaryGuest'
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
        :'id' => :'Integer',
        :'uid' => :'String',
        :'channel' => :'String',
        :'listing_id' => :'Integer',
        :'customer_id' => :'Integer',
        :'checkin_date' => :'Date',
        :'checkout_date' => :'Date',
        :'status' => :'String',
        :'status_detail' => :'String',
        :'cancellation_policy' => :'String',
        :'check_in_time' => :'String',
        :'check_out_time' => :'String',
        :'guest_notes' => :'String',
        :'conversation_id' => :'String',
        :'external_thread_id' => :'String',
        :'inquiry_id' => :'String',
        :'rate_plan' => :'ReservationBookingRatePlan',
        :'sales_channel' => :'ReservationSalesChannel',
        :'promotions' => :'Array<ReservationPromotion>',
        :'extra_beds' => :'ReservationExtraBeds',
        :'special_requests' => :'Array<String>',
        :'payment_collection' => :'ReservationPaymentCollection',
        :'card' => :'VaultCard',
        :'primary_guest' => :'ReservationWebhookObjectPrimaryGuest'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'cancellation_policy',
        :'check_in_time',
        :'check_out_time',
        :'guest_notes',
        :'conversation_id',
        :'external_thread_id',
        :'inquiry_id',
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
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ReservationWebhookObject` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ReservationWebhookObject`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'id')
        self.id = attributes[:'id']
      else
        self.id = nil
      end

      if attributes.key?(:'uid')
        self.uid = attributes[:'uid']
      else
        self.uid = nil
      end

      if attributes.key?(:'channel')
        self.channel = attributes[:'channel']
      else
        self.channel = nil
      end

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      else
        self.listing_id = nil
      end

      if attributes.key?(:'customer_id')
        self.customer_id = attributes[:'customer_id']
      else
        self.customer_id = nil
      end

      if attributes.key?(:'checkin_date')
        self.checkin_date = attributes[:'checkin_date']
      else
        self.checkin_date = nil
      end

      if attributes.key?(:'checkout_date')
        self.checkout_date = attributes[:'checkout_date']
      else
        self.checkout_date = nil
      end

      if attributes.key?(:'status')
        self.status = attributes[:'status']
      else
        self.status = nil
      end

      if attributes.key?(:'status_detail')
        self.status_detail = attributes[:'status_detail']
      end

      if attributes.key?(:'cancellation_policy')
        self.cancellation_policy = attributes[:'cancellation_policy']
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

      if attributes.key?(:'primary_guest')
        self.primary_guest = attributes[:'primary_guest']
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

      if @uid.nil?
        invalid_properties.push('invalid value for "uid", uid cannot be nil.')
      end

      if @channel.nil?
        invalid_properties.push('invalid value for "channel", channel cannot be nil.')
      end

      if @listing_id.nil?
        invalid_properties.push('invalid value for "listing_id", listing_id cannot be nil.')
      end

      if @customer_id.nil?
        invalid_properties.push('invalid value for "customer_id", customer_id cannot be nil.')
      end

      if @checkin_date.nil?
        invalid_properties.push('invalid value for "checkin_date", checkin_date cannot be nil.')
      end

      if @checkout_date.nil?
        invalid_properties.push('invalid value for "checkout_date", checkout_date cannot be nil.')
      end

      if @status.nil?
        invalid_properties.push('invalid value for "status", status cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @id.nil?
      return false if @uid.nil?
      return false if @channel.nil?
      return false if @listing_id.nil?
      return false if @customer_id.nil?
      return false if @checkin_date.nil?
      return false if @checkout_date.nil?
      return false if @status.nil?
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
    # @param [Object] uid Value to be assigned
    def uid=(uid)
      if uid.nil?
        fail ArgumentError, 'uid cannot be nil'
      end

      @uid = uid
    end

    # Custom attribute writer method with validation
    # @param [Object] channel Value to be assigned
    def channel=(channel)
      if channel.nil?
        fail ArgumentError, 'channel cannot be nil'
      end

      @channel = channel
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
    # @param [Object] customer_id Value to be assigned
    def customer_id=(customer_id)
      if customer_id.nil?
        fail ArgumentError, 'customer_id cannot be nil'
      end

      @customer_id = customer_id
    end

    # Custom attribute writer method with validation
    # @param [Object] checkin_date Value to be assigned
    def checkin_date=(checkin_date)
      if checkin_date.nil?
        fail ArgumentError, 'checkin_date cannot be nil'
      end

      @checkin_date = checkin_date
    end

    # Custom attribute writer method with validation
    # @param [Object] checkout_date Value to be assigned
    def checkout_date=(checkout_date)
      if checkout_date.nil?
        fail ArgumentError, 'checkout_date cannot be nil'
      end

      @checkout_date = checkout_date
    end

    # Custom attribute writer method with validation
    # @param [Object] status Value to be assigned
    def status=(status)
      if status.nil?
        fail ArgumentError, 'status cannot be nil'
      end

      @status = status
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          id == o.id &&
          uid == o.uid &&
          channel == o.channel &&
          listing_id == o.listing_id &&
          customer_id == o.customer_id &&
          checkin_date == o.checkin_date &&
          checkout_date == o.checkout_date &&
          status == o.status &&
          status_detail == o.status_detail &&
          cancellation_policy == o.cancellation_policy &&
          check_in_time == o.check_in_time &&
          check_out_time == o.check_out_time &&
          guest_notes == o.guest_notes &&
          conversation_id == o.conversation_id &&
          external_thread_id == o.external_thread_id &&
          inquiry_id == o.inquiry_id &&
          rate_plan == o.rate_plan &&
          sales_channel == o.sales_channel &&
          promotions == o.promotions &&
          extra_beds == o.extra_beds &&
          special_requests == o.special_requests &&
          payment_collection == o.payment_collection &&
          card == o.card &&
          primary_guest == o.primary_guest
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [id, uid, channel, listing_id, customer_id, checkin_date, checkout_date, status, status_detail, cancellation_policy, check_in_time, check_out_time, guest_notes, conversation_id, external_thread_id, inquiry_id, rate_plan, sales_channel, promotions, extra_beds, special_requests, payment_collection, card, primary_guest].hash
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
