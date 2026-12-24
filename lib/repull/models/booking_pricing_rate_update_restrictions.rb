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
  # Length-of-stay and arrival restrictions for the nights in this update. Omit a field to leave that restriction untouched — nothing you do not state is changed.  These are written on Booking.com's availability notification, which is the wire that carries a restriction when no inventory changes hands. Sending them alongside a price is supported: the prices and the restrictions are two writes, and the response reports each one separately (`price` and `restrictions`), so a half that lands is never reported as a failure and a half that is refused is never reported as applied.  The advance booking window (`minAdvanceRes` / `maxAdvanceRes`) goes on the same notification, beside each night's own open/closed status, which Repull reads first so a closed night stays closed.  `exactStayArrival` is refused with `422 restriction_not_supported` naming the field: Repull does not write it, and dropping a restriction you stated would be worse than refusing it. Set it on the rate plan in the Booking.com Extranet.
  class BookingPricingRateUpdateRestrictions < ApiModelBase
    # Stay-through minimum length of stay — every stay that covers these nights must be at least this long. `1`–`91`; `0` removes the minimum. Booking.com stores a 1-night minimum as no minimum at all, so `minStay: 1` reads back as `0` and is reported as applied. Above `91` returns `422 restriction_out_of_range` (Booking.com would store 91).
    attr_accessor :min_stay

    # Stay-through maximum length of stay — no stay covering these nights may be longer. `1`–`90`; `0` removes the maximum. Above `90` returns `422 restriction_out_of_range`: Booking.com acknowledges a larger value and then stores no maximum, so send `0` for \"no limit\".
    attr_accessor :max_stay

    # Closed-to-arrival — guests may not check in on these nights. `false` clears the flag; omit the field to leave it as it is.
    attr_accessor :closed_to_arrival

    # Closed-to-departure — guests may not check out on these nights. `false` clears the flag; omit the field to leave it as it is.
    attr_accessor :closed_to_departure

    # Arrival-based minimum length of stay — applies to stays that START on these nights, rather than any stay covering them. `1`–`91`; `0` removes it. Above `91` returns `422 restriction_out_of_range`.
    attr_accessor :min_stay_arrival

    # Arrival-based maximum length of stay — the longest stay that may START on these nights. `1`–`90`; `0` removes the maximum. Above `90` (for example `365`) returns `422 restriction_out_of_range`: Booking.com acknowledges it and then stores no maximum (`0`), so send `0` for \"no limit\".
    attr_accessor :max_stay_arrival

    # Refused. Repull does not write an exact arrival-based stay length to Booking.com; sending it returns `422 restriction_not_supported` naming `updates[N].restrictions.exactStayArrival`. Set it on the rate plan in the Booking.com Extranet.
    attr_accessor :exact_stay_arrival

    # Minimum advance booking window — how long before a night (counted to 24:00 on that night, property time) a guest must book it. Booking.com's format: days and/or hours as `nD`, `nH` or `nDnH` (`\"2D\"`, `\"12H\"`, `\"1D6H\"`), at most `\"360D\"`. `\"0D\"` removes it. Anything else returns `422 restriction_out_of_range`. Booking.com keeps the window per night beside the night's own open/closed status, so Repull reads each night first and writes it back with that status — a closed night stays closed. Read back after the write like the other restrictions (`verification.rows`, where no window reads as `\"0D\"`).
    attr_accessor :min_advance_res

    # Maximum advance booking window — how far ahead a guest may book a night. Same format and limits as `minAdvanceRes` (`nD`, `nH` or `nDnH`, at most `\"360D\"`; `\"0D\"` removes it). Send only the one you want to change: the other is left as it is.
    attr_accessor :max_advance_res

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'min_stay' => :'minStay',
        :'max_stay' => :'maxStay',
        :'closed_to_arrival' => :'closedToArrival',
        :'closed_to_departure' => :'closedToDeparture',
        :'min_stay_arrival' => :'minStayArrival',
        :'max_stay_arrival' => :'maxStayArrival',
        :'exact_stay_arrival' => :'exactStayArrival',
        :'min_advance_res' => :'minAdvanceRes',
        :'max_advance_res' => :'maxAdvanceRes'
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
        :'min_stay' => :'Integer',
        :'max_stay' => :'Integer',
        :'closed_to_arrival' => :'Boolean',
        :'closed_to_departure' => :'Boolean',
        :'min_stay_arrival' => :'Integer',
        :'max_stay_arrival' => :'Integer',
        :'exact_stay_arrival' => :'Integer',
        :'min_advance_res' => :'String',
        :'max_advance_res' => :'String'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'min_stay',
        :'max_stay',
        :'closed_to_arrival',
        :'closed_to_departure',
        :'min_stay_arrival',
        :'max_stay_arrival',
        :'exact_stay_arrival',
        :'min_advance_res',
        :'max_advance_res'
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::BookingPricingRateUpdateRestrictions` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::BookingPricingRateUpdateRestrictions`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'min_stay')
        self.min_stay = attributes[:'min_stay']
      end

      if attributes.key?(:'max_stay')
        self.max_stay = attributes[:'max_stay']
      end

      if attributes.key?(:'closed_to_arrival')
        self.closed_to_arrival = attributes[:'closed_to_arrival']
      end

      if attributes.key?(:'closed_to_departure')
        self.closed_to_departure = attributes[:'closed_to_departure']
      end

      if attributes.key?(:'min_stay_arrival')
        self.min_stay_arrival = attributes[:'min_stay_arrival']
      end

      if attributes.key?(:'max_stay_arrival')
        self.max_stay_arrival = attributes[:'max_stay_arrival']
      end

      if attributes.key?(:'exact_stay_arrival')
        self.exact_stay_arrival = attributes[:'exact_stay_arrival']
      end

      if attributes.key?(:'min_advance_res')
        self.min_advance_res = attributes[:'min_advance_res']
      end

      if attributes.key?(:'max_advance_res')
        self.max_advance_res = attributes[:'max_advance_res']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if !@min_stay.nil? && @min_stay > 91
        invalid_properties.push('invalid value for "min_stay", must be smaller than or equal to 91.')
      end

      if !@min_stay.nil? && @min_stay < 0
        invalid_properties.push('invalid value for "min_stay", must be greater than or equal to 0.')
      end

      if !@max_stay.nil? && @max_stay > 90
        invalid_properties.push('invalid value for "max_stay", must be smaller than or equal to 90.')
      end

      if !@max_stay.nil? && @max_stay < 0
        invalid_properties.push('invalid value for "max_stay", must be greater than or equal to 0.')
      end

      if !@min_stay_arrival.nil? && @min_stay_arrival > 91
        invalid_properties.push('invalid value for "min_stay_arrival", must be smaller than or equal to 91.')
      end

      if !@min_stay_arrival.nil? && @min_stay_arrival < 0
        invalid_properties.push('invalid value for "min_stay_arrival", must be greater than or equal to 0.')
      end

      if !@max_stay_arrival.nil? && @max_stay_arrival > 90
        invalid_properties.push('invalid value for "max_stay_arrival", must be smaller than or equal to 90.')
      end

      if !@max_stay_arrival.nil? && @max_stay_arrival < 0
        invalid_properties.push('invalid value for "max_stay_arrival", must be greater than or equal to 0.')
      end

      pattern = Regexp.new(/^(\d+[Dd])?(\d+[Hh])?$/)
      if !@min_advance_res.nil? && @min_advance_res !~ pattern
        invalid_properties.push("invalid value for \"min_advance_res\", must conform to the pattern #{pattern}.")
      end

      pattern = Regexp.new(/^(\d+[Dd])?(\d+[Hh])?$/)
      if !@max_advance_res.nil? && @max_advance_res !~ pattern
        invalid_properties.push("invalid value for \"max_advance_res\", must conform to the pattern #{pattern}.")
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if !@min_stay.nil? && @min_stay > 91
      return false if !@min_stay.nil? && @min_stay < 0
      return false if !@max_stay.nil? && @max_stay > 90
      return false if !@max_stay.nil? && @max_stay < 0
      return false if !@min_stay_arrival.nil? && @min_stay_arrival > 91
      return false if !@min_stay_arrival.nil? && @min_stay_arrival < 0
      return false if !@max_stay_arrival.nil? && @max_stay_arrival > 90
      return false if !@max_stay_arrival.nil? && @max_stay_arrival < 0
      return false if !@min_advance_res.nil? && @min_advance_res !~ Regexp.new(/^(\d+[Dd])?(\d+[Hh])?$/)
      return false if !@max_advance_res.nil? && @max_advance_res !~ Regexp.new(/^(\d+[Dd])?(\d+[Hh])?$/)
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] min_stay Value to be assigned
    def min_stay=(min_stay)
      if !min_stay.nil? && min_stay > 91
        fail ArgumentError, 'invalid value for "min_stay", must be smaller than or equal to 91.'
      end

      if !min_stay.nil? && min_stay < 0
        fail ArgumentError, 'invalid value for "min_stay", must be greater than or equal to 0.'
      end

      @min_stay = min_stay
    end

    # Custom attribute writer method with validation
    # @param [Object] max_stay Value to be assigned
    def max_stay=(max_stay)
      if !max_stay.nil? && max_stay > 90
        fail ArgumentError, 'invalid value for "max_stay", must be smaller than or equal to 90.'
      end

      if !max_stay.nil? && max_stay < 0
        fail ArgumentError, 'invalid value for "max_stay", must be greater than or equal to 0.'
      end

      @max_stay = max_stay
    end

    # Custom attribute writer method with validation
    # @param [Object] min_stay_arrival Value to be assigned
    def min_stay_arrival=(min_stay_arrival)
      if !min_stay_arrival.nil? && min_stay_arrival > 91
        fail ArgumentError, 'invalid value for "min_stay_arrival", must be smaller than or equal to 91.'
      end

      if !min_stay_arrival.nil? && min_stay_arrival < 0
        fail ArgumentError, 'invalid value for "min_stay_arrival", must be greater than or equal to 0.'
      end

      @min_stay_arrival = min_stay_arrival
    end

    # Custom attribute writer method with validation
    # @param [Object] max_stay_arrival Value to be assigned
    def max_stay_arrival=(max_stay_arrival)
      if !max_stay_arrival.nil? && max_stay_arrival > 90
        fail ArgumentError, 'invalid value for "max_stay_arrival", must be smaller than or equal to 90.'
      end

      if !max_stay_arrival.nil? && max_stay_arrival < 0
        fail ArgumentError, 'invalid value for "max_stay_arrival", must be greater than or equal to 0.'
      end

      @max_stay_arrival = max_stay_arrival
    end

    # Custom attribute writer method with validation
    # @param [Object] min_advance_res Value to be assigned
    def min_advance_res=(min_advance_res)
      pattern = Regexp.new(/^(\d+[Dd])?(\d+[Hh])?$/)
      if !min_advance_res.nil? && min_advance_res !~ pattern
        fail ArgumentError, "invalid value for \"min_advance_res\", must conform to the pattern #{pattern}."
      end

      @min_advance_res = min_advance_res
    end

    # Custom attribute writer method with validation
    # @param [Object] max_advance_res Value to be assigned
    def max_advance_res=(max_advance_res)
      pattern = Regexp.new(/^(\d+[Dd])?(\d+[Hh])?$/)
      if !max_advance_res.nil? && max_advance_res !~ pattern
        fail ArgumentError, "invalid value for \"max_advance_res\", must conform to the pattern #{pattern}."
      end

      @max_advance_res = max_advance_res
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          min_stay == o.min_stay &&
          max_stay == o.max_stay &&
          closed_to_arrival == o.closed_to_arrival &&
          closed_to_departure == o.closed_to_departure &&
          min_stay_arrival == o.min_stay_arrival &&
          max_stay_arrival == o.max_stay_arrival &&
          exact_stay_arrival == o.exact_stay_arrival &&
          min_advance_res == o.min_advance_res &&
          max_advance_res == o.max_advance_res
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [min_stay, max_stay, closed_to_arrival, closed_to_departure, min_stay_arrival, max_stay_arrival, exact_stay_arrival, min_advance_res, max_advance_res].hash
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
