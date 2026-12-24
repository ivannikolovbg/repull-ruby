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
  # Body of `PATCH /v1/channels/booking/properties/{id}/rooms/{roomId}`. Send any of: a new name (`unitNameId` or `name`, optionally with `unitTypeId`); the room's occupancy (`maxGuests`, `maxAdults`, `maxChildren`); its bathrooms (`bathrooms` as a count, or `bathroomDetails` as the layout). Any other field is refused: prices, availability and restrictions are never sent from here.
  class BookingRoomRenameRequest < ApiModelBase
    # Max guests in the room.
    attr_accessor :max_guests

    # Max adults, at most max guests. Booking.com prices an RLO rate for up to this many adults.
    attr_accessor :max_adults

    # Max children (ages 3-17), at most max guests. Infants are left as they are.
    attr_accessor :max_children

    # How many bathrooms the room has. Booking.com's existing bathrooms (and where they are) are kept; private ones are added or the last ones removed to reach the count. Send this or `bathroomDetails`.
    attr_accessor :bathrooms

    # The room's bathrooms, exactly: replaces what Booking.com has. `[]` removes them all. Send this or `bathrooms`.
    attr_accessor :bathroom_details

    # Booking.com unit name id, from `GET …/rooms/{roomId}/names`.
    attr_accessor :unit_name_id

    # The exact text of a Booking.com unit name (case-insensitive), resolved to its id.
    attr_accessor :name

    # Change the room's unit type too (one of `unitTypes[].unitTypeId` from `GET …/rooms/{roomId}/names`). Needs a name of that type. The room's beds and sub-rooms stay as they are.
    attr_accessor :unit_type_id

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'max_guests' => :'maxGuests',
        :'max_adults' => :'maxAdults',
        :'max_children' => :'maxChildren',
        :'bathrooms' => :'bathrooms',
        :'bathroom_details' => :'bathroomDetails',
        :'unit_name_id' => :'unitNameId',
        :'name' => :'name',
        :'unit_type_id' => :'unitTypeId'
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
        :'max_guests' => :'Integer',
        :'max_adults' => :'Integer',
        :'max_children' => :'Integer',
        :'bathrooms' => :'Integer',
        :'bathroom_details' => :'Array<BookingRoomRenameRequestBathroomDetailsInner>',
        :'unit_name_id' => :'Integer',
        :'name' => :'String',
        :'unit_type_id' => :'Integer'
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
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::BookingRoomRenameRequest` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::BookingRoomRenameRequest`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'max_guests')
        self.max_guests = attributes[:'max_guests']
      end

      if attributes.key?(:'max_adults')
        self.max_adults = attributes[:'max_adults']
      end

      if attributes.key?(:'max_children')
        self.max_children = attributes[:'max_children']
      end

      if attributes.key?(:'bathrooms')
        self.bathrooms = attributes[:'bathrooms']
      end

      if attributes.key?(:'bathroom_details')
        if (value = attributes[:'bathroom_details']).is_a?(Array)
          self.bathroom_details = value
        end
      end

      if attributes.key?(:'unit_name_id')
        self.unit_name_id = attributes[:'unit_name_id']
      end

      if attributes.key?(:'name')
        self.name = attributes[:'name']
      end

      if attributes.key?(:'unit_type_id')
        self.unit_type_id = attributes[:'unit_type_id']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if !@max_guests.nil? && @max_guests > 100
        invalid_properties.push('invalid value for "max_guests", must be smaller than or equal to 100.')
      end

      if !@max_guests.nil? && @max_guests < 1
        invalid_properties.push('invalid value for "max_guests", must be greater than or equal to 1.')
      end

      if !@max_adults.nil? && @max_adults > 100
        invalid_properties.push('invalid value for "max_adults", must be smaller than or equal to 100.')
      end

      if !@max_adults.nil? && @max_adults < 1
        invalid_properties.push('invalid value for "max_adults", must be greater than or equal to 1.')
      end

      if !@max_children.nil? && @max_children > 100
        invalid_properties.push('invalid value for "max_children", must be smaller than or equal to 100.')
      end

      if !@max_children.nil? && @max_children < 0
        invalid_properties.push('invalid value for "max_children", must be greater than or equal to 0.')
      end

      if !@bathrooms.nil? && @bathrooms > 20
        invalid_properties.push('invalid value for "bathrooms", must be smaller than or equal to 20.')
      end

      if !@bathrooms.nil? && @bathrooms < 0
        invalid_properties.push('invalid value for "bathrooms", must be greater than or equal to 0.')
      end

      if !@bathroom_details.nil? && @bathroom_details.length > 20
        invalid_properties.push('invalid value for "bathroom_details", number of items must be less than or equal to 20.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if !@max_guests.nil? && @max_guests > 100
      return false if !@max_guests.nil? && @max_guests < 1
      return false if !@max_adults.nil? && @max_adults > 100
      return false if !@max_adults.nil? && @max_adults < 1
      return false if !@max_children.nil? && @max_children > 100
      return false if !@max_children.nil? && @max_children < 0
      return false if !@bathrooms.nil? && @bathrooms > 20
      return false if !@bathrooms.nil? && @bathrooms < 0
      return false if !@bathroom_details.nil? && @bathroom_details.length > 20
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] max_guests Value to be assigned
    def max_guests=(max_guests)
      if max_guests.nil?
        fail ArgumentError, 'max_guests cannot be nil'
      end

      if max_guests > 100
        fail ArgumentError, 'invalid value for "max_guests", must be smaller than or equal to 100.'
      end

      if max_guests < 1
        fail ArgumentError, 'invalid value for "max_guests", must be greater than or equal to 1.'
      end

      @max_guests = max_guests
    end

    # Custom attribute writer method with validation
    # @param [Object] max_adults Value to be assigned
    def max_adults=(max_adults)
      if max_adults.nil?
        fail ArgumentError, 'max_adults cannot be nil'
      end

      if max_adults > 100
        fail ArgumentError, 'invalid value for "max_adults", must be smaller than or equal to 100.'
      end

      if max_adults < 1
        fail ArgumentError, 'invalid value for "max_adults", must be greater than or equal to 1.'
      end

      @max_adults = max_adults
    end

    # Custom attribute writer method with validation
    # @param [Object] max_children Value to be assigned
    def max_children=(max_children)
      if max_children.nil?
        fail ArgumentError, 'max_children cannot be nil'
      end

      if max_children > 100
        fail ArgumentError, 'invalid value for "max_children", must be smaller than or equal to 100.'
      end

      if max_children < 0
        fail ArgumentError, 'invalid value for "max_children", must be greater than or equal to 0.'
      end

      @max_children = max_children
    end

    # Custom attribute writer method with validation
    # @param [Object] bathrooms Value to be assigned
    def bathrooms=(bathrooms)
      if bathrooms.nil?
        fail ArgumentError, 'bathrooms cannot be nil'
      end

      if bathrooms > 20
        fail ArgumentError, 'invalid value for "bathrooms", must be smaller than or equal to 20.'
      end

      if bathrooms < 0
        fail ArgumentError, 'invalid value for "bathrooms", must be greater than or equal to 0.'
      end

      @bathrooms = bathrooms
    end

    # Custom attribute writer method with validation
    # @param [Object] bathroom_details Value to be assigned
    def bathroom_details=(bathroom_details)
      if bathroom_details.nil?
        fail ArgumentError, 'bathroom_details cannot be nil'
      end

      if bathroom_details.length > 20
        fail ArgumentError, 'invalid value for "bathroom_details", number of items must be less than or equal to 20.'
      end

      @bathroom_details = bathroom_details
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          max_guests == o.max_guests &&
          max_adults == o.max_adults &&
          max_children == o.max_children &&
          bathrooms == o.bathrooms &&
          bathroom_details == o.bathroom_details &&
          unit_name_id == o.unit_name_id &&
          name == o.name &&
          unit_type_id == o.unit_type_id
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [max_guests, max_adults, max_children, bathrooms, bathroom_details, unit_name_id, name, unit_type_id].hash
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
