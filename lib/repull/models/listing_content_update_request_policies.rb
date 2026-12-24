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
  class ListingContentUpdateRequestPolicies < ApiModelBase
    # e.g. \"15\" (3pm).
    attr_accessor :check_in_time_start

    attr_accessor :check_in_time_end

    # e.g. \"11\" (11am).
    attr_accessor :check_out_time

    # Free-text house rules.
    attr_accessor :house_rules

    # Cancellation policy slug/label.
    attr_accessor :cancellation_policy

    # Alias for `cancellationPolicy`.
    attr_accessor :cancellation

    attr_accessor :allows_children

    attr_accessor :allows_infants

    # Why the place is not suitable for children or infants. Airbnb requires it when `allowsChildren` or `allowsInfants` is false, and the Airbnb publish sends it with that setting. `null` clears it.
    attr_accessor :children_not_allowed_details

    attr_accessor :allows_pets

    attr_accessor :allows_smoking

    attr_accessor :allows_events

    # Pet fee per stay. Sent to Airbnb as its pet fee and to Booking.com where pets are allowed there. `0` removes it.
    attr_accessor :pet_fee

    # Damage deposit, sent to Booking.com as its damage policy (Booking.com takes at most 300). The Airbnb security deposit is `pricing.securityDeposit`.
    attr_accessor :damage_deposit

    # Quiet-hours window start, e.g. \"22:00\". Distributed to Airbnb by the publish path.
    attr_accessor :quiet_hours_start

    attr_accessor :quiet_hours_end

    # How the guest lets themselves in. Canonical storage only — distributing it to Airbnb is `PUT /v1/channels/airbnb/listings/{id}/details` with `check_in_option`.
    attr_accessor :check_in_method

    # Instruction shown with the check-in method.
    attr_accessor :check_in_instruction

    # Guest-safety disclosures — exterior cameras, noise monitors, stairs, pets, an unfenced pool. FULL replacement of the canonical set: omit to leave untouched, send `[]` to clear. Canonical storage only — distributing them to Airbnb is `PUT /v1/channels/airbnb/listings/{id}/safety-disclosures`, which merges rather than replaces.
    attr_accessor :guest_safety_disclosures

    attr_accessor :booking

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
        :'check_in_time_start' => :'checkInTimeStart',
        :'check_in_time_end' => :'checkInTimeEnd',
        :'check_out_time' => :'checkOutTime',
        :'house_rules' => :'houseRules',
        :'cancellation_policy' => :'cancellationPolicy',
        :'cancellation' => :'cancellation',
        :'allows_children' => :'allowsChildren',
        :'allows_infants' => :'allowsInfants',
        :'children_not_allowed_details' => :'childrenNotAllowedDetails',
        :'allows_pets' => :'allowsPets',
        :'allows_smoking' => :'allowsSmoking',
        :'allows_events' => :'allowsEvents',
        :'pet_fee' => :'petFee',
        :'damage_deposit' => :'damageDeposit',
        :'quiet_hours_start' => :'quietHoursStart',
        :'quiet_hours_end' => :'quietHoursEnd',
        :'check_in_method' => :'checkInMethod',
        :'check_in_instruction' => :'checkInInstruction',
        :'guest_safety_disclosures' => :'guestSafetyDisclosures',
        :'booking' => :'booking'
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
        :'check_in_time_start' => :'String',
        :'check_in_time_end' => :'String',
        :'check_out_time' => :'String',
        :'house_rules' => :'String',
        :'cancellation_policy' => :'String',
        :'cancellation' => :'String',
        :'allows_children' => :'Boolean',
        :'allows_infants' => :'Boolean',
        :'children_not_allowed_details' => :'String',
        :'allows_pets' => :'Boolean',
        :'allows_smoking' => :'Boolean',
        :'allows_events' => :'Boolean',
        :'pet_fee' => :'Float',
        :'damage_deposit' => :'Float',
        :'quiet_hours_start' => :'String',
        :'quiet_hours_end' => :'String',
        :'check_in_method' => :'String',
        :'check_in_instruction' => :'String',
        :'guest_safety_disclosures' => :'Array<AirbnbSafetyDisclosure>',
        :'booking' => :'ListingContentUpdateRequestPoliciesBooking'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'check_in_time_start',
        :'check_in_time_end',
        :'check_out_time',
        :'house_rules',
        :'cancellation_policy',
        :'cancellation',
        :'allows_children',
        :'allows_infants',
        :'children_not_allowed_details',
        :'allows_pets',
        :'allows_smoking',
        :'allows_events',
        :'pet_fee',
        :'damage_deposit',
        :'quiet_hours_start',
        :'quiet_hours_end',
        :'check_in_method',
        :'check_in_instruction',
        :'guest_safety_disclosures',
        :'booking'
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ListingContentUpdateRequestPolicies` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ListingContentUpdateRequestPolicies`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'check_in_time_start')
        self.check_in_time_start = attributes[:'check_in_time_start']
      end

      if attributes.key?(:'check_in_time_end')
        self.check_in_time_end = attributes[:'check_in_time_end']
      end

      if attributes.key?(:'check_out_time')
        self.check_out_time = attributes[:'check_out_time']
      end

      if attributes.key?(:'house_rules')
        self.house_rules = attributes[:'house_rules']
      end

      if attributes.key?(:'cancellation_policy')
        self.cancellation_policy = attributes[:'cancellation_policy']
      end

      if attributes.key?(:'cancellation')
        self.cancellation = attributes[:'cancellation']
      end

      if attributes.key?(:'allows_children')
        self.allows_children = attributes[:'allows_children']
      end

      if attributes.key?(:'allows_infants')
        self.allows_infants = attributes[:'allows_infants']
      end

      if attributes.key?(:'children_not_allowed_details')
        self.children_not_allowed_details = attributes[:'children_not_allowed_details']
      end

      if attributes.key?(:'allows_pets')
        self.allows_pets = attributes[:'allows_pets']
      end

      if attributes.key?(:'allows_smoking')
        self.allows_smoking = attributes[:'allows_smoking']
      end

      if attributes.key?(:'allows_events')
        self.allows_events = attributes[:'allows_events']
      end

      if attributes.key?(:'pet_fee')
        self.pet_fee = attributes[:'pet_fee']
      end

      if attributes.key?(:'damage_deposit')
        self.damage_deposit = attributes[:'damage_deposit']
      end

      if attributes.key?(:'quiet_hours_start')
        self.quiet_hours_start = attributes[:'quiet_hours_start']
      end

      if attributes.key?(:'quiet_hours_end')
        self.quiet_hours_end = attributes[:'quiet_hours_end']
      end

      if attributes.key?(:'check_in_method')
        self.check_in_method = attributes[:'check_in_method']
      end

      if attributes.key?(:'check_in_instruction')
        self.check_in_instruction = attributes[:'check_in_instruction']
      end

      if attributes.key?(:'guest_safety_disclosures')
        if (value = attributes[:'guest_safety_disclosures']).is_a?(Array)
          self.guest_safety_disclosures = value
        end
      end

      if attributes.key?(:'booking')
        self.booking = attributes[:'booking']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if !@children_not_allowed_details.nil? && @children_not_allowed_details.to_s.length > 1000
        invalid_properties.push('invalid value for "children_not_allowed_details", the character length must be smaller than or equal to 1000.')
      end

      if !@pet_fee.nil? && @pet_fee < 0
        invalid_properties.push('invalid value for "pet_fee", must be greater than or equal to 0.')
      end

      if !@damage_deposit.nil? && @damage_deposit < 0
        invalid_properties.push('invalid value for "damage_deposit", must be greater than or equal to 0.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if !@children_not_allowed_details.nil? && @children_not_allowed_details.to_s.length > 1000
      return false if !@pet_fee.nil? && @pet_fee < 0
      return false if !@damage_deposit.nil? && @damage_deposit < 0
      check_in_method_validator = EnumAttributeValidator.new('String', ["lockbox", "smartlock", "keypad", "host_checkin", "doorman_entry", "other_checkin"])
      return false unless check_in_method_validator.valid?(@check_in_method)
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] children_not_allowed_details Value to be assigned
    def children_not_allowed_details=(children_not_allowed_details)
      if !children_not_allowed_details.nil? && children_not_allowed_details.to_s.length > 1000
        fail ArgumentError, 'invalid value for "children_not_allowed_details", the character length must be smaller than or equal to 1000.'
      end

      @children_not_allowed_details = children_not_allowed_details
    end

    # Custom attribute writer method with validation
    # @param [Object] pet_fee Value to be assigned
    def pet_fee=(pet_fee)
      if !pet_fee.nil? && pet_fee < 0
        fail ArgumentError, 'invalid value for "pet_fee", must be greater than or equal to 0.'
      end

      @pet_fee = pet_fee
    end

    # Custom attribute writer method with validation
    # @param [Object] damage_deposit Value to be assigned
    def damage_deposit=(damage_deposit)
      if !damage_deposit.nil? && damage_deposit < 0
        fail ArgumentError, 'invalid value for "damage_deposit", must be greater than or equal to 0.'
      end

      @damage_deposit = damage_deposit
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] check_in_method Object to be assigned
    def check_in_method=(check_in_method)
      validator = EnumAttributeValidator.new('String', ["lockbox", "smartlock", "keypad", "host_checkin", "doorman_entry", "other_checkin"])
      unless validator.valid?(check_in_method)
        fail ArgumentError, "invalid value for \"check_in_method\", must be one of #{validator.allowable_values}."
      end
      @check_in_method = check_in_method
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          check_in_time_start == o.check_in_time_start &&
          check_in_time_end == o.check_in_time_end &&
          check_out_time == o.check_out_time &&
          house_rules == o.house_rules &&
          cancellation_policy == o.cancellation_policy &&
          cancellation == o.cancellation &&
          allows_children == o.allows_children &&
          allows_infants == o.allows_infants &&
          children_not_allowed_details == o.children_not_allowed_details &&
          allows_pets == o.allows_pets &&
          allows_smoking == o.allows_smoking &&
          allows_events == o.allows_events &&
          pet_fee == o.pet_fee &&
          damage_deposit == o.damage_deposit &&
          quiet_hours_start == o.quiet_hours_start &&
          quiet_hours_end == o.quiet_hours_end &&
          check_in_method == o.check_in_method &&
          check_in_instruction == o.check_in_instruction &&
          guest_safety_disclosures == o.guest_safety_disclosures &&
          booking == o.booking
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [check_in_time_start, check_in_time_end, check_out_time, house_rules, cancellation_policy, cancellation, allows_children, allows_infants, children_not_allowed_details, allows_pets, allows_smoking, allows_events, pet_fee, damage_deposit, quiet_hours_start, quiet_hours_end, check_in_method, check_in_instruction, guest_safety_disclosures, booking].hash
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
