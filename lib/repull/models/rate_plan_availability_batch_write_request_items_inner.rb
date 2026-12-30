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
  class RatePlanAvailabilityBatchWriteRequestItemsInner < ApiModelBase
    attr_accessor :dates

    # `booking:<id>` (or the bare Booking.com id). Expedia plans are not taken in a batch.
    attr_accessor :rate_plan_id

    attr_accessor :channels

    # Nightly price. The guest count is the rate plan's own (read from Booking.com). Expedia: only on a property with `pricingModel: per_day`.
    attr_accessor :price

    # Instead of `price`. Booking.com: the price for the rate plan's full occupancy (the entry with the most guests) and, optionally, a single-guest price (`guests: 1`); prices for other guest counts come from occupancy rules (`PATCH /v1/listings/{id}/rate-plans/{ratePlanId}` with `occupancyRules`). Expedia: a rate for each guest count you send (1 up to the room type's maximum), on a property with `pricingModel: occupancy_based` only — on a `per_day` property it is `422 pricing_model_not_supported`, naming the model and how to switch.
    attr_accessor :occupancy_prices

    # ISO currency of the prices. Defaults to the listing's currency.
    attr_accessor :currency

    # Minimum stay through these nights. `0` clears it.
    attr_accessor :min_nights

    attr_accessor :max_nights

    # Minimum stay for a stay arriving on these nights.
    attr_accessor :min_nights_arrival

    attr_accessor :max_nights_arrival

    # Advance booking window, minimum: how far ahead of arrival a booking must be made, as Booking.com takes it — days and/or hours as `nD`, `nH` or `nDnH` (`2D`, `12H`, `1D6H`), at most `360D`; `0D` removes it. Each night keeps its own open/closed status.
    attr_accessor :min_advance_res

    # Advance booking window, maximum: how far ahead of arrival a booking may be made. Same format as `minAdvanceRes`.
    attr_accessor :max_advance_res

    attr_accessor :closed_to_arrival

    attr_accessor :closed_to_departure

    # `false` stops sale of the room on Booking.com on these dates (same as `closed: true`).
    attr_accessor :available

    # Booking.com stop-sell for the room on these dates.
    attr_accessor :closed

    # Rooms to sell.
    attr_accessor :available_units

    # Read prices and restrictions back off Booking.com after the write, so `applied` says what Booking.com holds.
    attr_accessor :verify

    # The listing (Booking.com room) to write.
    attr_accessor :property_id

    # The Booking.com property, when the listing is published under several.
    attr_accessor :hotel_id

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
        :'dates' => :'dates',
        :'rate_plan_id' => :'ratePlanId',
        :'channels' => :'channels',
        :'price' => :'price',
        :'occupancy_prices' => :'occupancyPrices',
        :'currency' => :'currency',
        :'min_nights' => :'minNights',
        :'max_nights' => :'maxNights',
        :'min_nights_arrival' => :'minNightsArrival',
        :'max_nights_arrival' => :'maxNightsArrival',
        :'min_advance_res' => :'minAdvanceRes',
        :'max_advance_res' => :'maxAdvanceRes',
        :'closed_to_arrival' => :'closedToArrival',
        :'closed_to_departure' => :'closedToDeparture',
        :'available' => :'available',
        :'closed' => :'closed',
        :'available_units' => :'availableUnits',
        :'verify' => :'verify',
        :'property_id' => :'propertyId',
        :'hotel_id' => :'hotelId'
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
        :'dates' => :'Array<Date>',
        :'rate_plan_id' => :'String',
        :'channels' => :'Array<String>',
        :'price' => :'Float',
        :'occupancy_prices' => :'Array<OccupancyPrice>',
        :'currency' => :'String',
        :'min_nights' => :'Integer',
        :'max_nights' => :'Integer',
        :'min_nights_arrival' => :'Integer',
        :'max_nights_arrival' => :'Integer',
        :'min_advance_res' => :'String',
        :'max_advance_res' => :'String',
        :'closed_to_arrival' => :'Boolean',
        :'closed_to_departure' => :'Boolean',
        :'available' => :'Boolean',
        :'closed' => :'Boolean',
        :'available_units' => :'Integer',
        :'verify' => :'Boolean',
        :'property_id' => :'Integer',
        :'hotel_id' => :'String'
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
      :'RatePlanAvailabilityWriteRequest'
      ]
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::RatePlanAvailabilityBatchWriteRequestItemsInner` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::RatePlanAvailabilityBatchWriteRequestItemsInner`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'dates')
        if (value = attributes[:'dates']).is_a?(Array)
          self.dates = value
        end
      else
        self.dates = nil
      end

      if attributes.key?(:'rate_plan_id')
        self.rate_plan_id = attributes[:'rate_plan_id']
      else
        self.rate_plan_id = nil
      end

      if attributes.key?(:'channels')
        if (value = attributes[:'channels']).is_a?(Array)
          self.channels = value
        end
      end

      if attributes.key?(:'price')
        self.price = attributes[:'price']
      end

      if attributes.key?(:'occupancy_prices')
        if (value = attributes[:'occupancy_prices']).is_a?(Array)
          self.occupancy_prices = value
        end
      end

      if attributes.key?(:'currency')
        self.currency = attributes[:'currency']
      end

      if attributes.key?(:'min_nights')
        self.min_nights = attributes[:'min_nights']
      end

      if attributes.key?(:'max_nights')
        self.max_nights = attributes[:'max_nights']
      end

      if attributes.key?(:'min_nights_arrival')
        self.min_nights_arrival = attributes[:'min_nights_arrival']
      end

      if attributes.key?(:'max_nights_arrival')
        self.max_nights_arrival = attributes[:'max_nights_arrival']
      end

      if attributes.key?(:'min_advance_res')
        self.min_advance_res = attributes[:'min_advance_res']
      end

      if attributes.key?(:'max_advance_res')
        self.max_advance_res = attributes[:'max_advance_res']
      end

      if attributes.key?(:'closed_to_arrival')
        self.closed_to_arrival = attributes[:'closed_to_arrival']
      end

      if attributes.key?(:'closed_to_departure')
        self.closed_to_departure = attributes[:'closed_to_departure']
      end

      if attributes.key?(:'available')
        self.available = attributes[:'available']
      end

      if attributes.key?(:'closed')
        self.closed = attributes[:'closed']
      end

      if attributes.key?(:'available_units')
        self.available_units = attributes[:'available_units']
      end

      if attributes.key?(:'verify')
        self.verify = attributes[:'verify']
      else
        self.verify = true
      end

      if attributes.key?(:'property_id')
        self.property_id = attributes[:'property_id']
      else
        self.property_id = nil
      end

      if attributes.key?(:'hotel_id')
        self.hotel_id = attributes[:'hotel_id']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @dates.nil?
        invalid_properties.push('invalid value for "dates", dates cannot be nil.')
      end

      if @dates.length > 366
        invalid_properties.push('invalid value for "dates", number of items must be less than or equal to 366.')
      end

      if @rate_plan_id.nil?
        invalid_properties.push('invalid value for "rate_plan_id", rate_plan_id cannot be nil.')
      end

      pattern = Regexp.new(/^(booking:)?\d+$/)
      if @rate_plan_id !~ pattern
        invalid_properties.push("invalid value for \"rate_plan_id\", must conform to the pattern #{pattern}.")
      end

      if !@price.nil? && @price < 0
        invalid_properties.push('invalid value for "price", must be greater than or equal to 0.')
      end

      if !@min_nights.nil? && @min_nights < 0
        invalid_properties.push('invalid value for "min_nights", must be greater than or equal to 0.')
      end

      if !@max_nights.nil? && @max_nights < 0
        invalid_properties.push('invalid value for "max_nights", must be greater than or equal to 0.')
      end

      if !@min_nights_arrival.nil? && @min_nights_arrival < 0
        invalid_properties.push('invalid value for "min_nights_arrival", must be greater than or equal to 0.')
      end

      if !@max_nights_arrival.nil? && @max_nights_arrival < 0
        invalid_properties.push('invalid value for "max_nights_arrival", must be greater than or equal to 0.')
      end

      if !@available_units.nil? && @available_units < 0
        invalid_properties.push('invalid value for "available_units", must be greater than or equal to 0.')
      end

      if @property_id.nil?
        invalid_properties.push('invalid value for "property_id", property_id cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @dates.nil?
      return false if @dates.length > 366
      return false if @rate_plan_id.nil?
      return false if @rate_plan_id !~ Regexp.new(/^(booking:)?\d+$/)
      return false if !@price.nil? && @price < 0
      return false if !@min_nights.nil? && @min_nights < 0
      return false if !@max_nights.nil? && @max_nights < 0
      return false if !@min_nights_arrival.nil? && @min_nights_arrival < 0
      return false if !@max_nights_arrival.nil? && @max_nights_arrival < 0
      return false if !@available_units.nil? && @available_units < 0
      return false if @property_id.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] dates Value to be assigned
    def dates=(dates)
      if dates.nil?
        fail ArgumentError, 'dates cannot be nil'
      end

      if dates.length > 366
        fail ArgumentError, 'invalid value for "dates", number of items must be less than or equal to 366.'
      end

      @dates = dates
    end

    # Custom attribute writer method with validation
    # @param [Object] rate_plan_id Value to be assigned
    def rate_plan_id=(rate_plan_id)
      if rate_plan_id.nil?
        fail ArgumentError, 'rate_plan_id cannot be nil'
      end

      pattern = Regexp.new(/^(booking:)?\d+$/)
      if rate_plan_id !~ pattern
        fail ArgumentError, "invalid value for \"rate_plan_id\", must conform to the pattern #{pattern}."
      end

      @rate_plan_id = rate_plan_id
    end

    # Custom attribute writer method with validation
    # @param [Object] price Value to be assigned
    def price=(price)
      if price.nil?
        fail ArgumentError, 'price cannot be nil'
      end

      if price < 0
        fail ArgumentError, 'invalid value for "price", must be greater than or equal to 0.'
      end

      @price = price
    end

    # Custom attribute writer method with validation
    # @param [Object] min_nights Value to be assigned
    def min_nights=(min_nights)
      if min_nights.nil?
        fail ArgumentError, 'min_nights cannot be nil'
      end

      if min_nights < 0
        fail ArgumentError, 'invalid value for "min_nights", must be greater than or equal to 0.'
      end

      @min_nights = min_nights
    end

    # Custom attribute writer method with validation
    # @param [Object] max_nights Value to be assigned
    def max_nights=(max_nights)
      if max_nights.nil?
        fail ArgumentError, 'max_nights cannot be nil'
      end

      if max_nights < 0
        fail ArgumentError, 'invalid value for "max_nights", must be greater than or equal to 0.'
      end

      @max_nights = max_nights
    end

    # Custom attribute writer method with validation
    # @param [Object] min_nights_arrival Value to be assigned
    def min_nights_arrival=(min_nights_arrival)
      if min_nights_arrival.nil?
        fail ArgumentError, 'min_nights_arrival cannot be nil'
      end

      if min_nights_arrival < 0
        fail ArgumentError, 'invalid value for "min_nights_arrival", must be greater than or equal to 0.'
      end

      @min_nights_arrival = min_nights_arrival
    end

    # Custom attribute writer method with validation
    # @param [Object] max_nights_arrival Value to be assigned
    def max_nights_arrival=(max_nights_arrival)
      if max_nights_arrival.nil?
        fail ArgumentError, 'max_nights_arrival cannot be nil'
      end

      if max_nights_arrival < 0
        fail ArgumentError, 'invalid value for "max_nights_arrival", must be greater than or equal to 0.'
      end

      @max_nights_arrival = max_nights_arrival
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
    # @param [Object] property_id Value to be assigned
    def property_id=(property_id)
      if property_id.nil?
        fail ArgumentError, 'property_id cannot be nil'
      end

      @property_id = property_id
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          dates == o.dates &&
          rate_plan_id == o.rate_plan_id &&
          channels == o.channels &&
          price == o.price &&
          occupancy_prices == o.occupancy_prices &&
          currency == o.currency &&
          min_nights == o.min_nights &&
          max_nights == o.max_nights &&
          min_nights_arrival == o.min_nights_arrival &&
          max_nights_arrival == o.max_nights_arrival &&
          min_advance_res == o.min_advance_res &&
          max_advance_res == o.max_advance_res &&
          closed_to_arrival == o.closed_to_arrival &&
          closed_to_departure == o.closed_to_departure &&
          available == o.available &&
          closed == o.closed &&
          available_units == o.available_units &&
          verify == o.verify &&
          property_id == o.property_id &&
          hotel_id == o.hotel_id
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [dates, rate_plan_id, channels, price, occupancy_prices, currency, min_nights, max_nights, min_nights_arrival, max_nights_arrival, min_advance_res, max_advance_res, closed_to_arrival, closed_to_departure, available, closed, available_units, verify, property_id, hotel_id].hash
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
