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
  # Which fields a listing takes depends on whether it is managed in a PMS — see the operation description and `GET /v1/listings/{id}` → `capabilities.reservations`. A field the listing cannot take is refused by name (`422 unsupported_field`), never dropped. Send `listingId` for one unit, or `units` for several units in one booking.
  class ReservationCreateRequest < ApiModelBase
    # Internal Repull property id — see `GET /v1/properties`. Required unless `units` is sent (then optional, and one of its lines).
    attr_accessor :listing_id

    # Several units (rooms) in ONE booking, all in one property — where `capabilities.reservations.multiUnit` is true. Each line is a listing (room type), how many units of it, and the guests in EACH of those units; a line with `unitId` books that one unit. Every unit becomes its own reservation (`reservations` in the response). Changing or cancelling one unit of such a booking is done in the PMS (`409 pms_group_booking`).
    attr_accessor :units

    # Book against a group hold (`GET /v1/group-holds` → `id`), where `capabilities.reservations.groupHoldBooking` is true.
    attr_accessor :group_hold_id

    attr_accessor :check_in

    # Must be after `checkIn`.
    attr_accessor :check_out

    attr_accessor :guest

    # OTA platforms are deliberately absent — those reservations are owned by the channel and arrive through sync. `owner` is refused on a PMS listing (block owner stays in the PMS).
    attr_accessor :platform

    # `confirmed` (default) or `tentative` (an optional hold, where the PMS has one). On a listing not managed in a PMS the value is passed to the reservation pipeline as before.
    attr_accessor :status

    attr_accessor :adults

    attr_accessor :children

    # Total guests. On a PMS listing without `adults`, used as the adult count.
    attr_accessor :guest_count

    # PMS listings only: the total for the whole stay, in the listing's currency. Honoured where `capabilities.reservations.customPrice` is true; omit it and the PMS prices the stay (from its quote where it has one). Refused on a listing not managed in a PMS, whose rate engine prices the stay.
    attr_accessor :total_price

    # PMS listings only: booking notes stored in the PMS.
    attr_accessor :notes

    # PMS listings only: book this unit (`GET /v1/listings/{id}` → `units[].id`). Refused by PMSs that cannot target a unit.
    attr_accessor :unit_id

    # PMS listings only: ask the PMS to email the guest its own confirmation, where the PMS supports it.
    attr_accessor :send_confirmation_email

    # Listings not managed in a PMS only.
    attr_accessor :check_in_time

    # Listings not managed in a PMS only.
    attr_accessor :check_out_time

    # Listings not managed in a PMS only: attach an existing guest instead of matching/creating one. Must belong to this workspace.
    attr_accessor :guest_id

    # Listings not managed in a PMS only (a PMS books in the property's currency).
    attr_accessor :currency

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'listing_id' => :'listingId',
        :'units' => :'units',
        :'group_hold_id' => :'groupHoldId',
        :'check_in' => :'checkIn',
        :'check_out' => :'checkOut',
        :'guest' => :'guest',
        :'platform' => :'platform',
        :'status' => :'status',
        :'adults' => :'adults',
        :'children' => :'children',
        :'guest_count' => :'guestCount',
        :'total_price' => :'totalPrice',
        :'notes' => :'notes',
        :'unit_id' => :'unitId',
        :'send_confirmation_email' => :'sendConfirmationEmail',
        :'check_in_time' => :'checkInTime',
        :'check_out_time' => :'checkOutTime',
        :'guest_id' => :'guestId',
        :'currency' => :'currency'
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
        :'listing_id' => :'Integer',
        :'units' => :'Array<ReservationUnitLine>',
        :'group_hold_id' => :'String',
        :'check_in' => :'Date',
        :'check_out' => :'Date',
        :'guest' => :'ReservationGuestInput',
        :'platform' => :'String',
        :'status' => :'String',
        :'adults' => :'Integer',
        :'children' => :'Integer',
        :'guest_count' => :'Integer',
        :'total_price' => :'Float',
        :'notes' => :'String',
        :'unit_id' => :'String',
        :'send_confirmation_email' => :'Boolean',
        :'check_in_time' => :'String',
        :'check_out_time' => :'String',
        :'guest_id' => :'Integer',
        :'currency' => :'String'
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
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ReservationCreateRequest` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ReservationCreateRequest`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      end

      if attributes.key?(:'units')
        if (value = attributes[:'units']).is_a?(Array)
          self.units = value
        end
      end

      if attributes.key?(:'group_hold_id')
        self.group_hold_id = attributes[:'group_hold_id']
      end

      if attributes.key?(:'check_in')
        self.check_in = attributes[:'check_in']
      else
        self.check_in = nil
      end

      if attributes.key?(:'check_out')
        self.check_out = attributes[:'check_out']
      else
        self.check_out = nil
      end

      if attributes.key?(:'guest')
        self.guest = attributes[:'guest']
      else
        self.guest = nil
      end

      if attributes.key?(:'platform')
        self.platform = attributes[:'platform']
      else
        self.platform = 'direct'
      end

      if attributes.key?(:'status')
        self.status = attributes[:'status']
      else
        self.status = 'confirmed'
      end

      if attributes.key?(:'adults')
        self.adults = attributes[:'adults']
      end

      if attributes.key?(:'children')
        self.children = attributes[:'children']
      end

      if attributes.key?(:'guest_count')
        self.guest_count = attributes[:'guest_count']
      end

      if attributes.key?(:'total_price')
        self.total_price = attributes[:'total_price']
      end

      if attributes.key?(:'notes')
        self.notes = attributes[:'notes']
      end

      if attributes.key?(:'unit_id')
        self.unit_id = attributes[:'unit_id']
      end

      if attributes.key?(:'send_confirmation_email')
        self.send_confirmation_email = attributes[:'send_confirmation_email']
      end

      if attributes.key?(:'check_in_time')
        self.check_in_time = attributes[:'check_in_time']
      end

      if attributes.key?(:'check_out_time')
        self.check_out_time = attributes[:'check_out_time']
      end

      if attributes.key?(:'guest_id')
        self.guest_id = attributes[:'guest_id']
      end

      if attributes.key?(:'currency')
        self.currency = attributes[:'currency']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if !@units.nil? && @units.length > 50
        invalid_properties.push('invalid value for "units", number of items must be less than or equal to 50.')
      end

      if !@units.nil? && @units.length < 1
        invalid_properties.push('invalid value for "units", number of items must be greater than or equal to 1.')
      end

      if @check_in.nil?
        invalid_properties.push('invalid value for "check_in", check_in cannot be nil.')
      end

      if @check_out.nil?
        invalid_properties.push('invalid value for "check_out", check_out cannot be nil.')
      end

      if @guest.nil?
        invalid_properties.push('invalid value for "guest", guest cannot be nil.')
      end

      if !@adults.nil? && @adults < 1
        invalid_properties.push('invalid value for "adults", must be greater than or equal to 1.')
      end

      if !@children.nil? && @children < 0
        invalid_properties.push('invalid value for "children", must be greater than or equal to 0.')
      end

      if !@guest_count.nil? && @guest_count < 1
        invalid_properties.push('invalid value for "guest_count", must be greater than or equal to 1.')
      end

      if !@total_price.nil? && @total_price < 0
        invalid_properties.push('invalid value for "total_price", must be greater than or equal to 0.')
      end

      if !@notes.nil? && @notes.to_s.length > 5000
        invalid_properties.push('invalid value for "notes", the character length must be smaller than or equal to 5000.')
      end

      pattern = Regexp.new(/^([01]\d|2[0-3]):[0-5]\d$/)
      if !@check_in_time.nil? && @check_in_time !~ pattern
        invalid_properties.push("invalid value for \"check_in_time\", must conform to the pattern #{pattern}.")
      end

      pattern = Regexp.new(/^([01]\d|2[0-3]):[0-5]\d$/)
      if !@check_out_time.nil? && @check_out_time !~ pattern
        invalid_properties.push("invalid value for \"check_out_time\", must conform to the pattern #{pattern}.")
      end

      if !@currency.nil? && @currency.to_s.length > 3
        invalid_properties.push('invalid value for "currency", the character length must be smaller than or equal to 3.')
      end

      if !@currency.nil? && @currency.to_s.length < 3
        invalid_properties.push('invalid value for "currency", the character length must be greater than or equal to 3.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if !@units.nil? && @units.length > 50
      return false if !@units.nil? && @units.length < 1
      return false if @check_in.nil?
      return false if @check_out.nil?
      return false if @guest.nil?
      return false if !@adults.nil? && @adults < 1
      return false if !@children.nil? && @children < 0
      return false if !@guest_count.nil? && @guest_count < 1
      return false if !@total_price.nil? && @total_price < 0
      return false if !@notes.nil? && @notes.to_s.length > 5000
      return false if !@check_in_time.nil? && @check_in_time !~ Regexp.new(/^([01]\d|2[0-3]):[0-5]\d$/)
      return false if !@check_out_time.nil? && @check_out_time !~ Regexp.new(/^([01]\d|2[0-3]):[0-5]\d$/)
      return false if !@currency.nil? && @currency.to_s.length > 3
      return false if !@currency.nil? && @currency.to_s.length < 3
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] units Value to be assigned
    def units=(units)
      if units.nil?
        fail ArgumentError, 'units cannot be nil'
      end

      if units.length > 50
        fail ArgumentError, 'invalid value for "units", number of items must be less than or equal to 50.'
      end

      if units.length < 1
        fail ArgumentError, 'invalid value for "units", number of items must be greater than or equal to 1.'
      end

      @units = units
    end

    # Custom attribute writer method with validation
    # @param [Object] check_in Value to be assigned
    def check_in=(check_in)
      if check_in.nil?
        fail ArgumentError, 'check_in cannot be nil'
      end

      @check_in = check_in
    end

    # Custom attribute writer method with validation
    # @param [Object] check_out Value to be assigned
    def check_out=(check_out)
      if check_out.nil?
        fail ArgumentError, 'check_out cannot be nil'
      end

      @check_out = check_out
    end

    # Custom attribute writer method with validation
    # @param [Object] guest Value to be assigned
    def guest=(guest)
      if guest.nil?
        fail ArgumentError, 'guest cannot be nil'
      end

      @guest = guest
    end

    # Custom attribute writer method with validation
    # @param [Object] adults Value to be assigned
    def adults=(adults)
      if adults.nil?
        fail ArgumentError, 'adults cannot be nil'
      end

      if adults < 1
        fail ArgumentError, 'invalid value for "adults", must be greater than or equal to 1.'
      end

      @adults = adults
    end

    # Custom attribute writer method with validation
    # @param [Object] children Value to be assigned
    def children=(children)
      if children.nil?
        fail ArgumentError, 'children cannot be nil'
      end

      if children < 0
        fail ArgumentError, 'invalid value for "children", must be greater than or equal to 0.'
      end

      @children = children
    end

    # Custom attribute writer method with validation
    # @param [Object] guest_count Value to be assigned
    def guest_count=(guest_count)
      if guest_count.nil?
        fail ArgumentError, 'guest_count cannot be nil'
      end

      if guest_count < 1
        fail ArgumentError, 'invalid value for "guest_count", must be greater than or equal to 1.'
      end

      @guest_count = guest_count
    end

    # Custom attribute writer method with validation
    # @param [Object] total_price Value to be assigned
    def total_price=(total_price)
      if total_price.nil?
        fail ArgumentError, 'total_price cannot be nil'
      end

      if total_price < 0
        fail ArgumentError, 'invalid value for "total_price", must be greater than or equal to 0.'
      end

      @total_price = total_price
    end

    # Custom attribute writer method with validation
    # @param [Object] notes Value to be assigned
    def notes=(notes)
      if notes.nil?
        fail ArgumentError, 'notes cannot be nil'
      end

      if notes.to_s.length > 5000
        fail ArgumentError, 'invalid value for "notes", the character length must be smaller than or equal to 5000.'
      end

      @notes = notes
    end

    # Custom attribute writer method with validation
    # @param [Object] check_in_time Value to be assigned
    def check_in_time=(check_in_time)
      if check_in_time.nil?
        fail ArgumentError, 'check_in_time cannot be nil'
      end

      pattern = Regexp.new(/^([01]\d|2[0-3]):[0-5]\d$/)
      if check_in_time !~ pattern
        fail ArgumentError, "invalid value for \"check_in_time\", must conform to the pattern #{pattern}."
      end

      @check_in_time = check_in_time
    end

    # Custom attribute writer method with validation
    # @param [Object] check_out_time Value to be assigned
    def check_out_time=(check_out_time)
      if check_out_time.nil?
        fail ArgumentError, 'check_out_time cannot be nil'
      end

      pattern = Regexp.new(/^([01]\d|2[0-3]):[0-5]\d$/)
      if check_out_time !~ pattern
        fail ArgumentError, "invalid value for \"check_out_time\", must conform to the pattern #{pattern}."
      end

      @check_out_time = check_out_time
    end

    # Custom attribute writer method with validation
    # @param [Object] currency Value to be assigned
    def currency=(currency)
      if currency.nil?
        fail ArgumentError, 'currency cannot be nil'
      end

      if currency.to_s.length > 3
        fail ArgumentError, 'invalid value for "currency", the character length must be smaller than or equal to 3.'
      end

      if currency.to_s.length < 3
        fail ArgumentError, 'invalid value for "currency", the character length must be greater than or equal to 3.'
      end

      @currency = currency
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          listing_id == o.listing_id &&
          units == o.units &&
          group_hold_id == o.group_hold_id &&
          check_in == o.check_in &&
          check_out == o.check_out &&
          guest == o.guest &&
          platform == o.platform &&
          status == o.status &&
          adults == o.adults &&
          children == o.children &&
          guest_count == o.guest_count &&
          total_price == o.total_price &&
          notes == o.notes &&
          unit_id == o.unit_id &&
          send_confirmation_email == o.send_confirmation_email &&
          check_in_time == o.check_in_time &&
          check_out_time == o.check_out_time &&
          guest_id == o.guest_id &&
          currency == o.currency
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [listing_id, units, group_hold_id, check_in, check_out, guest, platform, status, adults, children, guest_count, total_price, notes, unit_id, send_confirmation_email, check_in_time, check_out_time, guest_id, currency].hash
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
