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
  # What the reservation actions can do on this reservation right now, so an app shows the right actions instead of learning from a `422` or `409`. Only on `GET /v1/reservations/{id}` (not on list rows or webhooks). The flags are booleans; for the actions a channel only takes inside a time window, `windows` carries that window under the same name, so an app can say when an action opens or closes. The channel still decides: a refusal comes back as `422 channel_rejected` with its reason.  Booking.com reports need the official Booking.com connection (not an Extranet login). Booking.com's windows, in the property's time zone: no-show from 00:00 on the check-in date until 48 hours after the check-out date; invalid card from the booking until 00:00 on the check-in date; stay change from 00:00 on the check-in date; guest misconduct from the check-in date until 7 days after the check-out date. Expedia: no-show from 00:00 on the check-in date.
  class ReservationActionCapabilities < ApiModelBase
    # `POST /v1/reservations/{id}/accept` would accept it: a pending booking request (`pendingReason: host_approval`) that has not lapsed, on Airbnb, Vrbo, Booking.com (official connection) or a PMS that answers requests.
    attr_accessor :can_accept

    # `POST /v1/reservations/{id}/decline` would decline it (the same requests as `canAccept`).
    attr_accessor :can_decline

    # `POST /v1/reservations/{id}/cancel` cancels it where it lives: a direct, website or owner booking, or one made in a PMS whose API cancels, that has not checked out. A channel booking reads `false` — cancel it on the channel, or in Repull only with `scope: \"repull\"`.
    attr_accessor :can_cancel

    # `POST /v1/reservations/{id}/no-show` would report a no-show now: a confirmed Booking.com (official connection) or Expedia booking inside `windows.canReportNoShow`, not already reported.
    attr_accessor :can_report_no_show

    # `POST /v1/reservations/{id}/invalid-card` would report the card invalid now: a confirmed Booking.com booking (official connection) inside `windows.canReportInvalidCard`, not already reported. Cancelling for the invalid card (`cancel: true`) is decided by Booking.com, usually after the guest did not give a new card.
    attr_accessor :can_report_invalid_card

    # `PATCH /v1/reservations/{id}` with `checkOut` and/or `total` would change the stay on Booking.com now: a confirmed Booking.com booking (official connection) from its check-in date. Booking.com refuses it for properties on Booking.com payments, which Repull cannot see — that refusal comes back as `422 channel_rejected`.
    attr_accessor :can_change_stay

    # `POST /v1/reservations/{id}/guest-misconduct` would report misconduct now: a Booking.com booking (official connection) inside `windows.canReportMisconduct`, not already reported.
    attr_accessor :can_report_misconduct

    attr_accessor :windows

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'can_accept' => :'canAccept',
        :'can_decline' => :'canDecline',
        :'can_cancel' => :'canCancel',
        :'can_report_no_show' => :'canReportNoShow',
        :'can_report_invalid_card' => :'canReportInvalidCard',
        :'can_change_stay' => :'canChangeStay',
        :'can_report_misconduct' => :'canReportMisconduct',
        :'windows' => :'windows'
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
        :'can_accept' => :'Boolean',
        :'can_decline' => :'Boolean',
        :'can_cancel' => :'Boolean',
        :'can_report_no_show' => :'Boolean',
        :'can_report_invalid_card' => :'Boolean',
        :'can_change_stay' => :'Boolean',
        :'can_report_misconduct' => :'Boolean',
        :'windows' => :'ReservationActionCapabilitiesWindows'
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
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ReservationActionCapabilities` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ReservationActionCapabilities`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'can_accept')
        self.can_accept = attributes[:'can_accept']
      else
        self.can_accept = nil
      end

      if attributes.key?(:'can_decline')
        self.can_decline = attributes[:'can_decline']
      else
        self.can_decline = nil
      end

      if attributes.key?(:'can_cancel')
        self.can_cancel = attributes[:'can_cancel']
      else
        self.can_cancel = nil
      end

      if attributes.key?(:'can_report_no_show')
        self.can_report_no_show = attributes[:'can_report_no_show']
      else
        self.can_report_no_show = nil
      end

      if attributes.key?(:'can_report_invalid_card')
        self.can_report_invalid_card = attributes[:'can_report_invalid_card']
      else
        self.can_report_invalid_card = nil
      end

      if attributes.key?(:'can_change_stay')
        self.can_change_stay = attributes[:'can_change_stay']
      else
        self.can_change_stay = nil
      end

      if attributes.key?(:'can_report_misconduct')
        self.can_report_misconduct = attributes[:'can_report_misconduct']
      else
        self.can_report_misconduct = nil
      end

      if attributes.key?(:'windows')
        self.windows = attributes[:'windows']
      else
        self.windows = nil
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @can_accept.nil?
        invalid_properties.push('invalid value for "can_accept", can_accept cannot be nil.')
      end

      if @can_decline.nil?
        invalid_properties.push('invalid value for "can_decline", can_decline cannot be nil.')
      end

      if @can_cancel.nil?
        invalid_properties.push('invalid value for "can_cancel", can_cancel cannot be nil.')
      end

      if @can_report_no_show.nil?
        invalid_properties.push('invalid value for "can_report_no_show", can_report_no_show cannot be nil.')
      end

      if @can_report_invalid_card.nil?
        invalid_properties.push('invalid value for "can_report_invalid_card", can_report_invalid_card cannot be nil.')
      end

      if @can_change_stay.nil?
        invalid_properties.push('invalid value for "can_change_stay", can_change_stay cannot be nil.')
      end

      if @can_report_misconduct.nil?
        invalid_properties.push('invalid value for "can_report_misconduct", can_report_misconduct cannot be nil.')
      end

      if @windows.nil?
        invalid_properties.push('invalid value for "windows", windows cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @can_accept.nil?
      return false if @can_decline.nil?
      return false if @can_cancel.nil?
      return false if @can_report_no_show.nil?
      return false if @can_report_invalid_card.nil?
      return false if @can_change_stay.nil?
      return false if @can_report_misconduct.nil?
      return false if @windows.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] can_accept Value to be assigned
    def can_accept=(can_accept)
      if can_accept.nil?
        fail ArgumentError, 'can_accept cannot be nil'
      end

      @can_accept = can_accept
    end

    # Custom attribute writer method with validation
    # @param [Object] can_decline Value to be assigned
    def can_decline=(can_decline)
      if can_decline.nil?
        fail ArgumentError, 'can_decline cannot be nil'
      end

      @can_decline = can_decline
    end

    # Custom attribute writer method with validation
    # @param [Object] can_cancel Value to be assigned
    def can_cancel=(can_cancel)
      if can_cancel.nil?
        fail ArgumentError, 'can_cancel cannot be nil'
      end

      @can_cancel = can_cancel
    end

    # Custom attribute writer method with validation
    # @param [Object] can_report_no_show Value to be assigned
    def can_report_no_show=(can_report_no_show)
      if can_report_no_show.nil?
        fail ArgumentError, 'can_report_no_show cannot be nil'
      end

      @can_report_no_show = can_report_no_show
    end

    # Custom attribute writer method with validation
    # @param [Object] can_report_invalid_card Value to be assigned
    def can_report_invalid_card=(can_report_invalid_card)
      if can_report_invalid_card.nil?
        fail ArgumentError, 'can_report_invalid_card cannot be nil'
      end

      @can_report_invalid_card = can_report_invalid_card
    end

    # Custom attribute writer method with validation
    # @param [Object] can_change_stay Value to be assigned
    def can_change_stay=(can_change_stay)
      if can_change_stay.nil?
        fail ArgumentError, 'can_change_stay cannot be nil'
      end

      @can_change_stay = can_change_stay
    end

    # Custom attribute writer method with validation
    # @param [Object] can_report_misconduct Value to be assigned
    def can_report_misconduct=(can_report_misconduct)
      if can_report_misconduct.nil?
        fail ArgumentError, 'can_report_misconduct cannot be nil'
      end

      @can_report_misconduct = can_report_misconduct
    end

    # Custom attribute writer method with validation
    # @param [Object] windows Value to be assigned
    def windows=(windows)
      if windows.nil?
        fail ArgumentError, 'windows cannot be nil'
      end

      @windows = windows
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          can_accept == o.can_accept &&
          can_decline == o.can_decline &&
          can_cancel == o.can_cancel &&
          can_report_no_show == o.can_report_no_show &&
          can_report_invalid_card == o.can_report_invalid_card &&
          can_change_stay == o.can_change_stay &&
          can_report_misconduct == o.can_report_misconduct &&
          windows == o.windows
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [can_accept, can_decline, can_cancel, can_report_no_show, can_report_invalid_card, can_change_stay, can_report_misconduct, windows].hash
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
