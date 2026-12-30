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
  # A Booking.com or Expedia rate plan.
  class RatePlan < ApiModelBase
    # Channel and channel id. The same value as `financials.ratePlan.id` on reservations.
    attr_accessor :id

    attr_accessor :channel

    # The id on the channel (Booking.com: the `rateId` of availability writes).
    attr_accessor :channel_rate_plan_id

    attr_accessor :name

    attr_accessor :type

    attr_accessor :active

    # Booking.com plans belong to the property and are sold on the rooms in `rooms`; Expedia plans belong to one room type.
    attr_accessor :scope

    # Booking.com Hotel ID / Expedia property id.
    attr_accessor :property_id

    attr_accessor :derived

    # Expedia, only on the answer to a derived-plan write that changed the discount: the other plans of the same kind on the room type, which Partner Central moved to the same discount.
    attr_accessor :also_changed

    # Expedia, only on the answer to a create of a `non_refundable` derived plan: the other plans Partner Central made with it (the non-refundable copy of the room type's package plan).
    attr_accessor :also_created

    # Expedia, only on the answer to a derived-plan create that Partner Central already held at that discount (a retried request): the existing plan is returned with `200` and nothing was written.
    attr_accessor :already_existed

    attr_accessor :cancellation_policy

    attr_accessor :meal_plan

    attr_accessor :rooms

    # Booking.com: the pricing type of the plan's room-rates; `mixed` when its rooms differ, null when it is sold on none. Change it with PATCH `pricingType`.
    attr_accessor :pricing_type

    # Expedia: how the property prices — `per_day` (one rate per night for the guests the plan includes) or `occupancy_based` (a rate per guest count: `occupancyPrices` on `PUT /v1/availability/{propertyId}`). Set per property in Partner Central. Null when Partner Central did not say.
    attr_accessor :pricing_model

    attr_accessor :occupancy_rules

    attr_accessor :pricing_type_change

    # The plan the listing calendar prices. It can't be deactivated, unlinked or made derived.
    attr_accessor :is_calendar_plan

    # `api`: created through the API. `channel`: made on the channel (Extranet, Partner Central) or the listing's own plan.
    attr_accessor :managed_by

    attr_accessor :warnings

    # Expedia only: the plan as Partner Central states it.
    attr_accessor :expedia

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'id' => :'id',
        :'channel' => :'channel',
        :'channel_rate_plan_id' => :'channelRatePlanId',
        :'name' => :'name',
        :'type' => :'type',
        :'active' => :'active',
        :'scope' => :'scope',
        :'property_id' => :'propertyId',
        :'derived' => :'derived',
        :'also_changed' => :'alsoChanged',
        :'also_created' => :'alsoCreated',
        :'already_existed' => :'alreadyExisted',
        :'cancellation_policy' => :'cancellationPolicy',
        :'meal_plan' => :'mealPlan',
        :'rooms' => :'rooms',
        :'pricing_type' => :'pricingType',
        :'pricing_model' => :'pricingModel',
        :'occupancy_rules' => :'occupancyRules',
        :'pricing_type_change' => :'pricingTypeChange',
        :'is_calendar_plan' => :'isCalendarPlan',
        :'managed_by' => :'managedBy',
        :'warnings' => :'warnings',
        :'expedia' => :'expedia'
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
        :'id' => :'String',
        :'channel' => :'String',
        :'channel_rate_plan_id' => :'String',
        :'name' => :'String',
        :'type' => :'String',
        :'active' => :'Boolean',
        :'scope' => :'String',
        :'property_id' => :'String',
        :'derived' => :'RatePlanDerived',
        :'also_changed' => :'Array<String>',
        :'also_created' => :'Array<String>',
        :'already_existed' => :'Boolean',
        :'cancellation_policy' => :'RatePlanCancellationPolicy',
        :'meal_plan' => :'String',
        :'rooms' => :'Array<RatePlanRoomsInner>',
        :'pricing_type' => :'String',
        :'pricing_model' => :'String',
        :'occupancy_rules' => :'RatePlanOccupancyRules',
        :'pricing_type_change' => :'RatePlanPricingTypeChange',
        :'is_calendar_plan' => :'Boolean',
        :'managed_by' => :'String',
        :'warnings' => :'Array<String>',
        :'expedia' => :'Hash<String, Object>'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'name',
        :'derived',
        :'cancellation_policy',
        :'meal_plan',
        :'pricing_type',
        :'pricing_model',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::RatePlan` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::RatePlan`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'id')
        self.id = attributes[:'id']
      end

      if attributes.key?(:'channel')
        self.channel = attributes[:'channel']
      end

      if attributes.key?(:'channel_rate_plan_id')
        self.channel_rate_plan_id = attributes[:'channel_rate_plan_id']
      end

      if attributes.key?(:'name')
        self.name = attributes[:'name']
      end

      if attributes.key?(:'type')
        self.type = attributes[:'type']
      end

      if attributes.key?(:'active')
        self.active = attributes[:'active']
      end

      if attributes.key?(:'scope')
        self.scope = attributes[:'scope']
      end

      if attributes.key?(:'property_id')
        self.property_id = attributes[:'property_id']
      end

      if attributes.key?(:'derived')
        self.derived = attributes[:'derived']
      end

      if attributes.key?(:'also_changed')
        if (value = attributes[:'also_changed']).is_a?(Array)
          self.also_changed = value
        end
      end

      if attributes.key?(:'also_created')
        if (value = attributes[:'also_created']).is_a?(Array)
          self.also_created = value
        end
      end

      if attributes.key?(:'already_existed')
        self.already_existed = attributes[:'already_existed']
      end

      if attributes.key?(:'cancellation_policy')
        self.cancellation_policy = attributes[:'cancellation_policy']
      end

      if attributes.key?(:'meal_plan')
        self.meal_plan = attributes[:'meal_plan']
      end

      if attributes.key?(:'rooms')
        if (value = attributes[:'rooms']).is_a?(Array)
          self.rooms = value
        end
      end

      if attributes.key?(:'pricing_type')
        self.pricing_type = attributes[:'pricing_type']
      end

      if attributes.key?(:'pricing_model')
        self.pricing_model = attributes[:'pricing_model']
      end

      if attributes.key?(:'occupancy_rules')
        self.occupancy_rules = attributes[:'occupancy_rules']
      end

      if attributes.key?(:'pricing_type_change')
        self.pricing_type_change = attributes[:'pricing_type_change']
      end

      if attributes.key?(:'is_calendar_plan')
        self.is_calendar_plan = attributes[:'is_calendar_plan']
      end

      if attributes.key?(:'managed_by')
        self.managed_by = attributes[:'managed_by']
      end

      if attributes.key?(:'warnings')
        if (value = attributes[:'warnings']).is_a?(Array)
          self.warnings = value
        end
      end

      if attributes.key?(:'expedia')
        if (value = attributes[:'expedia']).is_a?(Hash)
          self.expedia = value
        end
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
          id == o.id &&
          channel == o.channel &&
          channel_rate_plan_id == o.channel_rate_plan_id &&
          name == o.name &&
          type == o.type &&
          active == o.active &&
          scope == o.scope &&
          property_id == o.property_id &&
          derived == o.derived &&
          also_changed == o.also_changed &&
          also_created == o.also_created &&
          already_existed == o.already_existed &&
          cancellation_policy == o.cancellation_policy &&
          meal_plan == o.meal_plan &&
          rooms == o.rooms &&
          pricing_type == o.pricing_type &&
          pricing_model == o.pricing_model &&
          occupancy_rules == o.occupancy_rules &&
          pricing_type_change == o.pricing_type_change &&
          is_calendar_plan == o.is_calendar_plan &&
          managed_by == o.managed_by &&
          warnings == o.warnings &&
          expedia == o.expedia
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [id, channel, channel_rate_plan_id, name, type, active, scope, property_id, derived, also_changed, also_created, already_existed, cancellation_policy, meal_plan, rooms, pricing_type, pricing_model, occupancy_rules, pricing_type_change, is_calendar_plan, managed_by, warnings, expedia].hash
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
