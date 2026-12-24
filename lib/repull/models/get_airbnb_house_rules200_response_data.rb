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
  class GetAirbnbHouseRules200ResponseData < ApiModelBase
    # Earliest check-in, `HH:00` or `FLEXIBLE`.
    attr_accessor :check_in_time

    # Latest check-in (Airbnb only).
    attr_accessor :check_in_time_end

    attr_accessor :check_out_time

    attr_accessor :max_guests

    attr_accessor :children

    attr_accessor :infants

    attr_accessor :pets

    attr_accessor :smoking

    attr_accessor :events

    attr_accessor :expectations

    attr_accessor :house_rules

    # The requests during the stay: the house rules as one text, as Airbnb shows them on the listing. `null` when empty.
    attr_accessor :requests_during_stay

    attr_accessor :local_rules

    attr_accessor :quiet_hours

    # Where the request fields come from: `airbnb` = Repull's copy of Airbnb's current read (see `requestsSyncedAt`); `legacy_sync` = the listing has not been read on Airbnb's newer API yet, so the values come from the older sync (it has no local rules or quiet hours); `none` = no data yet. `?source=live` reads Airbnb now.
    attr_accessor :requests_source

    # When Repull last read these fields from Airbnb.
    attr_accessor :requests_synced_at

    # The Airbnb property this listing is grouped into (B&B and serviced-apartment listings sharing a host and an address), else `null`.
    attr_accessor :airbnb_property_id

    # The fields read live from the Airbnb property (grouped listings only). Empty when the listing is not grouped, or when the property could not be read and the stored copy is shown.
    attr_accessor :property_fields

    attr_accessor :content_review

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
        :'check_in_time' => :'checkInTime',
        :'check_in_time_end' => :'checkInTimeEnd',
        :'check_out_time' => :'checkOutTime',
        :'max_guests' => :'maxGuests',
        :'children' => :'children',
        :'infants' => :'infants',
        :'pets' => :'pets',
        :'smoking' => :'smoking',
        :'events' => :'events',
        :'expectations' => :'expectations',
        :'house_rules' => :'houseRules',
        :'requests_during_stay' => :'requestsDuringStay',
        :'local_rules' => :'localRules',
        :'quiet_hours' => :'quietHours',
        :'requests_source' => :'requestsSource',
        :'requests_synced_at' => :'requestsSyncedAt',
        :'airbnb_property_id' => :'airbnbPropertyId',
        :'property_fields' => :'propertyFields',
        :'content_review' => :'contentReview'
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
        :'check_in_time' => :'String',
        :'check_in_time_end' => :'String',
        :'check_out_time' => :'String',
        :'max_guests' => :'Integer',
        :'children' => :'GetAirbnbHouseRules200ResponseDataChildren',
        :'infants' => :'GetAirbnbHouseRules200ResponseDataChildren',
        :'pets' => :'GetAirbnbHouseRules200ResponseDataChildren',
        :'smoking' => :'GetAirbnbHouseRules200ResponseDataChildren',
        :'events' => :'GetAirbnbHouseRules200ResponseDataChildren',
        :'expectations' => :'Array<Hash<String, Object>>',
        :'house_rules' => :'Array<GetAirbnbHouseRules200ResponseDataHouseRulesInner>',
        :'requests_during_stay' => :'String',
        :'local_rules' => :'GetAirbnbHouseRules200ResponseDataLocalRules',
        :'quiet_hours' => :'GetAirbnbHouseRules200ResponseDataQuietHours',
        :'requests_source' => :'String',
        :'requests_synced_at' => :'Time',
        :'airbnb_property_id' => :'String',
        :'property_fields' => :'Array<String>',
        :'content_review' => :'GetAirbnbCheckoutGuide200ResponseContentReview'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'check_in_time',
        :'check_in_time_end',
        :'check_out_time',
        :'max_guests',
        :'requests_during_stay',
        :'local_rules',
        :'quiet_hours',
        :'requests_synced_at',
        :'airbnb_property_id',
        :'content_review'
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::GetAirbnbHouseRules200ResponseData` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::GetAirbnbHouseRules200ResponseData`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'check_in_time')
        self.check_in_time = attributes[:'check_in_time']
      end

      if attributes.key?(:'check_in_time_end')
        self.check_in_time_end = attributes[:'check_in_time_end']
      end

      if attributes.key?(:'check_out_time')
        self.check_out_time = attributes[:'check_out_time']
      end

      if attributes.key?(:'max_guests')
        self.max_guests = attributes[:'max_guests']
      end

      if attributes.key?(:'children')
        self.children = attributes[:'children']
      end

      if attributes.key?(:'infants')
        self.infants = attributes[:'infants']
      end

      if attributes.key?(:'pets')
        self.pets = attributes[:'pets']
      end

      if attributes.key?(:'smoking')
        self.smoking = attributes[:'smoking']
      end

      if attributes.key?(:'events')
        self.events = attributes[:'events']
      end

      if attributes.key?(:'expectations')
        if (value = attributes[:'expectations']).is_a?(Array)
          self.expectations = value
        end
      end

      if attributes.key?(:'house_rules')
        if (value = attributes[:'house_rules']).is_a?(Array)
          self.house_rules = value
        end
      end

      if attributes.key?(:'requests_during_stay')
        self.requests_during_stay = attributes[:'requests_during_stay']
      end

      if attributes.key?(:'local_rules')
        self.local_rules = attributes[:'local_rules']
      end

      if attributes.key?(:'quiet_hours')
        self.quiet_hours = attributes[:'quiet_hours']
      end

      if attributes.key?(:'requests_source')
        self.requests_source = attributes[:'requests_source']
      end

      if attributes.key?(:'requests_synced_at')
        self.requests_synced_at = attributes[:'requests_synced_at']
      end

      if attributes.key?(:'airbnb_property_id')
        self.airbnb_property_id = attributes[:'airbnb_property_id']
      end

      if attributes.key?(:'property_fields')
        if (value = attributes[:'property_fields']).is_a?(Array)
          self.property_fields = value
        end
      end

      if attributes.key?(:'content_review')
        self.content_review = attributes[:'content_review']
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
      requests_source_validator = EnumAttributeValidator.new('String', ["airbnb", "legacy_sync", "none"])
      return false unless requests_source_validator.valid?(@requests_source)
      true
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] requests_source Object to be assigned
    def requests_source=(requests_source)
      validator = EnumAttributeValidator.new('String', ["airbnb", "legacy_sync", "none"])
      unless validator.valid?(requests_source)
        fail ArgumentError, "invalid value for \"requests_source\", must be one of #{validator.allowable_values}."
      end
      @requests_source = requests_source
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          check_in_time == o.check_in_time &&
          check_in_time_end == o.check_in_time_end &&
          check_out_time == o.check_out_time &&
          max_guests == o.max_guests &&
          children == o.children &&
          infants == o.infants &&
          pets == o.pets &&
          smoking == o.smoking &&
          events == o.events &&
          expectations == o.expectations &&
          house_rules == o.house_rules &&
          requests_during_stay == o.requests_during_stay &&
          local_rules == o.local_rules &&
          quiet_hours == o.quiet_hours &&
          requests_source == o.requests_source &&
          requests_synced_at == o.requests_synced_at &&
          airbnb_property_id == o.airbnb_property_id &&
          property_fields == o.property_fields &&
          content_review == o.content_review
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [check_in_time, check_in_time_end, check_out_time, max_guests, children, infants, pets, smoking, events, expectations, house_rules, requests_during_stay, local_rules, quiet_hours, requests_source, requests_synced_at, airbnb_property_id, property_fields, content_review].hash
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
