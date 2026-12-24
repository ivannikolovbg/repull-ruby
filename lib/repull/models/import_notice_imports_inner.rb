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
  class ImportNoticeImportsInner < ApiModelBase
    # The import's id on `GET /v1/connections/{id}/imports` and in the `account.import.*` webhooks.
    attr_accessor :import_id

    # The `{id}` of `GET /v1/connections/{id}/imports`: `{provider}:{accountId}`.
    attr_accessor :connection

    attr_accessor :provider

    # Display name of the channel or PMS.
    attr_accessor :channel

    attr_accessor :account_id

    attr_accessor :trigger

    attr_accessor :started_at

    attr_accessor :last_activity_at

    # Stages not finished yet, e.g. `listings`, `reservations`, `conversations`, `reviews`, `payouts`.
    attr_accessor :still_importing

    attr_accessor :stages

    # Units done across all stages, 0–99. `null` while a stage does not know its size yet.
    attr_accessor :percent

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
        :'import_id' => :'importId',
        :'connection' => :'connection',
        :'provider' => :'provider',
        :'channel' => :'channel',
        :'account_id' => :'accountId',
        :'trigger' => :'trigger',
        :'started_at' => :'startedAt',
        :'last_activity_at' => :'lastActivityAt',
        :'still_importing' => :'stillImporting',
        :'stages' => :'stages',
        :'percent' => :'percent'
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
        :'import_id' => :'String',
        :'connection' => :'String',
        :'provider' => :'String',
        :'channel' => :'String',
        :'account_id' => :'String',
        :'trigger' => :'String',
        :'started_at' => :'Time',
        :'last_activity_at' => :'Time',
        :'still_importing' => :'Array<String>',
        :'stages' => :'Array<ImportNoticeImportsInnerStagesInner>',
        :'percent' => :'Integer'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'percent'
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ImportNoticeImportsInner` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ImportNoticeImportsInner`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'import_id')
        self.import_id = attributes[:'import_id']
      else
        self.import_id = nil
      end

      if attributes.key?(:'connection')
        self.connection = attributes[:'connection']
      else
        self.connection = nil
      end

      if attributes.key?(:'provider')
        self.provider = attributes[:'provider']
      else
        self.provider = nil
      end

      if attributes.key?(:'channel')
        self.channel = attributes[:'channel']
      else
        self.channel = nil
      end

      if attributes.key?(:'account_id')
        self.account_id = attributes[:'account_id']
      else
        self.account_id = nil
      end

      if attributes.key?(:'trigger')
        self.trigger = attributes[:'trigger']
      else
        self.trigger = nil
      end

      if attributes.key?(:'started_at')
        self.started_at = attributes[:'started_at']
      else
        self.started_at = nil
      end

      if attributes.key?(:'last_activity_at')
        self.last_activity_at = attributes[:'last_activity_at']
      else
        self.last_activity_at = nil
      end

      if attributes.key?(:'still_importing')
        if (value = attributes[:'still_importing']).is_a?(Array)
          self.still_importing = value
        end
      else
        self.still_importing = nil
      end

      if attributes.key?(:'stages')
        if (value = attributes[:'stages']).is_a?(Array)
          self.stages = value
        end
      else
        self.stages = nil
      end

      if attributes.key?(:'percent')
        self.percent = attributes[:'percent']
      else
        self.percent = nil
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @import_id.nil?
        invalid_properties.push('invalid value for "import_id", import_id cannot be nil.')
      end

      if @connection.nil?
        invalid_properties.push('invalid value for "connection", connection cannot be nil.')
      end

      if @provider.nil?
        invalid_properties.push('invalid value for "provider", provider cannot be nil.')
      end

      if @channel.nil?
        invalid_properties.push('invalid value for "channel", channel cannot be nil.')
      end

      if @account_id.nil?
        invalid_properties.push('invalid value for "account_id", account_id cannot be nil.')
      end

      if @trigger.nil?
        invalid_properties.push('invalid value for "trigger", trigger cannot be nil.')
      end

      if @started_at.nil?
        invalid_properties.push('invalid value for "started_at", started_at cannot be nil.')
      end

      if @last_activity_at.nil?
        invalid_properties.push('invalid value for "last_activity_at", last_activity_at cannot be nil.')
      end

      if @still_importing.nil?
        invalid_properties.push('invalid value for "still_importing", still_importing cannot be nil.')
      end

      if @stages.nil?
        invalid_properties.push('invalid value for "stages", stages cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @import_id.nil?
      return false if @connection.nil?
      return false if @provider.nil?
      return false if @channel.nil?
      return false if @account_id.nil?
      return false if @trigger.nil?
      trigger_validator = EnumAttributeValidator.new('String', ["connect", "mapping", "reconnect"])
      return false unless trigger_validator.valid?(@trigger)
      return false if @started_at.nil?
      return false if @last_activity_at.nil?
      return false if @still_importing.nil?
      return false if @stages.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] import_id Value to be assigned
    def import_id=(import_id)
      if import_id.nil?
        fail ArgumentError, 'import_id cannot be nil'
      end

      @import_id = import_id
    end

    # Custom attribute writer method with validation
    # @param [Object] connection Value to be assigned
    def connection=(connection)
      if connection.nil?
        fail ArgumentError, 'connection cannot be nil'
      end

      @connection = connection
    end

    # Custom attribute writer method with validation
    # @param [Object] provider Value to be assigned
    def provider=(provider)
      if provider.nil?
        fail ArgumentError, 'provider cannot be nil'
      end

      @provider = provider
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
    # @param [Object] account_id Value to be assigned
    def account_id=(account_id)
      if account_id.nil?
        fail ArgumentError, 'account_id cannot be nil'
      end

      @account_id = account_id
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] trigger Object to be assigned
    def trigger=(trigger)
      validator = EnumAttributeValidator.new('String', ["connect", "mapping", "reconnect"])
      unless validator.valid?(trigger)
        fail ArgumentError, "invalid value for \"trigger\", must be one of #{validator.allowable_values}."
      end
      @trigger = trigger
    end

    # Custom attribute writer method with validation
    # @param [Object] started_at Value to be assigned
    def started_at=(started_at)
      if started_at.nil?
        fail ArgumentError, 'started_at cannot be nil'
      end

      @started_at = started_at
    end

    # Custom attribute writer method with validation
    # @param [Object] last_activity_at Value to be assigned
    def last_activity_at=(last_activity_at)
      if last_activity_at.nil?
        fail ArgumentError, 'last_activity_at cannot be nil'
      end

      @last_activity_at = last_activity_at
    end

    # Custom attribute writer method with validation
    # @param [Object] still_importing Value to be assigned
    def still_importing=(still_importing)
      if still_importing.nil?
        fail ArgumentError, 'still_importing cannot be nil'
      end

      @still_importing = still_importing
    end

    # Custom attribute writer method with validation
    # @param [Object] stages Value to be assigned
    def stages=(stages)
      if stages.nil?
        fail ArgumentError, 'stages cannot be nil'
      end

      @stages = stages
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          import_id == o.import_id &&
          connection == o.connection &&
          provider == o.provider &&
          channel == o.channel &&
          account_id == o.account_id &&
          trigger == o.trigger &&
          started_at == o.started_at &&
          last_activity_at == o.last_activity_at &&
          still_importing == o.still_importing &&
          stages == o.stages &&
          percent == o.percent
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [import_id, connection, provider, channel, account_id, trigger, started_at, last_activity_at, still_importing, stages, percent].hash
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
