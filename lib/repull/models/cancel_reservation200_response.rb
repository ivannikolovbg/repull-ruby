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
  class CancelReservation200Response < ApiModelBase
    attr_accessor :id

    attr_accessor :confirmation_code

    attr_accessor :listing_id

    # `cancelled`, or — on a host cancellation on Airbnb (`cancelledIn: \"airbnb\"`) — `cancellation_requested`: Airbnb took it and the reservation reads `cancelled` once Airbnb's notification lands.
    attr_accessor :status

    # With `cancelledIn: \"airbnb\"`: the channel accepted the cancellation.
    attr_accessor :channel_cancelled

    attr_accessor :check_in

    attr_accessor :check_out

    attr_accessor :updated_at

    # Present and true when the reservation was already cancelled.
    attr_accessor :already_cancelled

    # `repull`: cancelled in Repull (a direct, website or owner booking, or a channel booking with `scope: \"repull\"`). `airbnb`: cancelled on Airbnb as the host (`reasonCode`); the reservation reads `cancelled` once Airbnb's notification lands. Absent when it was cancelled in a PMS (`pms`).
    attr_accessor :cancelled_in

    # With `cancelledIn: \"airbnb\"`, and on a dry run that sent one: the reason sent to Airbnb.
    attr_accessor :reason_code

    # With `cancelledIn: \"airbnb\"`: the status Airbnb gave in its answer (e.g. `cancelled_by_host`), or null when it gave none.
    attr_accessor :channel_status

    # Present (true) on a dry run: nothing was changed. The fields below then describe what would happen; `status`, `listingId`, `checkIn`, `checkOut` and `updatedAt` are absent.
    attr_accessor :dry_run

    # Dry run: where it would be cancelled; null when it would be refused (`refusal`) or is already cancelled.
    attr_accessor :would_cancel_in

    attr_accessor :refusal

    # Dry run: the reservation's channel (`airbnb`, `booking`, `vrbo`, `direct`, …).
    attr_accessor :channel

    # Dry run: the booking's cancellation policy as the channel stated it.
    attr_accessor :cancellation_policy

    attr_accessor :payout_at_stake

    # Dry run: always null. Airbnb does not preview the host cancellation penalty.
    attr_accessor :host_penalty

    # Dry run: what the preview means, in words.
    attr_accessor :note

    attr_accessor :channel_booking

    attr_accessor :pms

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
        :'id' => :'id',
        :'confirmation_code' => :'confirmationCode',
        :'listing_id' => :'listingId',
        :'status' => :'status',
        :'channel_cancelled' => :'channelCancelled',
        :'check_in' => :'checkIn',
        :'check_out' => :'checkOut',
        :'updated_at' => :'updatedAt',
        :'already_cancelled' => :'alreadyCancelled',
        :'cancelled_in' => :'cancelledIn',
        :'reason_code' => :'reasonCode',
        :'channel_status' => :'channelStatus',
        :'dry_run' => :'dryRun',
        :'would_cancel_in' => :'wouldCancelIn',
        :'refusal' => :'refusal',
        :'channel' => :'channel',
        :'cancellation_policy' => :'cancellationPolicy',
        :'payout_at_stake' => :'payoutAtStake',
        :'host_penalty' => :'hostPenalty',
        :'note' => :'note',
        :'channel_booking' => :'channelBooking',
        :'pms' => :'pms'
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
        :'confirmation_code' => :'String',
        :'listing_id' => :'String',
        :'status' => :'String',
        :'channel_cancelled' => :'Boolean',
        :'check_in' => :'Date',
        :'check_out' => :'Date',
        :'updated_at' => :'String',
        :'already_cancelled' => :'Boolean',
        :'cancelled_in' => :'String',
        :'reason_code' => :'String',
        :'channel_status' => :'String',
        :'dry_run' => :'Boolean',
        :'would_cancel_in' => :'String',
        :'refusal' => :'CancelReservation200ResponseRefusal',
        :'channel' => :'String',
        :'cancellation_policy' => :'String',
        :'payout_at_stake' => :'CancelReservation200ResponsePayoutAtStake',
        :'host_penalty' => :'Object',
        :'note' => :'String',
        :'channel_booking' => :'CancelReservation200ResponseChannelBooking',
        :'pms' => :'ReservationPmsOutcome'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'confirmation_code',
        :'listing_id',
        :'check_in',
        :'check_out',
        :'updated_at',
        :'channel_status',
        :'would_cancel_in',
        :'refusal',
        :'channel',
        :'cancellation_policy',
        :'host_penalty',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::CancelReservation200Response` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::CancelReservation200Response`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'id')
        self.id = attributes[:'id']
      end

      if attributes.key?(:'confirmation_code')
        self.confirmation_code = attributes[:'confirmation_code']
      end

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      end

      if attributes.key?(:'status')
        self.status = attributes[:'status']
      end

      if attributes.key?(:'channel_cancelled')
        self.channel_cancelled = attributes[:'channel_cancelled']
      end

      if attributes.key?(:'check_in')
        self.check_in = attributes[:'check_in']
      end

      if attributes.key?(:'check_out')
        self.check_out = attributes[:'check_out']
      end

      if attributes.key?(:'updated_at')
        self.updated_at = attributes[:'updated_at']
      end

      if attributes.key?(:'already_cancelled')
        self.already_cancelled = attributes[:'already_cancelled']
      end

      if attributes.key?(:'cancelled_in')
        self.cancelled_in = attributes[:'cancelled_in']
      end

      if attributes.key?(:'reason_code')
        self.reason_code = attributes[:'reason_code']
      end

      if attributes.key?(:'channel_status')
        self.channel_status = attributes[:'channel_status']
      end

      if attributes.key?(:'dry_run')
        self.dry_run = attributes[:'dry_run']
      end

      if attributes.key?(:'would_cancel_in')
        self.would_cancel_in = attributes[:'would_cancel_in']
      end

      if attributes.key?(:'refusal')
        self.refusal = attributes[:'refusal']
      end

      if attributes.key?(:'channel')
        self.channel = attributes[:'channel']
      end

      if attributes.key?(:'cancellation_policy')
        self.cancellation_policy = attributes[:'cancellation_policy']
      end

      if attributes.key?(:'payout_at_stake')
        self.payout_at_stake = attributes[:'payout_at_stake']
      end

      if attributes.key?(:'host_penalty')
        self.host_penalty = attributes[:'host_penalty']
      end

      if attributes.key?(:'note')
        self.note = attributes[:'note']
      end

      if attributes.key?(:'channel_booking')
        self.channel_booking = attributes[:'channel_booking']
      end

      if attributes.key?(:'pms')
        self.pms = attributes[:'pms']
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
      status_validator = EnumAttributeValidator.new('String', ["cancelled", "cancellation_requested"])
      return false unless status_validator.valid?(@status)
      cancelled_in_validator = EnumAttributeValidator.new('String', ["repull", "airbnb"])
      return false unless cancelled_in_validator.valid?(@cancelled_in)
      reason_code_validator = EnumAttributeValidator.new('String', ["calendar_conflict", "maintenance_issue", "unable_to_host", "other"])
      return false unless reason_code_validator.valid?(@reason_code)
      would_cancel_in_validator = EnumAttributeValidator.new('String', ["airbnb", "pms", "repull"])
      return false unless would_cancel_in_validator.valid?(@would_cancel_in)
      true
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] status Object to be assigned
    def status=(status)
      validator = EnumAttributeValidator.new('String', ["cancelled", "cancellation_requested"])
      unless validator.valid?(status)
        fail ArgumentError, "invalid value for \"status\", must be one of #{validator.allowable_values}."
      end
      @status = status
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] cancelled_in Object to be assigned
    def cancelled_in=(cancelled_in)
      validator = EnumAttributeValidator.new('String', ["repull", "airbnb"])
      unless validator.valid?(cancelled_in)
        fail ArgumentError, "invalid value for \"cancelled_in\", must be one of #{validator.allowable_values}."
      end
      @cancelled_in = cancelled_in
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] reason_code Object to be assigned
    def reason_code=(reason_code)
      validator = EnumAttributeValidator.new('String', ["calendar_conflict", "maintenance_issue", "unable_to_host", "other"])
      unless validator.valid?(reason_code)
        fail ArgumentError, "invalid value for \"reason_code\", must be one of #{validator.allowable_values}."
      end
      @reason_code = reason_code
    end

    # Custom attribute writer method checking allowed values (enum).
    # @param [Object] would_cancel_in Object to be assigned
    def would_cancel_in=(would_cancel_in)
      validator = EnumAttributeValidator.new('String', ["airbnb", "pms", "repull"])
      unless validator.valid?(would_cancel_in)
        fail ArgumentError, "invalid value for \"would_cancel_in\", must be one of #{validator.allowable_values}."
      end
      @would_cancel_in = would_cancel_in
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          id == o.id &&
          confirmation_code == o.confirmation_code &&
          listing_id == o.listing_id &&
          status == o.status &&
          channel_cancelled == o.channel_cancelled &&
          check_in == o.check_in &&
          check_out == o.check_out &&
          updated_at == o.updated_at &&
          already_cancelled == o.already_cancelled &&
          cancelled_in == o.cancelled_in &&
          reason_code == o.reason_code &&
          channel_status == o.channel_status &&
          dry_run == o.dry_run &&
          would_cancel_in == o.would_cancel_in &&
          refusal == o.refusal &&
          channel == o.channel &&
          cancellation_policy == o.cancellation_policy &&
          payout_at_stake == o.payout_at_stake &&
          host_penalty == o.host_penalty &&
          note == o.note &&
          channel_booking == o.channel_booking &&
          pms == o.pms
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [id, confirmation_code, listing_id, status, channel_cancelled, check_in, check_out, updated_at, already_cancelled, cancelled_in, reason_code, channel_status, dry_run, would_cancel_in, refusal, channel, cancellation_policy, payout_at_stake, host_penalty, note, channel_booking, pms].hash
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
