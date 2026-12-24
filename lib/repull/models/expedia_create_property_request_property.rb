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
  class ExpediaCreatePropertyRequestProperty < ApiModelBase
    attr_accessor :check_in_out

    attr_accessor :payment_methods

    attr_accessor :parking

    attr_accessor :cancellation_policy

    # Local registration and licence fields, as Partner Central names them for the property's jurisdiction (e.g. `registration_number.VACATION_RENTAL.REGISTRATION_NUMBER.ROOM_ID\#{roomTypeId}`). `{roomTypeId}` is replaced per room type.
    attr_accessor :regulatory

    attr_accessor :name

    attr_accessor :property_type

    attr_accessor :address

    attr_accessor :currency

    attr_accessor :languages

    attr_accessor :legal_entity

    # Units across all room types must total 2 or more.
    attr_accessor :room_types

    attr_accessor :photos

    attr_accessor :tax

    # Keep every night closed until sync is turned on, so nothing sells before the units are mapped.
    attr_accessor :close_inventory

    # Submit for Expedia's review when done.
    attr_accessor :publish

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
        :'check_in_out' => :'checkInOut',
        :'payment_methods' => :'paymentMethods',
        :'parking' => :'parking',
        :'cancellation_policy' => :'cancellationPolicy',
        :'regulatory' => :'regulatory',
        :'name' => :'name',
        :'property_type' => :'propertyType',
        :'address' => :'address',
        :'currency' => :'currency',
        :'languages' => :'languages',
        :'legal_entity' => :'legalEntity',
        :'room_types' => :'roomTypes',
        :'photos' => :'photos',
        :'tax' => :'tax',
        :'close_inventory' => :'closeInventory',
        :'publish' => :'publish'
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
        :'check_in_out' => :'ExpediaPropertyUpdateCheckInOut',
        :'payment_methods' => :'ExpediaPropertyUpdatePaymentMethods',
        :'parking' => :'ExpediaPropertyUpdateParking',
        :'cancellation_policy' => :'ExpediaPropertyUpdateCancellationPolicy',
        :'regulatory' => :'Array<ExpediaPropertyUpdateRegulatoryInner>',
        :'name' => :'String',
        :'property_type' => :'String',
        :'address' => :'ExpediaCreatePropertyRequestPropertyAllOfAddress',
        :'currency' => :'String',
        :'languages' => :'Array<String>',
        :'legal_entity' => :'ExpediaCreatePropertyRequestPropertyAllOfLegalEntity',
        :'room_types' => :'Array<ExpediaRoomTypeInput>',
        :'photos' => :'Array<ExpediaCreatePropertyRequestPropertyAllOfPhotosInner>',
        :'tax' => :'ExpediaCreatePropertyRequestPropertyAllOfTax',
        :'close_inventory' => :'Boolean',
        :'publish' => :'Boolean'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ExpediaCreatePropertyRequestProperty` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ExpediaCreatePropertyRequestProperty`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'check_in_out')
        self.check_in_out = attributes[:'check_in_out']
      end

      if attributes.key?(:'payment_methods')
        self.payment_methods = attributes[:'payment_methods']
      end

      if attributes.key?(:'parking')
        self.parking = attributes[:'parking']
      end

      if attributes.key?(:'cancellation_policy')
        self.cancellation_policy = attributes[:'cancellation_policy']
      end

      if attributes.key?(:'regulatory')
        if (value = attributes[:'regulatory']).is_a?(Array)
          self.regulatory = value
        end
      end

      if attributes.key?(:'name')
        self.name = attributes[:'name']
      else
        self.name = nil
      end

      if attributes.key?(:'property_type')
        self.property_type = attributes[:'property_type']
      else
        self.property_type = 'condo'
      end

      if attributes.key?(:'address')
        self.address = attributes[:'address']
      else
        self.address = nil
      end

      if attributes.key?(:'currency')
        self.currency = attributes[:'currency']
      else
        self.currency = nil
      end

      if attributes.key?(:'languages')
        if (value = attributes[:'languages']).is_a?(Array)
          self.languages = value
        end
      end

      if attributes.key?(:'legal_entity')
        self.legal_entity = attributes[:'legal_entity']
      else
        self.legal_entity = nil
      end

      if attributes.key?(:'room_types')
        if (value = attributes[:'room_types']).is_a?(Array)
          self.room_types = value
        end
      else
        self.room_types = nil
      end

      if attributes.key?(:'photos')
        if (value = attributes[:'photos']).is_a?(Array)
          self.photos = value
        end
      end

      if attributes.key?(:'tax')
        self.tax = attributes[:'tax']
      else
        self.tax = nil
      end

      if attributes.key?(:'close_inventory')
        self.close_inventory = attributes[:'close_inventory']
      else
        self.close_inventory = true
      end

      if attributes.key?(:'publish')
        self.publish = attributes[:'publish']
      else
        self.publish = true
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @name.nil?
        invalid_properties.push('invalid value for "name", name cannot be nil.')
      end

      if @address.nil?
        invalid_properties.push('invalid value for "address", address cannot be nil.')
      end

      if @currency.nil?
        invalid_properties.push('invalid value for "currency", currency cannot be nil.')
      end

      if @legal_entity.nil?
        invalid_properties.push('invalid value for "legal_entity", legal_entity cannot be nil.')
      end

      if @room_types.nil?
        invalid_properties.push('invalid value for "room_types", room_types cannot be nil.')
      end

      if @room_types.length < 1
        invalid_properties.push('invalid value for "room_types", number of items must be greater than or equal to 1.')
      end

      if @tax.nil?
        invalid_properties.push('invalid value for "tax", tax cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @name.nil?
      property_type_validator = EnumAttributeValidator.new('String', ["condo", "apartment", "hotel", "aparthotel"])
      return false unless property_type_validator.valid?(@property_type)
      return false if @address.nil?
      return false if @currency.nil?
      return false if @legal_entity.nil?
      return false if @room_types.nil?
      return false if @room_types.length < 1
      return false if @tax.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] name Value to be assigned
    def name=(name)
      if name.nil?
        fail ArgumentError, 'name cannot be nil'
      end

      @name = name
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] property_type Object to be assigned
    def property_type=(property_type)
      validator = EnumAttributeValidator.new('String', ["condo", "apartment", "hotel", "aparthotel"])
      unless validator.valid?(property_type)
        fail ArgumentError, "invalid value for \"property_type\", must be one of #{validator.allowable_values}."
      end
      @property_type = property_type
    end

    # Custom attribute writer method with validation
    # @param [Object] address Value to be assigned
    def address=(address)
      if address.nil?
        fail ArgumentError, 'address cannot be nil'
      end

      @address = address
    end

    # Custom attribute writer method with validation
    # @param [Object] currency Value to be assigned
    def currency=(currency)
      if currency.nil?
        fail ArgumentError, 'currency cannot be nil'
      end

      @currency = currency
    end

    # Custom attribute writer method with validation
    # @param [Object] legal_entity Value to be assigned
    def legal_entity=(legal_entity)
      if legal_entity.nil?
        fail ArgumentError, 'legal_entity cannot be nil'
      end

      @legal_entity = legal_entity
    end

    # Custom attribute writer method with validation
    # @param [Object] room_types Value to be assigned
    def room_types=(room_types)
      if room_types.nil?
        fail ArgumentError, 'room_types cannot be nil'
      end

      if room_types.length < 1
        fail ArgumentError, 'invalid value for "room_types", number of items must be greater than or equal to 1.'
      end

      @room_types = room_types
    end

    # Custom attribute writer method with validation
    # @param [Object] tax Value to be assigned
    def tax=(tax)
      if tax.nil?
        fail ArgumentError, 'tax cannot be nil'
      end

      @tax = tax
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          check_in_out == o.check_in_out &&
          payment_methods == o.payment_methods &&
          parking == o.parking &&
          cancellation_policy == o.cancellation_policy &&
          regulatory == o.regulatory &&
          name == o.name &&
          property_type == o.property_type &&
          address == o.address &&
          currency == o.currency &&
          languages == o.languages &&
          legal_entity == o.legal_entity &&
          room_types == o.room_types &&
          photos == o.photos &&
          tax == o.tax &&
          close_inventory == o.close_inventory &&
          publish == o.publish
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [check_in_out, payment_methods, parking, cancellation_policy, regulatory, name, property_type, address, currency, languages, legal_entity, room_types, photos, tax, close_inventory, publish].hash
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
