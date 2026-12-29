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
  # An Airbnb reservation alteration request (date change, guest-count change, price change, or a move to another listing), mirrored locally in `reservation_alterations`. Fields prefixed `original*` describe the reservation as it stands today; `new*` fields describe the proposed change. Compare them to render a diff and decide whether to accept (`POST .../{id}/accept`) or decline (`POST .../{id}/decline`) — or, for one you proposed yourself, to withdraw it (`POST .../{id}/cancel`).
  class AirbnbAlteration < ApiModelBase
    # Internal Repull mirror-row id (not the Airbnb alteration id — use `alterationId` for the `{id}` path param on the get / accept / decline routes).
    attr_accessor :id

    # Airbnb alteration id. This is the `{id}` you pass to `GET/POST /v1/channels/airbnb/alterations/{id}` and the accept / decline sub-routes.
    attr_accessor :alteration_id

    # Repull reservation id the alteration belongs to.
    attr_accessor :reservation_id

    # Which connected Airbnb account this row belongs to — the Airbnb host id, as a string (they exceed 2^53). The same value `?account_id=` accepts and `GET /v1/connect/airbnb` returns as `accounts[].externalAccountId`.
    attr_accessor :account_id

    # Display name of that connected Airbnb account.
    attr_accessor :account_name

    # Always `airbnb` on this surface.
    attr_accessor :platform

    # Alteration lifecycle status — e.g. `pending` (awaiting a decision), `accepted`, `declined`, `canceled`.
    attr_accessor :status

    # Who proposed the alteration — e.g. `host` or `guest`.
    attr_accessor :initiator

    # Free-text reason supplied with the alteration request.
    attr_accessor :reason

    # Additional notes attached to the alteration.
    attr_accessor :notes

    # Check-in on the reservation BEFORE the proposed change.
    attr_accessor :original_check_in

    # Check-out on the reservation BEFORE the proposed change.
    attr_accessor :original_check_out

    # Guest count BEFORE the proposed change.
    attr_accessor :original_guest_count

    # Total price (decimal string) BEFORE the proposed change.
    attr_accessor :original_total_price

    # Proposed new check-in.
    attr_accessor :new_check_in

    # Proposed new check-out.
    attr_accessor :new_check_out

    # Proposed new guest count.
    attr_accessor :new_guest_count

    # Proposed new total price (decimal string).
    attr_accessor :new_total_price

    # Your payout on the reservation as it stands, in the listing's currency — from Airbnb's pricing snapshot of the booking (the highest version). Set on a pending alteration; `null` when Airbnb's snapshots do not state it.
    attr_accessor :original_host_payout

    # Your payout if you accept, in the listing's currency — from Airbnb's pricing snapshot of this alteration (an ALTERATION snapshot without a version: not applied yet). Set while the alteration is pending; `null` once Airbnb has settled it, or when Airbnb states none. Compare it with `originalHostPayout` before accepting.
    attr_accessor :new_host_payout

    # Repull listing id the alteration moves the reservation to — a **listing transfer**. `null` when the alteration does not change the listing, which is the usual case. Compare it with the reservation's current `listingId` to render the move. Like every id on this API it is a string.
    attr_accessor :new_listing_id

    # The same transfer target as Airbnb spells it (the Airbnb listing id). Present alongside `newListingId`; it is also the only one of the two that is set when the destination listing has not been imported into this workspace.
    attr_accessor :new_airbnb_listing_id

    # When the alteration was first mirrored locally.
    attr_accessor :created_at

    # When the alteration mirror row was last updated.
    attr_accessor :updated_at

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'id' => :'id',
        :'alteration_id' => :'alterationId',
        :'reservation_id' => :'reservationId',
        :'account_id' => :'accountId',
        :'account_name' => :'accountName',
        :'platform' => :'platform',
        :'status' => :'status',
        :'initiator' => :'initiator',
        :'reason' => :'reason',
        :'notes' => :'notes',
        :'original_check_in' => :'originalCheckIn',
        :'original_check_out' => :'originalCheckOut',
        :'original_guest_count' => :'originalGuestCount',
        :'original_total_price' => :'originalTotalPrice',
        :'new_check_in' => :'newCheckIn',
        :'new_check_out' => :'newCheckOut',
        :'new_guest_count' => :'newGuestCount',
        :'new_total_price' => :'newTotalPrice',
        :'original_host_payout' => :'originalHostPayout',
        :'new_host_payout' => :'newHostPayout',
        :'new_listing_id' => :'newListingId',
        :'new_airbnb_listing_id' => :'newAirbnbListingId',
        :'created_at' => :'createdAt',
        :'updated_at' => :'updatedAt'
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
        :'alteration_id' => :'String',
        :'reservation_id' => :'String',
        :'account_id' => :'String',
        :'account_name' => :'String',
        :'platform' => :'String',
        :'status' => :'String',
        :'initiator' => :'String',
        :'reason' => :'String',
        :'notes' => :'String',
        :'original_check_in' => :'Time',
        :'original_check_out' => :'Time',
        :'original_guest_count' => :'Integer',
        :'original_total_price' => :'String',
        :'new_check_in' => :'Time',
        :'new_check_out' => :'Time',
        :'new_guest_count' => :'Integer',
        :'new_total_price' => :'String',
        :'original_host_payout' => :'Float',
        :'new_host_payout' => :'Float',
        :'new_listing_id' => :'String',
        :'new_airbnb_listing_id' => :'String',
        :'created_at' => :'Time',
        :'updated_at' => :'Time'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'alteration_id',
        :'reservation_id',
        :'account_id',
        :'account_name',
        :'status',
        :'initiator',
        :'reason',
        :'notes',
        :'original_check_in',
        :'original_check_out',
        :'original_guest_count',
        :'original_total_price',
        :'new_check_in',
        :'new_check_out',
        :'new_guest_count',
        :'new_total_price',
        :'original_host_payout',
        :'new_host_payout',
        :'new_listing_id',
        :'new_airbnb_listing_id',
        :'created_at',
        :'updated_at'
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::AirbnbAlteration` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::AirbnbAlteration`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'id')
        self.id = attributes[:'id']
      end

      if attributes.key?(:'alteration_id')
        self.alteration_id = attributes[:'alteration_id']
      end

      if attributes.key?(:'reservation_id')
        self.reservation_id = attributes[:'reservation_id']
      end

      if attributes.key?(:'account_id')
        self.account_id = attributes[:'account_id']
      end

      if attributes.key?(:'account_name')
        self.account_name = attributes[:'account_name']
      end

      if attributes.key?(:'platform')
        self.platform = attributes[:'platform']
      end

      if attributes.key?(:'status')
        self.status = attributes[:'status']
      end

      if attributes.key?(:'initiator')
        self.initiator = attributes[:'initiator']
      end

      if attributes.key?(:'reason')
        self.reason = attributes[:'reason']
      end

      if attributes.key?(:'notes')
        self.notes = attributes[:'notes']
      end

      if attributes.key?(:'original_check_in')
        self.original_check_in = attributes[:'original_check_in']
      end

      if attributes.key?(:'original_check_out')
        self.original_check_out = attributes[:'original_check_out']
      end

      if attributes.key?(:'original_guest_count')
        self.original_guest_count = attributes[:'original_guest_count']
      end

      if attributes.key?(:'original_total_price')
        self.original_total_price = attributes[:'original_total_price']
      end

      if attributes.key?(:'new_check_in')
        self.new_check_in = attributes[:'new_check_in']
      end

      if attributes.key?(:'new_check_out')
        self.new_check_out = attributes[:'new_check_out']
      end

      if attributes.key?(:'new_guest_count')
        self.new_guest_count = attributes[:'new_guest_count']
      end

      if attributes.key?(:'new_total_price')
        self.new_total_price = attributes[:'new_total_price']
      end

      if attributes.key?(:'original_host_payout')
        self.original_host_payout = attributes[:'original_host_payout']
      end

      if attributes.key?(:'new_host_payout')
        self.new_host_payout = attributes[:'new_host_payout']
      end

      if attributes.key?(:'new_listing_id')
        self.new_listing_id = attributes[:'new_listing_id']
      end

      if attributes.key?(:'new_airbnb_listing_id')
        self.new_airbnb_listing_id = attributes[:'new_airbnb_listing_id']
      end

      if attributes.key?(:'created_at')
        self.created_at = attributes[:'created_at']
      end

      if attributes.key?(:'updated_at')
        self.updated_at = attributes[:'updated_at']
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
          alteration_id == o.alteration_id &&
          reservation_id == o.reservation_id &&
          account_id == o.account_id &&
          account_name == o.account_name &&
          platform == o.platform &&
          status == o.status &&
          initiator == o.initiator &&
          reason == o.reason &&
          notes == o.notes &&
          original_check_in == o.original_check_in &&
          original_check_out == o.original_check_out &&
          original_guest_count == o.original_guest_count &&
          original_total_price == o.original_total_price &&
          new_check_in == o.new_check_in &&
          new_check_out == o.new_check_out &&
          new_guest_count == o.new_guest_count &&
          new_total_price == o.new_total_price &&
          original_host_payout == o.original_host_payout &&
          new_host_payout == o.new_host_payout &&
          new_listing_id == o.new_listing_id &&
          new_airbnb_listing_id == o.new_airbnb_listing_id &&
          created_at == o.created_at &&
          updated_at == o.updated_at
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [id, alteration_id, reservation_id, account_id, account_name, platform, status, initiator, reason, notes, original_check_in, original_check_out, original_guest_count, original_total_price, new_check_in, new_check_out, new_guest_count, new_total_price, original_host_payout, new_host_payout, new_listing_id, new_airbnb_listing_id, created_at, updated_at].hash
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
