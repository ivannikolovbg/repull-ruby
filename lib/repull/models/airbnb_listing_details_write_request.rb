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
  # Update what kind of property this is, how many guests it sleeps and its bedrooms, beds and bathrooms, when the quiet hours are, how the guest gets in, the house manual, directions, Wi-Fi details or the host-only listing nickname. At least one field required. These are among the attributes Airbnb locks on established listings — see `blockedFields` on the response.
  class AirbnbListingDetailsWriteRequest < ApiModelBase
    # The coarse building family.
    attr_accessor :property_type_group

    # The specific type inside the group, e.g. `apartment`, `condominium`, `townhouse`, `guesthouse`. Airbnb validates it against the group, so send both when you are changing the kind of property.
    attr_accessor :property_type_category

    # What the guest gets of the property.
    attr_accessor :room_type_category

    # Whole hours on a 24h clock, as strings.
    attr_accessor :quiet_hours

    attr_accessor :check_in_option

    # The house manual guests see after booking.
    attr_accessor :house_manual

    # Directions to the property, shown to booked guests.
    attr_accessor :directions

    # Wi-Fi network name.
    attr_accessor :wifi_network

    # Wi-Fi password.
    attr_accessor :wifi_password

    # The most guests the place sleeps. Read back as `personCapacity`.
    attr_accessor :person_capacity

    # Number of bedrooms (0 for a studio). Read back as `bedrooms`.
    attr_accessor :bedrooms

    # Number of beds. Read back as `beds`.
    attr_accessor :beds

    # Number of bathrooms, in halves (1.5 = one full and one half bathroom). Read back as `bathrooms` (a string, e.g. `\"2.5\"`).
    attr_accessor :bathrooms

    # The listing's internal name in Airbnb — shown only to the host (in the listings list, calendar and reservations), never to guests. 1-40 characters; Airbnb refuses longer. Not the guest-facing title, which is `name` on `PUT …/descriptions`. Read it back as `listingNickname` on `GET …/details`.
    attr_accessor :listing_nickname

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'property_type_group' => :'property_type_group',
        :'property_type_category' => :'property_type_category',
        :'room_type_category' => :'room_type_category',
        :'quiet_hours' => :'quiet_hours',
        :'check_in_option' => :'check_in_option',
        :'house_manual' => :'house_manual',
        :'directions' => :'directions',
        :'wifi_network' => :'wifi_network',
        :'wifi_password' => :'wifi_password',
        :'person_capacity' => :'person_capacity',
        :'bedrooms' => :'bedrooms',
        :'beds' => :'beds',
        :'bathrooms' => :'bathrooms',
        :'listing_nickname' => :'listing_nickname'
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
        :'property_type_group' => :'String',
        :'property_type_category' => :'String',
        :'room_type_category' => :'String',
        :'quiet_hours' => :'Array<AirbnbListingDetailsWriteRequestQuietHoursInner>',
        :'check_in_option' => :'AirbnbListingDetailsWriteRequestCheckInOption',
        :'house_manual' => :'String',
        :'directions' => :'String',
        :'wifi_network' => :'String',
        :'wifi_password' => :'String',
        :'person_capacity' => :'Integer',
        :'bedrooms' => :'Integer',
        :'beds' => :'Integer',
        :'bathrooms' => :'Float',
        :'listing_nickname' => :'String'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'house_manual',
        :'directions',
        :'wifi_network',
        :'wifi_password',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::AirbnbListingDetailsWriteRequest` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::AirbnbListingDetailsWriteRequest`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'property_type_group')
        self.property_type_group = attributes[:'property_type_group']
      end

      if attributes.key?(:'property_type_category')
        self.property_type_category = attributes[:'property_type_category']
      end

      if attributes.key?(:'room_type_category')
        self.room_type_category = attributes[:'room_type_category']
      end

      if attributes.key?(:'quiet_hours')
        if (value = attributes[:'quiet_hours']).is_a?(Array)
          self.quiet_hours = value
        end
      end

      if attributes.key?(:'check_in_option')
        self.check_in_option = attributes[:'check_in_option']
      end

      if attributes.key?(:'house_manual')
        self.house_manual = attributes[:'house_manual']
      end

      if attributes.key?(:'directions')
        self.directions = attributes[:'directions']
      end

      if attributes.key?(:'wifi_network')
        self.wifi_network = attributes[:'wifi_network']
      end

      if attributes.key?(:'wifi_password')
        self.wifi_password = attributes[:'wifi_password']
      end

      if attributes.key?(:'person_capacity')
        self.person_capacity = attributes[:'person_capacity']
      end

      if attributes.key?(:'bedrooms')
        self.bedrooms = attributes[:'bedrooms']
      end

      if attributes.key?(:'beds')
        self.beds = attributes[:'beds']
      end

      if attributes.key?(:'bathrooms')
        self.bathrooms = attributes[:'bathrooms']
      end

      if attributes.key?(:'listing_nickname')
        self.listing_nickname = attributes[:'listing_nickname']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if !@quiet_hours.nil? && @quiet_hours.length < 1
        invalid_properties.push('invalid value for "quiet_hours", number of items must be greater than or equal to 1.')
      end

      if !@house_manual.nil? && @house_manual.to_s.length > 10000
        invalid_properties.push('invalid value for "house_manual", the character length must be smaller than or equal to 10000.')
      end

      if !@directions.nil? && @directions.to_s.length > 5000
        invalid_properties.push('invalid value for "directions", the character length must be smaller than or equal to 5000.')
      end

      if !@wifi_network.nil? && @wifi_network.to_s.length > 255
        invalid_properties.push('invalid value for "wifi_network", the character length must be smaller than or equal to 255.')
      end

      if !@wifi_password.nil? && @wifi_password.to_s.length > 255
        invalid_properties.push('invalid value for "wifi_password", the character length must be smaller than or equal to 255.')
      end

      if !@person_capacity.nil? && @person_capacity > 50
        invalid_properties.push('invalid value for "person_capacity", must be smaller than or equal to 50.')
      end

      if !@person_capacity.nil? && @person_capacity < 1
        invalid_properties.push('invalid value for "person_capacity", must be greater than or equal to 1.')
      end

      if !@bedrooms.nil? && @bedrooms > 50
        invalid_properties.push('invalid value for "bedrooms", must be smaller than or equal to 50.')
      end

      if !@bedrooms.nil? && @bedrooms < 0
        invalid_properties.push('invalid value for "bedrooms", must be greater than or equal to 0.')
      end

      if !@beds.nil? && @beds > 100
        invalid_properties.push('invalid value for "beds", must be smaller than or equal to 100.')
      end

      if !@beds.nil? && @beds < 0
        invalid_properties.push('invalid value for "beds", must be greater than or equal to 0.')
      end

      if !@bathrooms.nil? && @bathrooms > 50
        invalid_properties.push('invalid value for "bathrooms", must be smaller than or equal to 50.')
      end

      if !@bathrooms.nil? && @bathrooms < 0
        invalid_properties.push('invalid value for "bathrooms", must be greater than or equal to 0.')
      end

      if !@listing_nickname.nil? && @listing_nickname.to_s.length > 40
        invalid_properties.push('invalid value for "listing_nickname", the character length must be smaller than or equal to 40.')
      end

      if !@listing_nickname.nil? && @listing_nickname.to_s.length < 1
        invalid_properties.push('invalid value for "listing_nickname", the character length must be greater than or equal to 1.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if !@quiet_hours.nil? && @quiet_hours.length < 1
      return false if !@house_manual.nil? && @house_manual.to_s.length > 10000
      return false if !@directions.nil? && @directions.to_s.length > 5000
      return false if !@wifi_network.nil? && @wifi_network.to_s.length > 255
      return false if !@wifi_password.nil? && @wifi_password.to_s.length > 255
      return false if !@person_capacity.nil? && @person_capacity > 50
      return false if !@person_capacity.nil? && @person_capacity < 1
      return false if !@bedrooms.nil? && @bedrooms > 50
      return false if !@bedrooms.nil? && @bedrooms < 0
      return false if !@beds.nil? && @beds > 100
      return false if !@beds.nil? && @beds < 0
      return false if !@bathrooms.nil? && @bathrooms > 50
      return false if !@bathrooms.nil? && @bathrooms < 0
      return false if !@listing_nickname.nil? && @listing_nickname.to_s.length > 40
      return false if !@listing_nickname.nil? && @listing_nickname.to_s.length < 1
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] quiet_hours Value to be assigned
    def quiet_hours=(quiet_hours)
      if quiet_hours.nil?
        fail ArgumentError, 'quiet_hours cannot be nil'
      end

      if quiet_hours.length < 1
        fail ArgumentError, 'invalid value for "quiet_hours", number of items must be greater than or equal to 1.'
      end

      @quiet_hours = quiet_hours
    end

    # Custom attribute writer method with validation
    # @param [Object] house_manual Value to be assigned
    def house_manual=(house_manual)
      if !house_manual.nil? && house_manual.to_s.length > 10000
        fail ArgumentError, 'invalid value for "house_manual", the character length must be smaller than or equal to 10000.'
      end

      @house_manual = house_manual
    end

    # Custom attribute writer method with validation
    # @param [Object] directions Value to be assigned
    def directions=(directions)
      if !directions.nil? && directions.to_s.length > 5000
        fail ArgumentError, 'invalid value for "directions", the character length must be smaller than or equal to 5000.'
      end

      @directions = directions
    end

    # Custom attribute writer method with validation
    # @param [Object] wifi_network Value to be assigned
    def wifi_network=(wifi_network)
      if !wifi_network.nil? && wifi_network.to_s.length > 255
        fail ArgumentError, 'invalid value for "wifi_network", the character length must be smaller than or equal to 255.'
      end

      @wifi_network = wifi_network
    end

    # Custom attribute writer method with validation
    # @param [Object] wifi_password Value to be assigned
    def wifi_password=(wifi_password)
      if !wifi_password.nil? && wifi_password.to_s.length > 255
        fail ArgumentError, 'invalid value for "wifi_password", the character length must be smaller than or equal to 255.'
      end

      @wifi_password = wifi_password
    end

    # Custom attribute writer method with validation
    # @param [Object] person_capacity Value to be assigned
    def person_capacity=(person_capacity)
      if person_capacity.nil?
        fail ArgumentError, 'person_capacity cannot be nil'
      end

      if person_capacity > 50
        fail ArgumentError, 'invalid value for "person_capacity", must be smaller than or equal to 50.'
      end

      if person_capacity < 1
        fail ArgumentError, 'invalid value for "person_capacity", must be greater than or equal to 1.'
      end

      @person_capacity = person_capacity
    end

    # Custom attribute writer method with validation
    # @param [Object] bedrooms Value to be assigned
    def bedrooms=(bedrooms)
      if bedrooms.nil?
        fail ArgumentError, 'bedrooms cannot be nil'
      end

      if bedrooms > 50
        fail ArgumentError, 'invalid value for "bedrooms", must be smaller than or equal to 50.'
      end

      if bedrooms < 0
        fail ArgumentError, 'invalid value for "bedrooms", must be greater than or equal to 0.'
      end

      @bedrooms = bedrooms
    end

    # Custom attribute writer method with validation
    # @param [Object] beds Value to be assigned
    def beds=(beds)
      if beds.nil?
        fail ArgumentError, 'beds cannot be nil'
      end

      if beds > 100
        fail ArgumentError, 'invalid value for "beds", must be smaller than or equal to 100.'
      end

      if beds < 0
        fail ArgumentError, 'invalid value for "beds", must be greater than or equal to 0.'
      end

      @beds = beds
    end

    # Custom attribute writer method with validation
    # @param [Object] bathrooms Value to be assigned
    def bathrooms=(bathrooms)
      if bathrooms.nil?
        fail ArgumentError, 'bathrooms cannot be nil'
      end

      if bathrooms > 50
        fail ArgumentError, 'invalid value for "bathrooms", must be smaller than or equal to 50.'
      end

      if bathrooms < 0
        fail ArgumentError, 'invalid value for "bathrooms", must be greater than or equal to 0.'
      end

      @bathrooms = bathrooms
    end

    # Custom attribute writer method with validation
    # @param [Object] listing_nickname Value to be assigned
    def listing_nickname=(listing_nickname)
      if listing_nickname.nil?
        fail ArgumentError, 'listing_nickname cannot be nil'
      end

      if listing_nickname.to_s.length > 40
        fail ArgumentError, 'invalid value for "listing_nickname", the character length must be smaller than or equal to 40.'
      end

      if listing_nickname.to_s.length < 1
        fail ArgumentError, 'invalid value for "listing_nickname", the character length must be greater than or equal to 1.'
      end

      @listing_nickname = listing_nickname
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          property_type_group == o.property_type_group &&
          property_type_category == o.property_type_category &&
          room_type_category == o.room_type_category &&
          quiet_hours == o.quiet_hours &&
          check_in_option == o.check_in_option &&
          house_manual == o.house_manual &&
          directions == o.directions &&
          wifi_network == o.wifi_network &&
          wifi_password == o.wifi_password &&
          person_capacity == o.person_capacity &&
          bedrooms == o.bedrooms &&
          beds == o.beds &&
          bathrooms == o.bathrooms &&
          listing_nickname == o.listing_nickname
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [property_type_group, property_type_category, room_type_category, quiet_hours, check_in_option, house_manual, directions, wifi_network, wifi_password, person_capacity, bedrooms, beds, bathrooms, listing_nickname].hash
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
