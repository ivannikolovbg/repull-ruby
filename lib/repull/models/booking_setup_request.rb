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
  class BookingSetupRequest < ApiModelBase
    attr_accessor :action

    # Repull listing id — required for `create-property`, `add-room` and `add-unit`. NOT a Booking.com Hotel ID. `listingId` is accepted as an alias.
    attr_accessor :listing_id

    # Booking.com Hotel ID — required for `add-room`, `add-unit`, `advance`, and the readiness/open/contacts/policies actions.
    attr_accessor :property_id

    # Booking.com room id — required for `add-unit`. `GET /v1/channels/booking/properties/{listingId}/rooms` lists them. `roomId` is accepted as an alias.
    attr_accessor :room_id

    # Optional override for `create-property`. Omit it: the legal entity this workspace already uses is resolved automatically. An id that carries another workspace's properties is refused with `403 legal_entity_not_yours`. `legalEntityId` is accepted as an alias.
    attr_accessor :legal_entity_id

    attr_accessor :legal_entity

    # `create-property`: the property name guests see on Booking.com. Default: the listing's guest title. 3–255 characters, no emoji, none of `| < >`, not all capitals. Rename later with `PATCH /v1/channels/booking/properties/{id}`. `propertyName` is accepted as an alias.
    attr_accessor :name

    # `create-property`: Booking.com property category, e.g. 201 Apartment, 220 Holiday home, 213 Villa, 228 Chalet, 206 Resort. It decides the room's type (an Apartment property gets an Apartment room). Default: the category of the Booking.com property this listing is already on, else the listing's property type. `propertyCategory` is accepted as an alias.
    attr_accessor :property_category

    attr_accessor :occupancy

    # `create-property`: the listing's rooms and the beds in each — what the Booking.com room's bedrooms and beds are built from. Saved on the listing first; same shape as `PUT /v1/listings/{id}/content` `rooms` (a full replacement).
    attr_accessor :rooms

    attr_accessor :advance_booking

    # `create-property`: pricing type of the first room-rate, set as it is created (no price exists yet, so nothing is lost). `rlo` = one price with occupancy offsets, for up to `max_occupancy` (default: the room's max adults). `obp` and `los` only where Booking.com has enabled them for the property. Default: Booking.com's (`standard`). Change it later with `PATCH /v1/listings/{id}/rate-plans/{ratePlanId}` `pricingType` (which removes that rate's prices). `pricingType` is accepted as an alias.
    attr_accessor :pricing_type

    # `create-property` with `pricing_type: \"rlo\"` only. `maxOccupancy` is accepted as an alias.
    attr_accessor :max_occupancy

    # `create-property`: the payment methods the property accepts, as Booking.com payment type codes (developers.booking.com, \"Booking.com payment type codes\"); written to the property's settings (`accepted_payment_types`). The same block can be changed later with `POST /v1/channels/booking/content` `type: \"settings\"`. **Payments by Booking.com itself cannot be switched off through any Booking.com API** — only in the Extranet or by your Booking.com account manager. `acceptedPaymentTypes` is accepted as an alias.
    attr_accessor :accepted_payment_types

    # `create-property` only. The currency the Booking.com property runs in (ISO 4217, e.g. `EUR`). Default: the listing's currency — never chosen for you. Booking.com allows only its listed currencies for the property's country (one, or two in its dual-currency countries, e.g. Tunisia: EUR or TND) and the currency can't be changed after the property is created, so it is checked before anything is created: one Booking.com doesn't allow is refused with `422 currency_not_allowed` naming the ones it does (`valid_values`). When it differs from the listing's currency, prices reach Booking.com only once FX conversion is on for this listing (`PUT /v1/listings/{id}/markups` with `fx`); see `nextSteps`.
    attr_accessor :currency

    # `create-property` only. `false` creates the property without copying the listing's fees (cleaning fee, pet fee) as Booking.com charges, now or on later publishes; set them with `PUT /v1/channels/booking/charges`. Default `true`. `copyFees` is accepted as an alias.
    attr_accessor :copy_fees

    # Legal entity id — required for `check-legal-status`. Only this workspace's own legal entities answer; any other id is `404`.
    attr_accessor :leid

    # Contacts payload for `set-contacts`.
    attr_accessor :contacts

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
        :'action' => :'action',
        :'listing_id' => :'listing_id',
        :'property_id' => :'property_id',
        :'room_id' => :'room_id',
        :'legal_entity_id' => :'legal_entity_id',
        :'legal_entity' => :'legal_entity',
        :'name' => :'name',
        :'property_category' => :'property_category',
        :'occupancy' => :'occupancy',
        :'rooms' => :'rooms',
        :'advance_booking' => :'advance_booking',
        :'pricing_type' => :'pricing_type',
        :'max_occupancy' => :'max_occupancy',
        :'accepted_payment_types' => :'accepted_payment_types',
        :'currency' => :'currency',
        :'copy_fees' => :'copy_fees',
        :'leid' => :'leid',
        :'contacts' => :'contacts'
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
        :'action' => :'String',
        :'listing_id' => :'Integer',
        :'property_id' => :'String',
        :'room_id' => :'Integer',
        :'legal_entity_id' => :'Integer',
        :'legal_entity' => :'BookingSetupRequestLegalEntity',
        :'name' => :'String',
        :'property_category' => :'Integer',
        :'occupancy' => :'BookingSetupRequestOccupancy',
        :'rooms' => :'Array<Hash<String, Object>>',
        :'advance_booking' => :'BookingSetupRequestAdvanceBooking',
        :'pricing_type' => :'String',
        :'max_occupancy' => :'Integer',
        :'accepted_payment_types' => :'Array<Integer>',
        :'currency' => :'String',
        :'copy_fees' => :'Boolean',
        :'leid' => :'Integer',
        :'contacts' => :'Array<Hash<String, Object>>'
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
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::BookingSetupRequest` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::BookingSetupRequest`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'action')
        self.action = attributes[:'action']
      else
        self.action = nil
      end

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      end

      if attributes.key?(:'property_id')
        self.property_id = attributes[:'property_id']
      end

      if attributes.key?(:'room_id')
        self.room_id = attributes[:'room_id']
      end

      if attributes.key?(:'legal_entity_id')
        self.legal_entity_id = attributes[:'legal_entity_id']
      end

      if attributes.key?(:'legal_entity')
        self.legal_entity = attributes[:'legal_entity']
      end

      if attributes.key?(:'name')
        self.name = attributes[:'name']
      end

      if attributes.key?(:'property_category')
        self.property_category = attributes[:'property_category']
      end

      if attributes.key?(:'occupancy')
        self.occupancy = attributes[:'occupancy']
      end

      if attributes.key?(:'rooms')
        if (value = attributes[:'rooms']).is_a?(Array)
          self.rooms = value
        end
      end

      if attributes.key?(:'advance_booking')
        self.advance_booking = attributes[:'advance_booking']
      end

      if attributes.key?(:'pricing_type')
        self.pricing_type = attributes[:'pricing_type']
      end

      if attributes.key?(:'max_occupancy')
        self.max_occupancy = attributes[:'max_occupancy']
      end

      if attributes.key?(:'accepted_payment_types')
        if (value = attributes[:'accepted_payment_types']).is_a?(Array)
          self.accepted_payment_types = value
        end
      end

      if attributes.key?(:'currency')
        self.currency = attributes[:'currency']
      end

      if attributes.key?(:'copy_fees')
        self.copy_fees = attributes[:'copy_fees']
      end

      if attributes.key?(:'leid')
        self.leid = attributes[:'leid']
      end

      if attributes.key?(:'contacts')
        if (value = attributes[:'contacts']).is_a?(Array)
          self.contacts = value
        end
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @action.nil?
        invalid_properties.push('invalid value for "action", action cannot be nil.')
      end

      if !@name.nil? && @name.to_s.length > 255
        invalid_properties.push('invalid value for "name", the character length must be smaller than or equal to 255.')
      end

      if !@name.nil? && @name.to_s.length < 3
        invalid_properties.push('invalid value for "name", the character length must be greater than or equal to 3.')
      end

      pattern = Regexp.new(/^[A-Za-z]{3}$/)
      if !@currency.nil? && @currency !~ pattern
        invalid_properties.push("invalid value for \"currency\", must conform to the pattern #{pattern}.")
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @action.nil?
      action_validator = EnumAttributeValidator.new('String', ["create-property", "add-room", "add-unit", "advance", "create-legal-entity", "check-legal-status", "check-readiness", "open-property", "set-contacts", "set-policies"])
      return false unless action_validator.valid?(@action)
      return false if !@name.nil? && @name.to_s.length > 255
      return false if !@name.nil? && @name.to_s.length < 3
      pricing_type_validator = EnumAttributeValidator.new('String', ["standard", "rlo", "obp", "los"])
      return false unless pricing_type_validator.valid?(@pricing_type)
      return false if !@currency.nil? && @currency !~ Regexp.new(/^[A-Za-z]{3}$/)
      true
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] action Object to be assigned
    def action=(action)
      validator = EnumAttributeValidator.new('String', ["create-property", "add-room", "add-unit", "advance", "create-legal-entity", "check-legal-status", "check-readiness", "open-property", "set-contacts", "set-policies"])
      unless validator.valid?(action)
        fail ArgumentError, "invalid value for \"action\", must be one of #{validator.allowable_values}."
      end
      @action = action
    end

    # Custom attribute writer method with validation
    # @param [Object] name Value to be assigned
    def name=(name)
      if name.nil?
        fail ArgumentError, 'name cannot be nil'
      end

      if name.to_s.length > 255
        fail ArgumentError, 'invalid value for "name", the character length must be smaller than or equal to 255.'
      end

      if name.to_s.length < 3
        fail ArgumentError, 'invalid value for "name", the character length must be greater than or equal to 3.'
      end

      @name = name
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] pricing_type Object to be assigned
    def pricing_type=(pricing_type)
      validator = EnumAttributeValidator.new('String', ["standard", "rlo", "obp", "los"])
      unless validator.valid?(pricing_type)
        fail ArgumentError, "invalid value for \"pricing_type\", must be one of #{validator.allowable_values}."
      end
      @pricing_type = pricing_type
    end

    # Custom attribute writer method with validation
    # @param [Object] currency Value to be assigned
    def currency=(currency)
      if currency.nil?
        fail ArgumentError, 'currency cannot be nil'
      end

      pattern = Regexp.new(/^[A-Za-z]{3}$/)
      if currency !~ pattern
        fail ArgumentError, "invalid value for \"currency\", must conform to the pattern #{pattern}."
      end

      @currency = currency
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          action == o.action &&
          listing_id == o.listing_id &&
          property_id == o.property_id &&
          room_id == o.room_id &&
          legal_entity_id == o.legal_entity_id &&
          legal_entity == o.legal_entity &&
          name == o.name &&
          property_category == o.property_category &&
          occupancy == o.occupancy &&
          rooms == o.rooms &&
          advance_booking == o.advance_booking &&
          pricing_type == o.pricing_type &&
          max_occupancy == o.max_occupancy &&
          accepted_payment_types == o.accepted_payment_types &&
          currency == o.currency &&
          copy_fees == o.copy_fees &&
          leid == o.leid &&
          contacts == o.contacts
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [action, listing_id, property_id, room_id, legal_entity_id, legal_entity, name, property_category, occupancy, rooms, advance_booking, pricing_type, max_occupancy, accepted_payment_types, currency, copy_fees, leid, contacts].hash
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
