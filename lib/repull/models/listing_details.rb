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
  # Structural detail slab for a listing — bedrooms/bathrooms/beds, person capacity, check-in window, wifi credentials, house manual, directions. Sourced from `listings_details` (one row per listing). Surfaced on `GET /v1/listings/{id}` and `GET /v1/listings` only when the caller passes `?include=details`. All fields are individually nullable.
  class ListingDetails < ApiModelBase
    # Specific property type (e.g. `apartment`, `townhouse`, `cabin`).
    attr_accessor :property_type

    # Coarser grouping above propertyType (e.g. `house`, `apartment`).
    attr_accessor :property_type_category

    # Sleeping arrangement (e.g. `entire_home`, `private_room`, `shared_room`).
    attr_accessor :room_type_category

    attr_accessor :bedrooms

    # Numeric value carried as a string to preserve fractional bathrooms (e.g. `\"1.5\"`).
    attr_accessor :bathrooms

    attr_accessor :beds

    # Maximum guest capacity.
    attr_accessor :person_capacity

    # Earliest check-in time, free-form (e.g. `\"15:00\"`, `\"3 PM\"`, `\"flexible\"`).
    attr_accessor :check_in_time_start

    # Latest check-in time.
    attr_accessor :check_in_time_end

    # Check-out time.
    attr_accessor :check_out_time

    attr_accessor :min_nights

    attr_accessor :max_nights

    # How far in advance bookings are allowed.
    attr_accessor :advance_booking_days

    # Required gap (in days) between consecutive bookings.
    attr_accessor :turnover_days

    attr_accessor :wifi_network

    attr_accessor :wifi_password

    # Long-form house manual / welcome guide.
    attr_accessor :house_manual

    # Long-form arrival directions.
    attr_accessor :directions

    # Structured size info (JSON; e.g. `{ \"value\": 65, \"unit\": \"sqm\" }`). Shape evolves with the listings_details schema.
    attr_accessor :property_size

    attr_accessor :year_built

    # Total floors in the building.
    attr_accessor :number_of_floors

    # Which floor the listing is on.
    attr_accessor :listing_floor

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'property_type' => :'propertyType',
        :'property_type_category' => :'propertyTypeCategory',
        :'room_type_category' => :'roomTypeCategory',
        :'bedrooms' => :'bedrooms',
        :'bathrooms' => :'bathrooms',
        :'beds' => :'beds',
        :'person_capacity' => :'personCapacity',
        :'check_in_time_start' => :'checkInTimeStart',
        :'check_in_time_end' => :'checkInTimeEnd',
        :'check_out_time' => :'checkOutTime',
        :'min_nights' => :'minNights',
        :'max_nights' => :'maxNights',
        :'advance_booking_days' => :'advanceBookingDays',
        :'turnover_days' => :'turnoverDays',
        :'wifi_network' => :'wifiNetwork',
        :'wifi_password' => :'wifiPassword',
        :'house_manual' => :'houseManual',
        :'directions' => :'directions',
        :'property_size' => :'propertySize',
        :'year_built' => :'yearBuilt',
        :'number_of_floors' => :'numberOfFloors',
        :'listing_floor' => :'listingFloor'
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
        :'property_type' => :'String',
        :'property_type_category' => :'String',
        :'room_type_category' => :'String',
        :'bedrooms' => :'Integer',
        :'bathrooms' => :'String',
        :'beds' => :'Integer',
        :'person_capacity' => :'Integer',
        :'check_in_time_start' => :'String',
        :'check_in_time_end' => :'String',
        :'check_out_time' => :'String',
        :'min_nights' => :'Integer',
        :'max_nights' => :'Integer',
        :'advance_booking_days' => :'Integer',
        :'turnover_days' => :'Integer',
        :'wifi_network' => :'String',
        :'wifi_password' => :'String',
        :'house_manual' => :'String',
        :'directions' => :'String',
        :'property_size' => :'Object',
        :'year_built' => :'Integer',
        :'number_of_floors' => :'Integer',
        :'listing_floor' => :'Integer'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'property_type',
        :'property_type_category',
        :'room_type_category',
        :'bedrooms',
        :'bathrooms',
        :'beds',
        :'person_capacity',
        :'check_in_time_start',
        :'check_in_time_end',
        :'check_out_time',
        :'min_nights',
        :'max_nights',
        :'advance_booking_days',
        :'turnover_days',
        :'wifi_network',
        :'wifi_password',
        :'house_manual',
        :'directions',
        :'property_size',
        :'year_built',
        :'number_of_floors',
        :'listing_floor'
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ListingDetails` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ListingDetails`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'property_type')
        self.property_type = attributes[:'property_type']
      end

      if attributes.key?(:'property_type_category')
        self.property_type_category = attributes[:'property_type_category']
      end

      if attributes.key?(:'room_type_category')
        self.room_type_category = attributes[:'room_type_category']
      end

      if attributes.key?(:'bedrooms')
        self.bedrooms = attributes[:'bedrooms']
      end

      if attributes.key?(:'bathrooms')
        self.bathrooms = attributes[:'bathrooms']
      end

      if attributes.key?(:'beds')
        self.beds = attributes[:'beds']
      end

      if attributes.key?(:'person_capacity')
        self.person_capacity = attributes[:'person_capacity']
      end

      if attributes.key?(:'check_in_time_start')
        self.check_in_time_start = attributes[:'check_in_time_start']
      end

      if attributes.key?(:'check_in_time_end')
        self.check_in_time_end = attributes[:'check_in_time_end']
      end

      if attributes.key?(:'check_out_time')
        self.check_out_time = attributes[:'check_out_time']
      end

      if attributes.key?(:'min_nights')
        self.min_nights = attributes[:'min_nights']
      end

      if attributes.key?(:'max_nights')
        self.max_nights = attributes[:'max_nights']
      end

      if attributes.key?(:'advance_booking_days')
        self.advance_booking_days = attributes[:'advance_booking_days']
      end

      if attributes.key?(:'turnover_days')
        self.turnover_days = attributes[:'turnover_days']
      end

      if attributes.key?(:'wifi_network')
        self.wifi_network = attributes[:'wifi_network']
      end

      if attributes.key?(:'wifi_password')
        self.wifi_password = attributes[:'wifi_password']
      end

      if attributes.key?(:'house_manual')
        self.house_manual = attributes[:'house_manual']
      end

      if attributes.key?(:'directions')
        self.directions = attributes[:'directions']
      end

      if attributes.key?(:'property_size')
        self.property_size = attributes[:'property_size']
      end

      if attributes.key?(:'year_built')
        self.year_built = attributes[:'year_built']
      end

      if attributes.key?(:'number_of_floors')
        self.number_of_floors = attributes[:'number_of_floors']
      end

      if attributes.key?(:'listing_floor')
        self.listing_floor = attributes[:'listing_floor']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      true
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          property_type == o.property_type &&
          property_type_category == o.property_type_category &&
          room_type_category == o.room_type_category &&
          bedrooms == o.bedrooms &&
          bathrooms == o.bathrooms &&
          beds == o.beds &&
          person_capacity == o.person_capacity &&
          check_in_time_start == o.check_in_time_start &&
          check_in_time_end == o.check_in_time_end &&
          check_out_time == o.check_out_time &&
          min_nights == o.min_nights &&
          max_nights == o.max_nights &&
          advance_booking_days == o.advance_booking_days &&
          turnover_days == o.turnover_days &&
          wifi_network == o.wifi_network &&
          wifi_password == o.wifi_password &&
          house_manual == o.house_manual &&
          directions == o.directions &&
          property_size == o.property_size &&
          year_built == o.year_built &&
          number_of_floors == o.number_of_floors &&
          listing_floor == o.listing_floor
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [property_type, property_type_category, room_type_category, bedrooms, bathrooms, beds, person_capacity, check_in_time_start, check_in_time_end, check_out_time, min_nights, max_nights, advance_booking_days, turnover_days, wifi_network, wifi_password, house_manual, directions, property_size, year_built, number_of_floors, listing_floor].hash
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
