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
  # What the publish did to the channel's photos. Present only when the publish pushed photos.  The channel is brought in line with the listing's own photos (`PUT /v1/listings/{id}/content`): new photos are uploaded, photos the listing no longer has are deleted, and the listing's order is applied with its cover first (the cover is the listing's thumbnail, else its first photo).  **Deletion rule:** only photos Repull put on the channel, or matched to one of the listing's photos in a publish, are ever deleted. A photo the host added directly on the channel and that matches no listing photo is never deleted — it stays, after the listing's photos (`keptChannelPhotos`). Nothing is deleted when the listing has no photos, or when an upload of the same publish failed.
  class PublishPhotoSync < ApiModelBase
    # Listing photos uploaded in this publish.
    attr_accessor :uploaded

    # Photos already on the channel whose room (Airbnb), tags (Booking.com) or caption (Airbnb) were changed in place to follow the listing — not uploaded again. A photo's room or tags a channel cannot take are listed in the publish result's `warnings`.
    attr_accessor :updated

    # Channel photo ids deleted because the listing no longer has them.
    attr_accessor :deleted

    # True when the channel's photo order was changed to follow the listing's.
    attr_accessor :reordered

    # The channel photo that is now the cover (Airbnb: the first photo; Booking.com: the property's main photo), when it was set or already right.
    attr_accessor :cover_photo_id

    # Booking.com only: uploaded photos Booking.com is still processing. They get their position and, for the cover, the main-photo slot on the next publish.
    attr_accessor :pending

    # Photos on the channel that match no listing photo (the host added them there). Left alone.
    attr_accessor :kept_channel_photos

    # Every photo step that did not land, in words. Non-empty means `errors` has a `photos` entry and `published` is false.
    attr_accessor :failures

    # Photo steps deliberately not taken, and why — e.g. a Booking.com property shared with other listings keeps its own main photo and gallery order.
    attr_accessor :skipped

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'uploaded' => :'uploaded',
        :'updated' => :'updated',
        :'deleted' => :'deleted',
        :'reordered' => :'reordered',
        :'cover_photo_id' => :'coverPhotoId',
        :'pending' => :'pending',
        :'kept_channel_photos' => :'keptChannelPhotos',
        :'failures' => :'failures',
        :'skipped' => :'skipped'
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
        :'uploaded' => :'Integer',
        :'updated' => :'Integer',
        :'deleted' => :'Array<String>',
        :'reordered' => :'Boolean',
        :'cover_photo_id' => :'String',
        :'pending' => :'Integer',
        :'kept_channel_photos' => :'Integer',
        :'failures' => :'Array<String>',
        :'skipped' => :'Array<String>'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'cover_photo_id',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::PublishPhotoSync` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::PublishPhotoSync`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'uploaded')
        self.uploaded = attributes[:'uploaded']
      else
        self.uploaded = nil
      end

      if attributes.key?(:'updated')
        self.updated = attributes[:'updated']
      end

      if attributes.key?(:'deleted')
        if (value = attributes[:'deleted']).is_a?(Array)
          self.deleted = value
        end
      else
        self.deleted = nil
      end

      if attributes.key?(:'reordered')
        self.reordered = attributes[:'reordered']
      else
        self.reordered = nil
      end

      if attributes.key?(:'cover_photo_id')
        self.cover_photo_id = attributes[:'cover_photo_id']
      else
        self.cover_photo_id = nil
      end

      if attributes.key?(:'pending')
        self.pending = attributes[:'pending']
      else
        self.pending = nil
      end

      if attributes.key?(:'kept_channel_photos')
        self.kept_channel_photos = attributes[:'kept_channel_photos']
      else
        self.kept_channel_photos = nil
      end

      if attributes.key?(:'failures')
        if (value = attributes[:'failures']).is_a?(Array)
          self.failures = value
        end
      else
        self.failures = nil
      end

      if attributes.key?(:'skipped')
        if (value = attributes[:'skipped']).is_a?(Array)
          self.skipped = value
        end
      else
        self.skipped = nil
      end
    end

    # Show invalid properties with the reasons. Usually used together with valid?
    # @return Array for valid properties with the reasons
    def list_invalid_properties
      warn '[DEPRECATED] the `list_invalid_properties` method is obsolete'
      invalid_properties = Array.new
      if @uploaded.nil?
        invalid_properties.push('invalid value for "uploaded", uploaded cannot be nil.')
      end

      if @deleted.nil?
        invalid_properties.push('invalid value for "deleted", deleted cannot be nil.')
      end

      if @reordered.nil?
        invalid_properties.push('invalid value for "reordered", reordered cannot be nil.')
      end

      if @pending.nil?
        invalid_properties.push('invalid value for "pending", pending cannot be nil.')
      end

      if @kept_channel_photos.nil?
        invalid_properties.push('invalid value for "kept_channel_photos", kept_channel_photos cannot be nil.')
      end

      if @failures.nil?
        invalid_properties.push('invalid value for "failures", failures cannot be nil.')
      end

      if @skipped.nil?
        invalid_properties.push('invalid value for "skipped", skipped cannot be nil.')
      end

      invalid_properties
    end

    # Check to see if the all the properties in the model are valid
    # @return true if the model is valid
    def valid?
      warn '[DEPRECATED] the `valid?` method is obsolete'
      return false if @uploaded.nil?
      return false if @deleted.nil?
      return false if @reordered.nil?
      return false if @pending.nil?
      return false if @kept_channel_photos.nil?
      return false if @failures.nil?
      return false if @skipped.nil?
      true
    end

    # Custom attribute writer method with validation
    # @param [Object] uploaded Value to be assigned
    def uploaded=(uploaded)
      if uploaded.nil?
        fail ArgumentError, 'uploaded cannot be nil'
      end

      @uploaded = uploaded
    end

    # Custom attribute writer method with validation
    # @param [Object] deleted Value to be assigned
    def deleted=(deleted)
      if deleted.nil?
        fail ArgumentError, 'deleted cannot be nil'
      end

      @deleted = deleted
    end

    # Custom attribute writer method with validation
    # @param [Object] reordered Value to be assigned
    def reordered=(reordered)
      if reordered.nil?
        fail ArgumentError, 'reordered cannot be nil'
      end

      @reordered = reordered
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
    # @param [Object] kept_channel_photos Value to be assigned
    def kept_channel_photos=(kept_channel_photos)
      if kept_channel_photos.nil?
        fail ArgumentError, 'kept_channel_photos cannot be nil'
      end

      @kept_channel_photos = kept_channel_photos
    end

    # Custom attribute writer method with validation
    # @param [Object] failures Value to be assigned
    def failures=(failures)
      if failures.nil?
        fail ArgumentError, 'failures cannot be nil'
      end

      @failures = failures
    end

    # Custom attribute writer method with validation
    # @param [Object] skipped Value to be assigned
    def skipped=(skipped)
      if skipped.nil?
        fail ArgumentError, 'skipped cannot be nil'
      end

      @skipped = skipped
    end

    # Checks equality by comparing each attribute.
    # @param [Object] Object to be compared
    def ==(o)
      return true if self.equal?(o)
      self.class == o.class &&
          uploaded == o.uploaded &&
          updated == o.updated &&
          deleted == o.deleted &&
          reordered == o.reordered &&
          cover_photo_id == o.cover_photo_id &&
          pending == o.pending &&
          kept_channel_photos == o.kept_channel_photos &&
          failures == o.failures &&
          skipped == o.skipped
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [uploaded, updated, deleted, reordered, cover_photo_id, pending, kept_channel_photos, failures, skipped].hash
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
