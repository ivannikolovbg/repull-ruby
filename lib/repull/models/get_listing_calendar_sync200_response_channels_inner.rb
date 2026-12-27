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
  class GetListingCalendarSync200ResponseChannelsInner < ApiModelBase
    attr_accessor :channel

    # The listing's id on the channel.
    attr_accessor :platform_id

    # Calendar pushes to this channel are on.
    attr_accessor :sync_enabled

    # `in_sync` — no future night has a problem; `problems` — see `problems`; `off` — calendar sync is off for this channel; `never_synced` — Airbnb only: this listing's calendar was never imported from Airbnb (for example, it was connected while unlisted on Airbnb), so Repull holds only the nights written since and `lastSyncAt` is null. Activating the listing, or `POST /v1/connections/{id}/imports` with `scope: \"listings\"`, imports the missing nights.
    attr_accessor :status

    # Why the channel is `off` when the host did not switch it off. `calendar_managed_elsewhere` (Vrbo): Vrbo says another tool (such as a PMS) manages the account's calendar. For a connected PMS (Guesty, Hostaway, …), Repull sends it no calendar changes: `pms_write_policy_off` — every calendar switch of the connection's write policy is off (turn them on with `PATCH /v1/connect/{provider}/write-policy`); `pms_calendar_write_unsupported` — the PMS's API takes no calendar changes; `pms_link_inactive` — the listing is inactive (archived or unlisted) in the PMS. Absent when the host turned sync off.
    attr_accessor :off_reason

    # Explains `offReason` and how to turn calendar sync back on.
    attr_accessor :docs_url

    # When a push last wrote to this listing's calendar.
    attr_accessor :last_sync_at

    attr_accessor :nights_with_problems

    attr_accessor :problems

    attr_accessor :queue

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
        :'channel' => :'channel',
        :'platform_id' => :'platformId',
        :'sync_enabled' => :'syncEnabled',
        :'status' => :'status',
        :'off_reason' => :'offReason',
        :'docs_url' => :'docsUrl',
        :'last_sync_at' => :'lastSyncAt',
        :'nights_with_problems' => :'nightsWithProblems',
        :'problems' => :'problems',
        :'queue' => :'queue'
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
        :'channel' => :'String',
        :'platform_id' => :'String',
        :'sync_enabled' => :'Boolean',
        :'status' => :'String',
        :'off_reason' => :'String',
        :'docs_url' => :'String',
        :'last_sync_at' => :'Time',
        :'nights_with_problems' => :'Integer',
        :'problems' => :'Array<GetListingCalendarSync200ResponseChannelsInnerProblemsInner>',
        :'queue' => :'GetListingCalendarSync200ResponseChannelsInnerQueue'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'platform_id',
        :'last_sync_at',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::GetListingCalendarSync200ResponseChannelsInner` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::GetListingCalendarSync200ResponseChannelsInner`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'channel')
        self.channel = attributes[:'channel']
      else
        self.channel = nil
      end

      if attributes.key?(:'platform_id')
        self.platform_id = attributes[:'platform_id']
      else
        self.platform_id = nil
      end

      if attributes.key?(:'sync_enabled')
        self.sync_enabled = attributes[:'sync_enabled']
      else
        self.sync_enabled = nil
      end

      if attributes.key?(:'status')
        self.status = attributes[:'status']
      else
        self.status = nil
      end

      if attributes.key?(:'off_reason')
        self.off_reason = attributes[:'off_reason']
      end

      if attributes.key?(:'docs_url')
        self.docs_url = attributes[:'docs_url']
      end

      if attributes.key?(:'last_sync_at')
        self.last_sync_at = attributes[:'last_sync_at']
      else
        self.last_sync_at = nil
      end

      if attributes.key?(:'nights_with_problems')
        self.nights_with_problems = attributes[:'nights_with_problems']
      else
        self.nights_with_problems = nil
      end

      if attributes.key?(:'problems')
        if (value = attributes[:'problems']).is_a?(Array)
          self.problems = value
        end
      else
        self.problems = nil
      end

      if attributes.key?(:'queue')
        self.queue = attributes[:'queue']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @channel.nil?
        invalid_properties.push('invalid value for "channel", channel cannot be nil.')
      end

      if @sync_enabled.nil?
        invalid_properties.push('invalid value for "sync_enabled", sync_enabled cannot be nil.')
      end

      if @status.nil?
        invalid_properties.push('invalid value for "status", status cannot be nil.')
      end

      if @nights_with_problems.nil?
        invalid_properties.push('invalid value for "nights_with_problems", nights_with_problems cannot be nil.')
      end

      if @problems.nil?
        invalid_properties.push('invalid value for "problems", problems cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @channel.nil?
      return false if @sync_enabled.nil?
      return false if @status.nil?
      status_validator = EnumAttributeValidator.new('String', ["in_sync", "problems", "off", "never_synced"])
      return false unless status_validator.valid?(@status)
      off_reason_validator = EnumAttributeValidator.new('String', ["calendar_managed_elsewhere", "pms_write_policy_off", "pms_calendar_write_unsupported", "pms_link_inactive"])
      return false unless off_reason_validator.valid?(@off_reason)
      return false if @nights_with_problems.nil?
      return false if @problems.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] channel Value to be assigned
    def channel=(channel)
      if channel.nil?
        fail ArgumentError, 'channel cannot be nil'
      end

      @channel = channel
    end

    # Custom attribute writer method with validation
    # @param [Object] sync_enabled Value to be assigned
    def sync_enabled=(sync_enabled)
      if sync_enabled.nil?
        fail ArgumentError, 'sync_enabled cannot be nil'
      end

      @sync_enabled = sync_enabled
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] status Object to be assigned
    def status=(status)
      validator = EnumAttributeValidator.new('String', ["in_sync", "problems", "off", "never_synced"])
      unless validator.valid?(status)
        fail ArgumentError, "invalid value for \"status\", must be one of #{validator.allowable_values}."
      end
      @status = status
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] off_reason Object to be assigned
    def off_reason=(off_reason)
      validator = EnumAttributeValidator.new('String', ["calendar_managed_elsewhere", "pms_write_policy_off", "pms_calendar_write_unsupported", "pms_link_inactive"])
      unless validator.valid?(off_reason)
        fail ArgumentError, "invalid value for \"off_reason\", must be one of #{validator.allowable_values}."
      end
      @off_reason = off_reason
    end

    # Custom attribute writer method with validation
    # @param [Object] nights_with_problems Value to be assigned
    def nights_with_problems=(nights_with_problems)
      if nights_with_problems.nil?
        fail ArgumentError, 'nights_with_problems cannot be nil'
      end

      @nights_with_problems = nights_with_problems
    end

    # Custom attribute writer method with validation
    # @param [Object] problems Value to be assigned
    def problems=(problems)
      if problems.nil?
        fail ArgumentError, 'problems cannot be nil'
      end

      @problems = problems
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          channel == o.channel &&
          platform_id == o.platform_id &&
          sync_enabled == o.sync_enabled &&
          status == o.status &&
          off_reason == o.off_reason &&
          docs_url == o.docs_url &&
          last_sync_at == o.last_sync_at &&
          nights_with_problems == o.nights_with_problems &&
          problems == o.problems &&
          queue == o.queue
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [channel, platform_id, sync_enabled, status, off_reason, docs_url, last_sync_at, nights_with_problems, problems, queue].hash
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
