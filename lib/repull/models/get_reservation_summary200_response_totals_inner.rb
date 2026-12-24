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
  class GetReservationSummary200ResponseTotalsInner < ApiModelBase
    # Present when grouped by `month` (YYYY-MM).
    attr_accessor :month

    # Present when grouped by `listing`.
    attr_accessor :listing_id

    # Present when grouped by `listing`.
    attr_accessor :listing_name

    # Present when grouped by `channel`.
    attr_accessor :channel

    # Money is never added across currencies: a period with two currencies has one row per currency.
    attr_accessor :currency

    # Guest stays with at least one night counted (owner stays are in `ownerStays`).
    attr_accessor :reservations

    # Guest nights counted.
    attr_accessor :nights

    # What guests paid (`financials.totalPrice`). With `basis=stay`, a stay that crosses the window or a month edge brings only the share of its nights inside.
    attr_accessor :revenue

    # What the host receives (`financials.host.revenue`), for reservations where it is known.
    attr_accessor :payout

    # How many reservations `payout` covers.
    attr_accessor :reservations_with_payout

    # Accommodation per night (revenue per night when the accommodation subtotal is unknown).
    attr_accessor :average_nightly_rate

    attr_accessor :average_stay_nights

    # Days between booking and check-in.
    attr_accessor :average_lead_time_days

    # Guest nights / available nights, 0–1. Only with `basis=stay`, and not when grouped by `channel`. Blocked nights are not subtracted from availability.
    attr_accessor :occupancy

    # Active listings × days in the period (one listing per row when grouped by `listing`).
    attr_accessor :available_nights

    attr_accessor :cancelled

    attr_accessor :cancelled_revenue

    # Requests awaiting an answer; not in revenue or nights.
    attr_accessor :pending

    attr_accessor :owner_stays

    attr_accessor :owner_nights

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'month' => :'month',
        :'listing_id' => :'listingId',
        :'listing_name' => :'listingName',
        :'channel' => :'channel',
        :'currency' => :'currency',
        :'reservations' => :'reservations',
        :'nights' => :'nights',
        :'revenue' => :'revenue',
        :'payout' => :'payout',
        :'reservations_with_payout' => :'reservationsWithPayout',
        :'average_nightly_rate' => :'averageNightlyRate',
        :'average_stay_nights' => :'averageStayNights',
        :'average_lead_time_days' => :'averageLeadTimeDays',
        :'occupancy' => :'occupancy',
        :'available_nights' => :'availableNights',
        :'cancelled' => :'cancelled',
        :'cancelled_revenue' => :'cancelledRevenue',
        :'pending' => :'pending',
        :'owner_stays' => :'ownerStays',
        :'owner_nights' => :'ownerNights'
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
        :'month' => :'String',
        :'listing_id' => :'String',
        :'listing_name' => :'String',
        :'channel' => :'String',
        :'currency' => :'String',
        :'reservations' => :'Integer',
        :'nights' => :'Integer',
        :'revenue' => :'Float',
        :'payout' => :'Float',
        :'reservations_with_payout' => :'Integer',
        :'average_nightly_rate' => :'Float',
        :'average_stay_nights' => :'Float',
        :'average_lead_time_days' => :'Float',
        :'occupancy' => :'Float',
        :'available_nights' => :'Float',
        :'cancelled' => :'Integer',
        :'cancelled_revenue' => :'Float',
        :'pending' => :'Integer',
        :'owner_stays' => :'Integer',
        :'owner_nights' => :'Integer'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'listing_name',
        :'currency',
        :'average_nightly_rate',
        :'average_stay_nights',
        :'average_lead_time_days',
        :'occupancy',
        :'available_nights',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::GetReservationSummary200ResponseTotalsInner` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::GetReservationSummary200ResponseTotalsInner`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'month')
        self.month = attributes[:'month']
      end

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      end

      if attributes.key?(:'listing_name')
        self.listing_name = attributes[:'listing_name']
      end

      if attributes.key?(:'channel')
        self.channel = attributes[:'channel']
      end

      if attributes.key?(:'currency')
        self.currency = attributes[:'currency']
      else
        self.currency = nil
      end

      if attributes.key?(:'reservations')
        self.reservations = attributes[:'reservations']
      else
        self.reservations = nil
      end

      if attributes.key?(:'nights')
        self.nights = attributes[:'nights']
      else
        self.nights = nil
      end

      if attributes.key?(:'revenue')
        self.revenue = attributes[:'revenue']
      else
        self.revenue = nil
      end

      if attributes.key?(:'payout')
        self.payout = attributes[:'payout']
      else
        self.payout = nil
      end

      if attributes.key?(:'reservations_with_payout')
        self.reservations_with_payout = attributes[:'reservations_with_payout']
      end

      if attributes.key?(:'average_nightly_rate')
        self.average_nightly_rate = attributes[:'average_nightly_rate']
      end

      if attributes.key?(:'average_stay_nights')
        self.average_stay_nights = attributes[:'average_stay_nights']
      end

      if attributes.key?(:'average_lead_time_days')
        self.average_lead_time_days = attributes[:'average_lead_time_days']
      end

      if attributes.key?(:'occupancy')
        self.occupancy = attributes[:'occupancy']
      end

      if attributes.key?(:'available_nights')
        self.available_nights = attributes[:'available_nights']
      end

      if attributes.key?(:'cancelled')
        self.cancelled = attributes[:'cancelled']
      else
        self.cancelled = nil
      end

      if attributes.key?(:'cancelled_revenue')
        self.cancelled_revenue = attributes[:'cancelled_revenue']
      end

      if attributes.key?(:'pending')
        self.pending = attributes[:'pending']
      else
        self.pending = nil
      end

      if attributes.key?(:'owner_stays')
        self.owner_stays = attributes[:'owner_stays']
      else
        self.owner_stays = nil
      end

      if attributes.key?(:'owner_nights')
        self.owner_nights = attributes[:'owner_nights']
      else
        self.owner_nights = nil
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @reservations.nil?
        invalid_properties.push('invalid value for "reservations", reservations cannot be nil.')
      end

      if @nights.nil?
        invalid_properties.push('invalid value for "nights", nights cannot be nil.')
      end

      if @revenue.nil?
        invalid_properties.push('invalid value for "revenue", revenue cannot be nil.')
      end

      if @payout.nil?
        invalid_properties.push('invalid value for "payout", payout cannot be nil.')
      end

      if @cancelled.nil?
        invalid_properties.push('invalid value for "cancelled", cancelled cannot be nil.')
      end

      if @pending.nil?
        invalid_properties.push('invalid value for "pending", pending cannot be nil.')
      end

      if @owner_stays.nil?
        invalid_properties.push('invalid value for "owner_stays", owner_stays cannot be nil.')
      end

      if @owner_nights.nil?
        invalid_properties.push('invalid value for "owner_nights", owner_nights cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @reservations.nil?
      return false if @nights.nil?
      return false if @revenue.nil?
      return false if @payout.nil?
      return false if @cancelled.nil?
      return false if @pending.nil?
      return false if @owner_stays.nil?
      return false if @owner_nights.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] reservations Value to be assigned
    def reservations=(reservations)
      if reservations.nil?
        fail ArgumentError, 'reservations cannot be nil'
      end

      @reservations = reservations
    end

    # Custom attribute writer method with validation
    # @param [Object] nights Value to be assigned
    def nights=(nights)
      if nights.nil?
        fail ArgumentError, 'nights cannot be nil'
      end

      @nights = nights
    end

    # Custom attribute writer method with validation
    # @param [Object] revenue Value to be assigned
    def revenue=(revenue)
      if revenue.nil?
        fail ArgumentError, 'revenue cannot be nil'
      end

      @revenue = revenue
    end

    # Custom attribute writer method with validation
    # @param [Object] payout Value to be assigned
    def payout=(payout)
      if payout.nil?
        fail ArgumentError, 'payout cannot be nil'
      end

      @payout = payout
    end

    # Custom attribute writer method with validation
    # @param [Object] cancelled Value to be assigned
    def cancelled=(cancelled)
      if cancelled.nil?
        fail ArgumentError, 'cancelled cannot be nil'
      end

      @cancelled = cancelled
    end

    # Custom attribute writer method with validation
    # @param [Object] pending Value to be assigned
    def pending=(pending)
      if pending.nil?
        fail ArgumentError, 'pending cannot be nil'
      end

      @pending = pending
    end

    # Custom attribute writer method with validation
    # @param [Object] owner_stays Value to be assigned
    def owner_stays=(owner_stays)
      if owner_stays.nil?
        fail ArgumentError, 'owner_stays cannot be nil'
      end

      @owner_stays = owner_stays
    end

    # Custom attribute writer method with validation
    # @param [Object] owner_nights Value to be assigned
    def owner_nights=(owner_nights)
      if owner_nights.nil?
        fail ArgumentError, 'owner_nights cannot be nil'
      end

      @owner_nights = owner_nights
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          month == o.month &&
          listing_id == o.listing_id &&
          listing_name == o.listing_name &&
          channel == o.channel &&
          currency == o.currency &&
          reservations == o.reservations &&
          nights == o.nights &&
          revenue == o.revenue &&
          payout == o.payout &&
          reservations_with_payout == o.reservations_with_payout &&
          average_nightly_rate == o.average_nightly_rate &&
          average_stay_nights == o.average_stay_nights &&
          average_lead_time_days == o.average_lead_time_days &&
          occupancy == o.occupancy &&
          available_nights == o.available_nights &&
          cancelled == o.cancelled &&
          cancelled_revenue == o.cancelled_revenue &&
          pending == o.pending &&
          owner_stays == o.owner_stays &&
          owner_nights == o.owner_nights
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [month, listing_id, listing_name, channel, currency, reservations, nights, revenue, payout, reservations_with_payout, average_nightly_rate, average_stay_nights, average_lead_time_days, occupancy, available_nights, cancelled, cancelled_revenue, pending, owner_stays, owner_nights].hash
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
