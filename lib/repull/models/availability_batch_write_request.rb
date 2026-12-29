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
  class AvailabilityBatchWriteRequest < ApiModelBase
    # Block or unblock the dates.
    attr_accessor :available

    # Nightly base price.
    attr_accessor :price

    attr_accessor :min_nights

    # Maximum stay for an arrival on these dates. Sent to Airbnb and Booking.com. Vrbo has no per-date maximum stay, so it is not sent there.
    attr_accessor :max_nights

    # No check-in on these dates (`true`), or check-in allowed again (`false`). Sent to Airbnb, Booking.com and Vrbo. Leaving it out keeps the current value.
    attr_accessor :closed_to_arrival

    # No check-out on these dates (`true`), or check-out allowed again (`false`). Sent to Airbnb, Booking.com and Vrbo. Leaving it out keeps the current value.
    attr_accessor :closed_to_departure

    # Rooms to sell on these dates, for a listing that sells several identical rooms (`unitCount` > 1, e.g. a Booking.com room type or an Airbnb multi-unit listing). Up to the listing's `unitCount`. Refused with `409 managed_by_pms` on a hotel PMS room type (Cloudbeds, Mews) — its PMS owns the room count — and with `409 invalid_state` above 1 on a listing whose units only Airbnb counts until multi-unit is turned on (`PATCH /v1/listings/{id}` `unitCount`). `capabilities.inventory.unitsToSell` on `GET /v1/listings/{id}` says whether it is writable.
    attr_accessor :available_units

    # ISO dates. Capped at 731 — Airbnb refuses calendar writes spanning more.
    attr_accessor :dates

    attr_accessor :property_ids

    # Send the change to these channels only; the calendars are written either way. A `price` with `channels` is the price those channels show.
    attr_accessor :channels

    # Several changes in one write, each with its own nights, applied to every property. Instead of `dates` + values.
    attr_accessor :operations

    # With `endDate`, instead of `dates` (inclusive).
    attr_accessor :start_date

    attr_accessor :end_date

    # Airbnb: why blocked nights are blocked.
    attr_accessor :busy_subtype

    # Airbnb: the nights' note.
    attr_accessor :notes

    class EnumAttributeValidator
      attr_reader :datatype
      attr_reader :allowable_values

      def initialize(datatype, allowable_values)
        @allowable_values = allowable_values.map do |value|
          case datatype.to_s
          when /Integer/i
            value.to_i
          when /Float/i
            value.to_f
          else
            value
          end
        end
      end

      def valid?(value)
        !value || allowable_values.include?(value)
      end
    end

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'available' => :'available',
        :'price' => :'price',
        :'min_nights' => :'minNights',
        :'max_nights' => :'maxNights',
        :'closed_to_arrival' => :'closedToArrival',
        :'closed_to_departure' => :'closedToDeparture',
        :'available_units' => :'availableUnits',
        :'dates' => :'dates',
        :'property_ids' => :'propertyIds',
        :'channels' => :'channels',
        :'operations' => :'operations',
        :'start_date' => :'startDate',
        :'end_date' => :'endDate',
        :'busy_subtype' => :'busySubtype',
        :'notes' => :'notes'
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
        :'available' => :'Boolean',
        :'price' => :'Float',
        :'min_nights' => :'Integer',
        :'max_nights' => :'Integer',
        :'closed_to_arrival' => :'Boolean',
        :'closed_to_departure' => :'Boolean',
        :'available_units' => :'Integer',
        :'dates' => :'Array<Date>',
        :'property_ids' => :'Array<Integer>',
        :'channels' => :'Array<String>',
        :'operations' => :'Array<ChannelScopedAvailabilityChange>',
        :'start_date' => :'Date',
        :'end_date' => :'Date',
        :'busy_subtype' => :'String',
        :'notes' => :'String'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
      ])
    end

    # List of class defined in allOf (OpenAPI v3)
    def self.openapi_all_of
      [
      :'AvailabilityWriteRequest'
      ]
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::AvailabilityBatchWriteRequest` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::AvailabilityBatchWriteRequest`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'available')
        self.available = attributes[:'available']
      end

      if attributes.key?(:'price')
        self.price = attributes[:'price']
      end

      if attributes.key?(:'min_nights')
        self.min_nights = attributes[:'min_nights']
      end

      if attributes.key?(:'max_nights')
        self.max_nights = attributes[:'max_nights']
      end

      if attributes.key?(:'closed_to_arrival')
        self.closed_to_arrival = attributes[:'closed_to_arrival']
      end

      if attributes.key?(:'closed_to_departure')
        self.closed_to_departure = attributes[:'closed_to_departure']
      end

      if attributes.key?(:'available_units')
        self.available_units = attributes[:'available_units']
      end

      if attributes.key?(:'dates')
        if (value = attributes[:'dates']).is_a?(Array)
          self.dates = value
        end
      else
        self.dates = nil
      end

      if attributes.key?(:'property_ids')
        if (value = attributes[:'property_ids']).is_a?(Array)
          self.property_ids = value
        end
      else
        self.property_ids = nil
      end

      if attributes.key?(:'channels')
        if (value = attributes[:'channels']).is_a?(Array)
          self.channels = value
        end
      end

      if attributes.key?(:'operations')
        if (value = attributes[:'operations']).is_a?(Array)
          self.operations = value
        end
      end

      if attributes.key?(:'start_date')
        self.start_date = attributes[:'start_date']
      end

      if attributes.key?(:'end_date')
        self.end_date = attributes[:'end_date']
      end

      if attributes.key?(:'busy_subtype')
        self.busy_subtype = attributes[:'busy_subtype']
      end

      if attributes.key?(:'notes')
        self.notes = attributes[:'notes']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if !@min_nights.nil? && @min_nights < 1
        invalid_properties.push('invalid value for "min_nights", must be greater than or equal to 1.')
      end

      if !@max_nights.nil? && @max_nights < 1
        invalid_properties.push('invalid value for "max_nights", must be greater than or equal to 1.')
      end

      if !@available_units.nil? && @available_units < 0
        invalid_properties.push('invalid value for "available_units", must be greater than or equal to 0.')
      end

      if @dates.nil?
        invalid_properties.push('invalid value for "dates", dates cannot be nil.')
      end

      if @dates.length > 731
        invalid_properties.push('invalid value for "dates", number of items must be less than or equal to 731.')
      end

      if @property_ids.nil?
        invalid_properties.push('invalid value for "property_ids", property_ids cannot be nil.')
      end

      if @property_ids.length > 500
        invalid_properties.push('invalid value for "property_ids", number of items must be less than or equal to 500.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if !@min_nights.nil? && @min_nights < 1
      return false if !@max_nights.nil? && @max_nights < 1
      return false if !@available_units.nil? && @available_units < 0
      return false if @dates.nil?
      return false if @dates.length > 731
      return false if @property_ids.nil?
      return false if @property_ids.length > 500
      busy_subtype_validator = EnumAttributeValidator.new('String', ["BLOCKED_BY_HOST", "OUTSIDE_RESERVATION"])
      return false unless busy_subtype_validator.valid?(@busy_subtype)
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] min_nights Value to be assigned
    def min_nights=(min_nights)
      if min_nights.nil?
        fail ArgumentError, 'min_nights cannot be nil'
      end

      if min_nights < 1
        fail ArgumentError, 'invalid value for "min_nights", must be greater than or equal to 1.'
      end

      @min_nights = min_nights
    end

    # Custom attribute writer method with validation
    # @param [Object] max_nights Value to be assigned
    def max_nights=(max_nights)
      if max_nights.nil?
        fail ArgumentError, 'max_nights cannot be nil'
      end

      if max_nights < 1
        fail ArgumentError, 'invalid value for "max_nights", must be greater than or equal to 1.'
      end

      @max_nights = max_nights
    end

    # Custom attribute writer method with validation
    # @param [Object] available_units Value to be assigned
    def available_units=(available_units)
      if available_units.nil?
        fail ArgumentError, 'available_units cannot be nil'
      end

      if available_units < 0
        fail ArgumentError, 'invalid value for "available_units", must be greater than or equal to 0.'
      end

      @available_units = available_units
    end

    # Custom attribute writer method with validation
    # @param [Object] dates Value to be assigned
    def dates=(dates)
      if dates.nil?
        fail ArgumentError, 'dates cannot be nil'
      end

      if dates.length > 731
        fail ArgumentError, 'invalid value for "dates", number of items must be less than or equal to 731.'
      end

      @dates = dates
    end

    # Custom attribute writer method with validation
    # @param [Object] property_ids Value to be assigned
    def property_ids=(property_ids)
      if property_ids.nil?
        fail ArgumentError, 'property_ids cannot be nil'
      end

      if property_ids.length > 500
        fail ArgumentError, 'invalid value for "property_ids", number of items must be less than or equal to 500.'
      end

      @property_ids = property_ids
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] busy_subtype Object to be assigned
    def busy_subtype=(busy_subtype)
      validator = EnumAttributeValidator.new('String', ["BLOCKED_BY_HOST", "OUTSIDE_RESERVATION"])
      unless validator.valid?(busy_subtype)
        fail ArgumentError, "invalid value for \"busy_subtype\", must be one of #{validator.allowable_values}."
      end
      @busy_subtype = busy_subtype
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          available == o.available &&
          price == o.price &&
          min_nights == o.min_nights &&
          max_nights == o.max_nights &&
          closed_to_arrival == o.closed_to_arrival &&
          closed_to_departure == o.closed_to_departure &&
          available_units == o.available_units &&
          dates == o.dates &&
          property_ids == o.property_ids &&
          channels == o.channels &&
          operations == o.operations &&
          start_date == o.start_date &&
          end_date == o.end_date &&
          busy_subtype == o.busy_subtype &&
          notes == o.notes
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [available, price, min_nights, max_nights, closed_to_arrival, closed_to_departure, available_units, dates, property_ids, channels, operations, start_date, end_date, busy_subtype, notes].hash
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
