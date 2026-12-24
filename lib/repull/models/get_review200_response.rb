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
  class GetReview200Response < ApiModelBase
    # The connected account this review belongs to. List endpoint.
    attr_accessor :account

    # Internal Repull review id — pass back to `/v1/reviews/{id}`.
    attr_accessor :id

    # ID in the source channel (Airbnb review id, Booking review id, etc.). Pass as `review_id` to the provider reply endpoint.
    attr_accessor :external_id

    attr_accessor :platform

    # The PMS this review was read from (`guesty`, `hostaway`, `hospitable`, …) when it came through one — `platform` is still the channel the guest wrote it on, and `reservationId` / `reservationConfirmationCode` point at the stay. A review that also arrives from a directly connected channel is returned once, as the channel's copy (`pms: null`). A reply (`POST /v1/reviews/{id}/reply`) goes through this PMS; `GET /v1/connect/{provider}` → `capabilities.pms.reviews.reply` says whether it can. `null` for a review from a directly connected channel.
    attr_accessor :pms

    # Internal Repull listing id the review is attached to.
    attr_accessor :listing_id

    # The source channel's own listing/property id for this review (Booking.com hotel/property id, Airbnb listing id, …). To post a host reply on any channel and connection type, use `POST /v1/reviews/{id}/reply`; this id is what the raw `POST /v1/channels/booking/reviews` takes as `property_id` (official Booking.com connection only). `null` when the source listing id has not been mirrored yet.
    attr_accessor :provider_property_id

    attr_accessor :reservation_id

    # Channel-side confirmation code for the reservation being reviewed.
    attr_accessor :reservation_confirmation_code

    attr_accessor :guest_id

    attr_accessor :guest_name

    # Who wrote the review — `guest` (about the host/property) or `host` (about the guest).
    attr_accessor :reviewer_role

    # Overall rating on the platform's scale (typically 1..5). May be `null` for review types that lack a numeric overall score.
    attr_accessor :rating

    attr_accessor :categories

    # Public-facing review text shown on the listing page.
    attr_accessor :public_review

    # Private feedback the reviewer sent only to the host.
    attr_accessor :private_feedback

    # Did the reviewer recommend the reviewee? Used for guest-side reviews.
    attr_accessor :is_reviewee_recommended

    attr_accessor :response

    # Booking.com: where the reply in `response` stands in Booking.com's moderation — `pending` (sent, awaiting Booking.com's approval; guests do not see it yet), `published` (approved, shown on Booking.com) or `rejected` (Booking.com rejected it; send the edited text with `POST /v1/reviews/{id}/reply`). Booking.com gives no reason per rejected reply. Kept current by the review sync. `null` when there is no reply, or on channels that publish replies without moderation.
    attr_accessor :reply_status

    # When Booking.com recorded `replyStatus`: the approval time for `published`, the time the reply was sent for `pending` and `rejected`. `null` when `replyStatus` is.
    attr_accessor :reply_status_at

    attr_accessor :submitted_at

    attr_accessor :updated_at

    # When the review window closes (Airbnb has a 14-day window after checkout).
    attr_accessor :expires_at

    attr_accessor :hidden

    # Detected language (ISO 639-1) of the review body.
    attr_accessor :language

    attr_accessor :import_notice

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'account' => :'account',
        :'id' => :'id',
        :'external_id' => :'externalId',
        :'platform' => :'platform',
        :'pms' => :'pms',
        :'listing_id' => :'listingId',
        :'provider_property_id' => :'providerPropertyId',
        :'reservation_id' => :'reservationId',
        :'reservation_confirmation_code' => :'reservationConfirmationCode',
        :'guest_id' => :'guestId',
        :'guest_name' => :'guestName',
        :'reviewer_role' => :'reviewerRole',
        :'rating' => :'rating',
        :'categories' => :'categories',
        :'public_review' => :'publicReview',
        :'private_feedback' => :'privateFeedback',
        :'is_reviewee_recommended' => :'isRevieweeRecommended',
        :'response' => :'response',
        :'reply_status' => :'replyStatus',
        :'reply_status_at' => :'replyStatusAt',
        :'submitted_at' => :'submittedAt',
        :'updated_at' => :'updatedAt',
        :'expires_at' => :'expiresAt',
        :'hidden' => :'hidden',
        :'language' => :'language',
        :'import_notice' => :'importNotice'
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
        :'account' => :'RecordAccount',
        :'id' => :'String',
        :'external_id' => :'String',
        :'platform' => :'String',
        :'pms' => :'String',
        :'listing_id' => :'String',
        :'provider_property_id' => :'String',
        :'reservation_id' => :'String',
        :'reservation_confirmation_code' => :'String',
        :'guest_id' => :'String',
        :'guest_name' => :'String',
        :'reviewer_role' => :'String',
        :'rating' => :'Float',
        :'categories' => :'Array<ReviewCategory>',
        :'public_review' => :'String',
        :'private_feedback' => :'String',
        :'is_reviewee_recommended' => :'Boolean',
        :'response' => :'ReviewResponse',
        :'reply_status' => :'String',
        :'reply_status_at' => :'Time',
        :'submitted_at' => :'Time',
        :'updated_at' => :'Time',
        :'expires_at' => :'Time',
        :'hidden' => :'Boolean',
        :'language' => :'String',
        :'import_notice' => :'ImportNotice'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'account',
        :'platform',
        :'pms',
        :'listing_id',
        :'provider_property_id',
        :'reservation_id',
        :'reservation_confirmation_code',
        :'guest_id',
        :'guest_name',
        :'rating',
        :'public_review',
        :'private_feedback',
        :'is_reviewee_recommended',
        :'response',
        :'reply_status',
        :'reply_status_at',
        :'submitted_at',
        :'updated_at',
        :'expires_at',
        :'language',
      ])
    end

    # List of class defined in allOf (OpenAPI v3)
    def self.openapi_all_of
      [
      :'Review'
      ]
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::GetReview200Response` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::GetReview200Response`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'account')
        self.account = attributes[:'account']
      end

      if attributes.key?(:'id')
        self.id = attributes[:'id']
      end

      if attributes.key?(:'external_id')
        self.external_id = attributes[:'external_id']
      end

      if attributes.key?(:'platform')
        self.platform = attributes[:'platform']
      end

      if attributes.key?(:'pms')
        self.pms = attributes[:'pms']
      end

      if attributes.key?(:'listing_id')
        self.listing_id = attributes[:'listing_id']
      end

      if attributes.key?(:'provider_property_id')
        self.provider_property_id = attributes[:'provider_property_id']
      end

      if attributes.key?(:'reservation_id')
        self.reservation_id = attributes[:'reservation_id']
      end

      if attributes.key?(:'reservation_confirmation_code')
        self.reservation_confirmation_code = attributes[:'reservation_confirmation_code']
      end

      if attributes.key?(:'guest_id')
        self.guest_id = attributes[:'guest_id']
      end

      if attributes.key?(:'guest_name')
        self.guest_name = attributes[:'guest_name']
      end

      if attributes.key?(:'reviewer_role')
        self.reviewer_role = attributes[:'reviewer_role']
      end

      if attributes.key?(:'rating')
        self.rating = attributes[:'rating']
      end

      if attributes.key?(:'categories')
        if (value = attributes[:'categories']).is_a?(Array)
          self.categories = value
        end
      end

      if attributes.key?(:'public_review')
        self.public_review = attributes[:'public_review']
      end

      if attributes.key?(:'private_feedback')
        self.private_feedback = attributes[:'private_feedback']
      end

      if attributes.key?(:'is_reviewee_recommended')
        self.is_reviewee_recommended = attributes[:'is_reviewee_recommended']
      end

      if attributes.key?(:'response')
        self.response = attributes[:'response']
      end

      if attributes.key?(:'reply_status')
        self.reply_status = attributes[:'reply_status']
      end

      if attributes.key?(:'reply_status_at')
        self.reply_status_at = attributes[:'reply_status_at']
      end

      if attributes.key?(:'submitted_at')
        self.submitted_at = attributes[:'submitted_at']
      end

      if attributes.key?(:'updated_at')
        self.updated_at = attributes[:'updated_at']
      end

      if attributes.key?(:'expires_at')
        self.expires_at = attributes[:'expires_at']
      end

      if attributes.key?(:'hidden')
        self.hidden = attributes[:'hidden']
      end

      if attributes.key?(:'language')
        self.language = attributes[:'language']
      end

      if attributes.key?(:'import_notice')
        self.import_notice = attributes[:'import_notice']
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
          account == o.account &&
          id == o.id &&
          external_id == o.external_id &&
          platform == o.platform &&
          pms == o.pms &&
          listing_id == o.listing_id &&
          provider_property_id == o.provider_property_id &&
          reservation_id == o.reservation_id &&
          reservation_confirmation_code == o.reservation_confirmation_code &&
          guest_id == o.guest_id &&
          guest_name == o.guest_name &&
          reviewer_role == o.reviewer_role &&
          rating == o.rating &&
          categories == o.categories &&
          public_review == o.public_review &&
          private_feedback == o.private_feedback &&
          is_reviewee_recommended == o.is_reviewee_recommended &&
          response == o.response &&
          reply_status == o.reply_status &&
          reply_status_at == o.reply_status_at &&
          submitted_at == o.submitted_at &&
          updated_at == o.updated_at &&
          expires_at == o.expires_at &&
          hidden == o.hidden &&
          language == o.language &&
          import_notice == o.import_notice
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [account, id, external_id, platform, pms, listing_id, provider_property_id, reservation_id, reservation_confirmation_code, guest_id, guest_name, reviewer_role, rating, categories, public_review, private_feedback, is_reviewee_recommended, response, reply_status, reply_status_at, submitted_at, updated_at, expires_at, hidden, language, import_notice].hash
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
