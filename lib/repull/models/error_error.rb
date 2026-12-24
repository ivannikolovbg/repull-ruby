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
  class ErrorError < ApiModelBase
    # Stable machine-parseable error identifier. Match on this for retry logic. Codes are namespaced and never change meaning.
    attr_accessor :code

    # Human-readable cause. Echoes the offending value when relevant.
    attr_accessor :message

    # Exact recovery steps. Surface this verbatim in your UI / agent reasoning trace — it is written to be actionable without further reading.
    attr_accessor :fix

    # Canonical write-up for this error code. URL pattern: `https://repull.dev/docs/errors/{code}`.
    attr_accessor :docs_url

    # Opaque per-request id. Mirrors the `x-request-id` response header. Capture it before retrying so logs can be correlated.
    attr_accessor :request_id

    # Body field, query param, or path segment the error is about. Present when the error is parameter-specific.
    attr_accessor :field

    # Echo of the offending value (truncated to 200 chars). Useful for debugging — helps callers see what the server actually parsed.
    attr_accessor :value_received

    # Allowed values when the error is enum-related (e.g. unknown `provider`, unknown `status`).
    attr_accessor :valid_values

    # Sorted list of every query param this endpoint accepts. Present on `code: \"unknown_params\"` (HTTP 422) so SDK consumers can self-correct without reading docs.
    attr_accessor :valid_params

    # The endpoint path that produced the error. Present on `code: \"unknown_params\"` so consumers can match validation failures to the operation they invoked.
    attr_accessor :endpoint

    # Suggestion for typos and near-matches. Present when the server can guess the intent.
    attr_accessor :did_you_mean

    # The `code` THIS response used to carry, for callers whose branch still matches the old string. A migration aid with a deprecation window — **`code` is canonical, always match on that.**  Present only where an endpoint's classification actually changed, never as a permanent synonym, and it disappears from a response as soon as the canonical code and the old one agree.  The live case: the reviews, messaging, check-in-guide, alteration-answer and Airbnb-pull endpoints used to report EVERY Airbnb failure as `500 airbnb_error`, including refusals Airbnb will repeat forever. They now classify the same way every other Airbnb write does — an Airbnb 4xx is `422 airbnb_rejected` (fix the request), 5xx and timeouts stay `502 airbnb_error` (retry with backoff), and a dead grant is `403 connection_reauth_required`. Those responses carry `previous_code: \"airbnb_error\"`. **Removed in v2** — migrate your branches to `code` before then.
    attr_accessor :previous_code

    # Every inactive listing the request involved. Present on `code: \"listing_inactive\"` (HTTP 403) — activate these ids and retry.
    attr_accessor :listing_ids

    # The same inactive listings with their names, so you can show the user which ones to activate. Present on `code: \"listing_inactive\"` (HTTP 403). `name` is null only when the request did not resolve it.
    attr_accessor :listings

    # The single Repull listing the error is about. Present on `code: \"listing_not_api_connected\"` (HTTP 403).
    attr_accessor :listing_id

    # Airbnb's own id for that listing, so the host can find it in Airbnb. Present on `code: \"listing_not_api_connected\"` (HTTP 403).
    attr_accessor :airbnb_listing_id

    # The listing's current Airbnb API sync category — why the write was refused. Present on `code: \"listing_not_api_connected\"` (HTTP 403).
    attr_accessor :sync_category

    # Seconds the client should wait before retrying. Mirrors the `Retry-After` HTTP header. Present on rate-limit responses and on transient upstream failures that are safe to retry.
    attr_accessor :retry_after

    attr_accessor :upstream

    # The plan the request was counted against. Present on quota refusals (`rate_limit_exceeded`, `daily_limit_exceeded`, `credits_exhausted`) and on `billing_required`.
    attr_accessor :tier

    # Which limit refused the request: `monthly` (the plan's request quota), `daily` (the daily loop guard), the daily AI quota, or `per_api_key` (the per-minute limiter: wait `Retry-After`, nothing else).
    attr_accessor :scope

    # The limit that was reached. Present on quota refusals.
    attr_accessor :limit

    # How much of `limit` is used. Present on quota refusals.
    attr_accessor :used

    # When the refused quota resets. Present on quota refusals.
    attr_accessor :resets_at

    # Your monthly spend cap in USD. Present on `spend_cap_reached`.
    attr_accessor :spend_cap_usd

    # Spent this month on requests beyond your plan's quota, in USD. Present on `spend_cap_reached`.
    attr_accessor :spent_usd

    # Where to pay for the plan: the payment link set for your account, or the dashboard billing page. Present on `billing_required` (HTTP 402).
    attr_accessor :billing_url

    # This month's requests extrapolated to the whole month — the usage `upgrade` was sized for. Present with `upgrade`.
    attr_accessor :projected_monthly_requests

    attr_accessor :upgrade

    attr_accessor :credits

    attr_accessor :support

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'code' => :'code',
        :'message' => :'message',
        :'fix' => :'fix',
        :'docs_url' => :'docs_url',
        :'request_id' => :'request_id',
        :'field' => :'field',
        :'value_received' => :'value_received',
        :'valid_values' => :'valid_values',
        :'valid_params' => :'validParams',
        :'endpoint' => :'endpoint',
        :'did_you_mean' => :'did_you_mean',
        :'previous_code' => :'previous_code',
        :'listing_ids' => :'listing_ids',
        :'listings' => :'listings',
        :'listing_id' => :'listing_id',
        :'airbnb_listing_id' => :'airbnb_listing_id',
        :'sync_category' => :'sync_category',
        :'retry_after' => :'retry_after',
        :'upstream' => :'upstream',
        :'tier' => :'tier',
        :'scope' => :'scope',
        :'limit' => :'limit',
        :'used' => :'used',
        :'resets_at' => :'resets_at',
        :'spend_cap_usd' => :'spend_cap_usd',
        :'spent_usd' => :'spent_usd',
        :'billing_url' => :'billing_url',
        :'projected_monthly_requests' => :'projected_monthly_requests',
        :'upgrade' => :'upgrade',
        :'credits' => :'credits',
        :'support' => :'support'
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
        :'code' => :'String',
        :'message' => :'String',
        :'fix' => :'String',
        :'docs_url' => :'String',
        :'request_id' => :'String',
        :'field' => :'String',
        :'value_received' => :'Object',
        :'valid_values' => :'Array<String>',
        :'valid_params' => :'Array<String>',
        :'endpoint' => :'String',
        :'did_you_mean' => :'String',
        :'previous_code' => :'String',
        :'listing_ids' => :'Array<String>',
        :'listings' => :'Array<ErrorErrorListingsInner>',
        :'listing_id' => :'String',
        :'airbnb_listing_id' => :'String',
        :'sync_category' => :'String',
        :'retry_after' => :'Integer',
        :'upstream' => :'ErrorErrorUpstream',
        :'tier' => :'String',
        :'scope' => :'String',
        :'limit' => :'Integer',
        :'used' => :'Integer',
        :'resets_at' => :'Time',
        :'spend_cap_usd' => :'Float',
        :'spent_usd' => :'Float',
        :'billing_url' => :'String',
        :'projected_monthly_requests' => :'Integer',
        :'upgrade' => :'ErrorErrorUpgrade',
        :'credits' => :'ErrorErrorCredits',
        :'support' => :'ErrorErrorSupport'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'value_received',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ErrorError` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ErrorError`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'code')
        self.code = attributes[:'code']
      else
        self.code = nil
      end

      if attributes.key?(:'message')
        self.message = attributes[:'message']
      else
        self.message = nil
      end

      if attributes.key?(:'fix')
        self.fix = attributes[:'fix']
      else
        self.fix = nil
      end

      if attributes.key?(:'docs_url')
        self.docs_url = attributes[:'docs_url']
      else
        self.docs_url = nil
      end

      if attributes.key?(:'request_id')
        self.request_id = attributes[:'request_id']
      else
        self.request_id = nil
      end

      if attributes.key?(:'field')
        self.field = attributes[:'field']
      end

      if attributes.key?(:'value_received')
        self.value_received = attributes[:'value_received']
      end

      if attributes.key?(:'valid_values')
        if (value = attributes[:'valid_values']).is_a?(Array)
          self.valid_values = value
        end
      end

      if attributes.key?(:'valid_params')
        if (value = attributes[:'valid_params']).is_a?(Array)
          self.valid_params = value
        end
      end

      if attributes.key?(:'endpoint')
        self.endpoint = attributes[:'endpoint']
      end

      if attributes.key?(:'did_you_mean')
        self.did_you_mean = attributes[:'did_you_mean']
      end

      if attributes.key?(:'previous_code')
        self.previous_code = attributes[:'previous_code']
      end

      if attributes.key?(:'listing_ids')
        if (value = attributes[:'listing_ids']).is_a?(Array)
          self.listing_ids = value
        end
      end

      if attributes.key?(:'listings')
        if (value = attributes[:'listings']).is_a?(Array)
          self.listings = value
        end
      end

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      end

      if attributes.key?(:'airbnb_listing_id')
        self.airbnb_listing_id = attributes[:'airbnb_listing_id']
      end

      if attributes.key?(:'sync_category')
        self.sync_category = attributes[:'sync_category']
      end

      if attributes.key?(:'retry_after')
        self.retry_after = attributes[:'retry_after']
      end

      if attributes.key?(:'upstream')
        self.upstream = attributes[:'upstream']
      end

      if attributes.key?(:'tier')
        self.tier = attributes[:'tier']
      end

      if attributes.key?(:'scope')
        self.scope = attributes[:'scope']
      end

      if attributes.key?(:'limit')
        self.limit = attributes[:'limit']
      end

      if attributes.key?(:'used')
        self.used = attributes[:'used']
      end

      if attributes.key?(:'resets_at')
        self.resets_at = attributes[:'resets_at']
      end

      if attributes.key?(:'spend_cap_usd')
        self.spend_cap_usd = attributes[:'spend_cap_usd']
      end

      if attributes.key?(:'spent_usd')
        self.spent_usd = attributes[:'spent_usd']
      end

      if attributes.key?(:'billing_url')
        self.billing_url = attributes[:'billing_url']
      end

      if attributes.key?(:'projected_monthly_requests')
        self.projected_monthly_requests = attributes[:'projected_monthly_requests']
      end

      if attributes.key?(:'upgrade')
        self.upgrade = attributes[:'upgrade']
      end

      if attributes.key?(:'credits')
        self.credits = attributes[:'credits']
      end

      if attributes.key?(:'support')
        self.support = attributes[:'support']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @code.nil?
        invalid_properties.push('invalid value for "code", code cannot be nil.')
      end

      if @message.nil?
        invalid_properties.push('invalid value for "message", message cannot be nil.')
      end

      if @fix.nil?
        invalid_properties.push('invalid value for "fix", fix cannot be nil.')
      end

      if @docs_url.nil?
        invalid_properties.push('invalid value for "docs_url", docs_url cannot be nil.')
      end

      if @request_id.nil?
        invalid_properties.push('invalid value for "request_id", request_id cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @code.nil?
      return false if @message.nil?
      return false if @fix.nil?
      return false if @docs_url.nil?
      return false if @request_id.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] code Value to be assigned
    def code=(code)
      if code.nil?
        fail ArgumentError, 'code cannot be nil'
      end

      @code = code
    end

    # Custom attribute writer method with validation
    # @param [Object] message Value to be assigned
    def message=(message)
      if message.nil?
        fail ArgumentError, 'message cannot be nil'
      end

      @message = message
    end

    # Custom attribute writer method with validation
    # @param [Object] fix Value to be assigned
    def fix=(fix)
      if fix.nil?
        fail ArgumentError, 'fix cannot be nil'
      end

      @fix = fix
    end

    # Custom attribute writer method with validation
    # @param [Object] docs_url Value to be assigned
    def docs_url=(docs_url)
      if docs_url.nil?
        fail ArgumentError, 'docs_url cannot be nil'
      end

      @docs_url = docs_url
    end

    # Custom attribute writer method with validation
    # @param [Object] request_id Value to be assigned
    def request_id=(request_id)
      if request_id.nil?
        fail ArgumentError, 'request_id cannot be nil'
      end

      @request_id = request_id
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          code == o.code &&
          message == o.message &&
          fix == o.fix &&
          docs_url == o.docs_url &&
          request_id == o.request_id &&
          field == o.field &&
          value_received == o.value_received &&
          valid_values == o.valid_values &&
          valid_params == o.valid_params &&
          endpoint == o.endpoint &&
          did_you_mean == o.did_you_mean &&
          previous_code == o.previous_code &&
          listing_ids == o.listing_ids &&
          listings == o.listings &&
          listing_id == o.listing_id &&
          airbnb_listing_id == o.airbnb_listing_id &&
          sync_category == o.sync_category &&
          retry_after == o.retry_after &&
          upstream == o.upstream &&
          tier == o.tier &&
          scope == o.scope &&
          limit == o.limit &&
          used == o.used &&
          resets_at == o.resets_at &&
          spend_cap_usd == o.spend_cap_usd &&
          spent_usd == o.spent_usd &&
          billing_url == o.billing_url &&
          projected_monthly_requests == o.projected_monthly_requests &&
          upgrade == o.upgrade &&
          credits == o.credits &&
          support == o.support
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [code, message, fix, docs_url, request_id, field, value_received, valid_values, valid_params, endpoint, did_you_mean, previous_code, listing_ids, listings, listing_id, airbnb_listing_id, sync_category, retry_after, upstream, tier, scope, limit, used, resets_at, spend_cap_usd, spent_usd, billing_url, projected_monthly_requests, upgrade, credits, support].hash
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
