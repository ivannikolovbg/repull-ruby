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
  # One night of one Booking.com room. `price`, `minNights`, `maxNights`, `closedToArrival` and `closedToDeparture` are those of the lead rate plan: the cheapest open one, or the first when none is open. `rates` has every rate plan.
  class ChannelAvailabilityDay < ApiModelBase
    attr_accessor :date

    # The room is open, has rooms to sell, and at least one rate plan is open.
    attr_accessor :available

    # The lead rate plan's price. Null when Booking.com reports none.
    attr_accessor :price

    attr_accessor :min_nights

    # Rooms left to sell when `available`, else 0.
    attr_accessor :available_units

    attr_accessor :max_nights

    attr_accessor :closed_to_arrival

    attr_accessor :closed_to_departure

    # Rooms Booking.com has left to sell. On a per-rate read (`room_level=false`) Booking.com's own figure is less reliable.
    attr_accessor :rooms_to_sell

    # Rooms booked this night, across rate plans.
    attr_accessor :booked

    attr_accessor :rates

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'date' => :'date',
        :'available' => :'available',
        :'price' => :'price',
        :'min_nights' => :'minNights',
        :'available_units' => :'availableUnits',
        :'max_nights' => :'maxNights',
        :'closed_to_arrival' => :'closedToArrival',
        :'closed_to_departure' => :'closedToDeparture',
        :'rooms_to_sell' => :'roomsToSell',
        :'booked' => :'booked',
        :'rates' => :'rates'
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
        :'date' => :'Date',
        :'available' => :'Boolean',
        :'price' => :'Float',
        :'min_nights' => :'Integer',
        :'available_units' => :'Integer',
        :'max_nights' => :'Integer',
        :'closed_to_arrival' => :'Boolean',
        :'closed_to_departure' => :'Boolean',
        :'rooms_to_sell' => :'Integer',
        :'booked' => :'Integer',
        :'rates' => :'Array<ChannelRatePlanNight>'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'price',
        :'max_nights',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ChannelAvailabilityDay` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ChannelAvailabilityDay`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'date')
        self.date = attributes[:'date']
      else
        self.date = nil
      end

      if attributes.key?(:'available')
        self.available = attributes[:'available']
      else
        self.available = nil
      end

      if attributes.key?(:'price')
        self.price = attributes[:'price']
      else
        self.price = nil
      end

      if attributes.key?(:'min_nights')
        self.min_nights = attributes[:'min_nights']
      else
        self.min_nights = nil
      end

      if attributes.key?(:'available_units')
        self.available_units = attributes[:'available_units']
      else
        self.available_units = nil
      end

      if attributes.key?(:'max_nights')
        self.max_nights = attributes[:'max_nights']
      else
        self.max_nights = nil
      end

      if attributes.key?(:'closed_to_arrival')
        self.closed_to_arrival = attributes[:'closed_to_arrival']
      else
        self.closed_to_arrival = nil
      end

      if attributes.key?(:'closed_to_departure')
        self.closed_to_departure = attributes[:'closed_to_departure']
      else
        self.closed_to_departure = nil
      end

      if attributes.key?(:'rooms_to_sell')
        self.rooms_to_sell = attributes[:'rooms_to_sell']
      else
        self.rooms_to_sell = nil
      end

      if attributes.key?(:'booked')
        self.booked = attributes[:'booked']
      else
        self.booked = nil
      end

      if attributes.key?(:'rates')
        if (value = attributes[:'rates']).is_a?(Array)
          self.rates = value
        end
      else
        self.rates = nil
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @date.nil?
        invalid_properties.push('invalid value for "date", date cannot be nil.')
      end

      if @available.nil?
        invalid_properties.push('invalid value for "available", available cannot be nil.')
      end

      if @min_nights.nil?
        invalid_properties.push('invalid value for "min_nights", min_nights cannot be nil.')
      end

      if @available_units.nil?
        invalid_properties.push('invalid value for "available_units", available_units cannot be nil.')
      end

      if @closed_to_arrival.nil?
        invalid_properties.push('invalid value for "closed_to_arrival", closed_to_arrival cannot be nil.')
      end

      if @closed_to_departure.nil?
        invalid_properties.push('invalid value for "closed_to_departure", closed_to_departure cannot be nil.')
      end

      if @rooms_to_sell.nil?
        invalid_properties.push('invalid value for "rooms_to_sell", rooms_to_sell cannot be nil.')
      end

      if @booked.nil?
        invalid_properties.push('invalid value for "booked", booked cannot be nil.')
      end

      if @rates.nil?
        invalid_properties.push('invalid value for "rates", rates cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @date.nil?
      return false if @available.nil?
      return false if @min_nights.nil?
      return false if @available_units.nil?
      return false if @closed_to_arrival.nil?
      return false if @closed_to_departure.nil?
      return false if @rooms_to_sell.nil?
      return false if @booked.nil?
      return false if @rates.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] date Value to be assigned
    def date=(date)
      if date.nil?
        fail ArgumentError, 'date cannot be nil'
      end

      @date = date
    end

    # Custom attribute writer method with validation
    # @param [Object] available Value to be assigned
    def available=(available)
      if available.nil?
        fail ArgumentError, 'available cannot be nil'
      end

      @available = available
    end

    # Custom attribute writer method with validation
    # @param [Object] min_nights Value to be assigned
    def min_nights=(min_nights)
      if min_nights.nil?
        fail ArgumentError, 'min_nights cannot be nil'
      end

      @min_nights = min_nights
    end

    # Custom attribute writer method with validation
    # @param [Object] available_units Value to be assigned
    def available_units=(available_units)
      if available_units.nil?
        fail ArgumentError, 'available_units cannot be nil'
      end

      @available_units = available_units
    end

    # Custom attribute writer method with validation
    # @param [Object] closed_to_arrival Value to be assigned
    def closed_to_arrival=(closed_to_arrival)
      if closed_to_arrival.nil?
        fail ArgumentError, 'closed_to_arrival cannot be nil'
      end

      @closed_to_arrival = closed_to_arrival
    end

    # Custom attribute writer method with validation
    # @param [Object] closed_to_departure Value to be assigned
    def closed_to_departure=(closed_to_departure)
      if closed_to_departure.nil?
        fail ArgumentError, 'closed_to_departure cannot be nil'
      end

      @closed_to_departure = closed_to_departure
    end

    # Custom attribute writer method with validation
    # @param [Object] rooms_to_sell Value to be assigned
    def rooms_to_sell=(rooms_to_sell)
      if rooms_to_sell.nil?
        fail ArgumentError, 'rooms_to_sell cannot be nil'
      end

      @rooms_to_sell = rooms_to_sell
    end

    # Custom attribute writer method with validation
    # @param [Object] booked Value to be assigned
    def booked=(booked)
      if booked.nil?
        fail ArgumentError, 'booked cannot be nil'
      end

      @booked = booked
    end

    # Custom attribute writer method with validation
    # @param [Object] rates Value to be assigned
    def rates=(rates)
      if rates.nil?
        fail ArgumentError, 'rates cannot be nil'
      end

      @rates = rates
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          date == o.date &&
          available == o.available &&
          price == o.price &&
          min_nights == o.min_nights &&
          available_units == o.available_units &&
          max_nights == o.max_nights &&
          closed_to_arrival == o.closed_to_arrival &&
          closed_to_departure == o.closed_to_departure &&
          rooms_to_sell == o.rooms_to_sell &&
          booked == o.booked &&
          rates == o.rates
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [date, available, price, min_nights, available_units, max_nights, closed_to_arrival, closed_to_departure, rooms_to_sell, booked, rates].hash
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
