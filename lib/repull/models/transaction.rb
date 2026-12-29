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
  # One row of the unified transactions & payments ledger: a payout (`isPayout: true`), a line it paid, a reservation charge / refund, an unpaid line or an Expedia invoice, on any channel. `platform` is normalized — `booking` is Booking.com however the account was connected (never `booking_extranet`). For a payout, `amount` is the net the host received, `grossAmount` the guest-paid gross (Booking.com), and `fees` the deductions (commission, payments service fee, processing fee). The channel's own fields are in `details`.
  class Transaction < ApiModelBase
    # Stable id of the transaction. Upsert on it. Airbnb rows: `c<workspace>:<the line's Airbnb ledger id>` (the ledger id alone is `details.airbnb.transactionId`); Expedia rows: `expedia:<property id>:payment:<id>` / `…:invoice:<number>`.
    attr_accessor :transaction_id

    # Normalized channel: `airbnb`, `booking` (Booking.com, however connected — never `booking_extranet`), `vrbo` or `expedia` (other sources, such as website payments, pass through as stored).
    attr_accessor :platform

    # Transaction type: `Payout`, `Reservation`, `Refund`, ….
    attr_accessor :type

    # `true` when this is money that reached the host (a payout).
    attr_accessor :is_payout

    # Normalized settlement status: `COMPLETED` (paid out), `RELEASED` (Airbnb released it and has not paid it out yet — the payout is held or accumulating toward the next one; it becomes `COMPLETED` under its payout), `UPCOMING` (not released / scheduled). The stored value passes through when it maps to none.
    attr_accessor :status

    # Transaction / payout date: `YYYY-MM-DD`, an ISO timestamp (Airbnb), or Booking.com's display form.
    attr_accessor :date

    attr_accessor :currency

    # Net amount; for a payout, what the host received.
    attr_accessor :amount

    # Guest-paid gross (payouts).
    attr_accessor :gross_amount

    attr_accessor :fees

    attr_accessor :payout

    attr_accessor :confirmation_code

    # The Repull reservation id, when the reservation is in the workspace. A string, like every id in API responses.
    attr_accessor :reservation_id

    # The Repull listing id. A string, like every id in API responses. The channel's own listing id is in `details` (e.g. `details.airbnb.airbnbListingId`).
    attr_accessor :listing_id

    # Deprecated: always `false`. Rows on listings inactive in Repull (not billed) are never served, so no row is on one. Activate the listings to see their rows.
    attr_accessor :on_inactive_listing

    # Deprecated: always `null`. Rows on inactive listings are no longer summed into one row.
    attr_accessor :collapsed_line_count

    attr_accessor :synced_at

    # The connected account this row belongs to — the same block as on reservations and webhooks (Airbnb: the host; Booking.com: the hotel's account; Vrbo: the sign-in; Expedia: the Partner Central login, `hotelId` the property). Filter on it with `?account=`. Null when it cannot be resolved.
    attr_accessor :account

    # The channel's own fields (always on `GET /v1/transactions`; not on the deprecated per-channel endpoints).
    attr_accessor :details

    attr_accessor :booking_payments_api

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'transaction_id' => :'transactionId',
        :'platform' => :'platform',
        :'type' => :'type',
        :'is_payout' => :'isPayout',
        :'status' => :'status',
        :'date' => :'date',
        :'currency' => :'currency',
        :'amount' => :'amount',
        :'gross_amount' => :'grossAmount',
        :'fees' => :'fees',
        :'payout' => :'payout',
        :'confirmation_code' => :'confirmationCode',
        :'reservation_id' => :'reservationId',
        :'listing_id' => :'listingId',
        :'on_inactive_listing' => :'onInactiveListing',
        :'collapsed_line_count' => :'collapsedLineCount',
        :'synced_at' => :'syncedAt',
        :'account' => :'account',
        :'details' => :'details',
        :'booking_payments_api' => :'bookingPaymentsApi'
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
        :'transaction_id' => :'String',
        :'platform' => :'String',
        :'type' => :'String',
        :'is_payout' => :'Boolean',
        :'status' => :'String',
        :'date' => :'String',
        :'currency' => :'String',
        :'amount' => :'Float',
        :'gross_amount' => :'Float',
        :'fees' => :'TransactionFees',
        :'payout' => :'TransactionPayout',
        :'confirmation_code' => :'String',
        :'reservation_id' => :'String',
        :'listing_id' => :'String',
        :'on_inactive_listing' => :'Boolean',
        :'collapsed_line_count' => :'Integer',
        :'synced_at' => :'Time',
        :'account' => :'RecordAccount',
        :'details' => :'TransactionDetails',
        :'booking_payments_api' => :'TransactionBookingPaymentsApi'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'transaction_id',
        :'platform',
        :'type',
        :'status',
        :'date',
        :'currency',
        :'amount',
        :'gross_amount',
        :'confirmation_code',
        :'reservation_id',
        :'listing_id',
        :'collapsed_line_count',
        :'synced_at',
        :'account',
        :'booking_payments_api'
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::Transaction` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::Transaction`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'transaction_id')
        self.transaction_id = attributes[:'transaction_id']
      else
        self.transaction_id = nil
      end

      if attributes.key?(:'platform')
        self.platform = attributes[:'platform']
      else
        self.platform = nil
      end

      if attributes.key?(:'type')
        self.type = attributes[:'type']
      end

      if attributes.key?(:'is_payout')
        self.is_payout = attributes[:'is_payout']
      else
        self.is_payout = nil
      end

      if attributes.key?(:'status')
        self.status = attributes[:'status']
      end

      if attributes.key?(:'date')
        self.date = attributes[:'date']
      end

      if attributes.key?(:'currency')
        self.currency = attributes[:'currency']
      end

      if attributes.key?(:'amount')
        self.amount = attributes[:'amount']
      end

      if attributes.key?(:'gross_amount')
        self.gross_amount = attributes[:'gross_amount']
      end

      if attributes.key?(:'fees')
        self.fees = attributes[:'fees']
      else
        self.fees = nil
      end

      if attributes.key?(:'payout')
        self.payout = attributes[:'payout']
      else
        self.payout = nil
      end

      if attributes.key?(:'confirmation_code')
        self.confirmation_code = attributes[:'confirmation_code']
      end

      if attributes.key?(:'reservation_id')
        self.reservation_id = attributes[:'reservation_id']
      end

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      end

      if attributes.key?(:'on_inactive_listing')
        self.on_inactive_listing = attributes[:'on_inactive_listing']
      end

      if attributes.key?(:'collapsed_line_count')
        self.collapsed_line_count = attributes[:'collapsed_line_count']
      end

      if attributes.key?(:'synced_at')
        self.synced_at = attributes[:'synced_at']
      end

      if attributes.key?(:'account')
        self.account = attributes[:'account']
      end

      if attributes.key?(:'details')
        self.details = attributes[:'details']
      end

      if attributes.key?(:'booking_payments_api')
        self.booking_payments_api = attributes[:'booking_payments_api']
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @is_payout.nil?
        invalid_properties.push('invalid value for "is_payout", is_payout cannot be nil.')
      end

      if @fees.nil?
        invalid_properties.push('invalid value for "fees", fees cannot be nil.')
      end

      if @payout.nil?
        invalid_properties.push('invalid value for "payout", payout cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @is_payout.nil?
      return false if @fees.nil?
      return false if @payout.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] is_payout Value to be assigned
    def is_payout=(is_payout)
      if is_payout.nil?
        fail ArgumentError, 'is_payout cannot be nil'
      end

      @is_payout = is_payout
    end

    # Custom attribute writer method with validation
    # @param [Object] fees Value to be assigned
    def fees=(fees)
      if fees.nil?
        fail ArgumentError, 'fees cannot be nil'
      end

      @fees = fees
    end

    # Custom attribute writer method with validation
    # @param [Object] payout Value to be assigned
    def payout=(payout)
      if payout.nil?
        fail ArgumentError, 'payout cannot be nil'
      end

      @payout = payout
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          transaction_id == o.transaction_id &&
          platform == o.platform &&
          type == o.type &&
          is_payout == o.is_payout &&
          status == o.status &&
          date == o.date &&
          currency == o.currency &&
          amount == o.amount &&
          gross_amount == o.gross_amount &&
          fees == o.fees &&
          payout == o.payout &&
          confirmation_code == o.confirmation_code &&
          reservation_id == o.reservation_id &&
          listing_id == o.listing_id &&
          on_inactive_listing == o.on_inactive_listing &&
          collapsed_line_count == o.collapsed_line_count &&
          synced_at == o.synced_at &&
          account == o.account &&
          details == o.details &&
          booking_payments_api == o.booking_payments_api
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [transaction_id, platform, type, is_payout, status, date, currency, amount, gross_amount, fees, payout, confirmation_code, reservation_id, listing_id, on_inactive_listing, collapsed_line_count, synced_at, account, details, booking_payments_api].hash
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
