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
  # Canonical PMS-owned listing content. Every field is optional — this is a partial update, only the fields you send are written; absent fields are left untouched. This is a LOCAL write only: it does NOT push to Airbnb/Booking.com. Distribution is a separate explicit publish step. `photos` are ingested by URL and attached to the listing in order (full-replace by default, or append via `photosMode`).
  class ListingContentUpdateRequest < ApiModelBase
    # Which language the `title` / `description` / `summary` / `policies.houseRules` in THIS request are written in. Defaults to `en`. Canonical content is stored per locale — one row per (listing, locale) — so sending Italian copy with `locale: \"it\"` creates or updates the Italian row instead of overwriting the English one. Distribution of a non-primary locale to Airbnb is a separate call: `PUT /v1/channels/airbnb/listings/{id}/descriptions`.
    attr_accessor :locale

    # Guest-facing title. Written to the listing name, its public name (what Airbnb and Booking.com show) and the description row for `locale`.
    attr_accessor :title

    # Alias for `title`.
    attr_accessor :name

    # Long-form listing description.
    attr_accessor :description

    # Short summary / tagline.
    attr_accessor :summary

    # About the property (\"Your property\" on Airbnb). Stored per `locale`.
    attr_accessor :space

    # What guests can use (\"Guest access\" on Airbnb). Stored per `locale`.
    attr_accessor :guest_access

    # How you are in touch during the stay (\"Interaction with guests\" on Airbnb). Stored per `locale`.
    attr_accessor :interaction_with_guests

    # The neighbourhood. Stored per `locale`.
    attr_accessor :neighborhood_overview

    # Getting around. Stored per `locale`.
    attr_accessor :transit

    # Other things to note. Stored per `locale`.
    attr_accessor :notes

    attr_accessor :amenities

    attr_accessor :address

    attr_accessor :details

    attr_accessor :stay_rules

    attr_accessor :occupancy

    # The listing's rooms and the beds in each — what Airbnb shows as the sleeping arrangements and needs before a listing can go live. FULL replacement: the rooms you send become the whole set. Omit to leave rooms untouched; send `[]` to clear them.  Every entry is checked before anything is written, so a bad entry refuses the whole request with `422 invalid_params` naming it (e.g. `rooms[1].beds[0].quantity`) — a listing is never left with half its rooms.  Values use Airbnb's vocabulary, which Booking.com room mapping also reads. This is a local write; publish to send it to a channel.
    attr_accessor :rooms

    # What the guest is asked to do before leaving. FULL replacement: omit to leave untouched; send `[]` to clear. An unknown `taskType` refuses the whole request with `422 invalid_params`.  Published to Airbnb, which is the only channel with checkout tasks. Airbnb accepts them only from partner apps it has certified for the feature; until then the publish result reports Airbnb's own refusal for this section and every other section still lands.
    attr_accessor :checkout_tasks

    attr_accessor :vrbo

    attr_accessor :pricing

    attr_accessor :policies

    attr_accessor :checkin_guide

    # Permit, licence or registration numbers. FULL replacement: omit to leave them, send `[]` to clear. Each one is in force: Booking.com gets the numbers as the property licence; Airbnb updates the number on the registration it already has for that `regulatoryBody`.
    attr_accessor :permits

    # Photo set — full replacement by default (pass `photosMode: \"append\"` to add after existing photos, or `[]` to clear; omit to leave untouched). Each entry is a hosted image URL (string) or a structured ref. URL-ingest only: the URL is persisted and attached to the listing in order — the OTA push downloads it at publish time. Binary/multipart upload is a follow-up. A non-empty array with no valid http(s) URL is reported in `deferred` (existing photos left untouched).
    attr_accessor :photos

    # How `photos` is applied: `replace` (full replacement of the photo set) or `append` (add after the existing photos). Ignored when `photos` is absent.
    attr_accessor :photos_mode

    # Attribute mapping from ruby-style variable name to JSON key.
    def self.attribute_map
      {
        :'locale' => :'locale',
        :'title' => :'title',
        :'name' => :'name',
        :'description' => :'description',
        :'summary' => :'summary',
        :'space' => :'space',
        :'guest_access' => :'guestAccess',
        :'interaction_with_guests' => :'interactionWithGuests',
        :'neighborhood_overview' => :'neighborhoodOverview',
        :'transit' => :'transit',
        :'notes' => :'notes',
        :'amenities' => :'amenities',
        :'address' => :'address',
        :'details' => :'details',
        :'stay_rules' => :'stayRules',
        :'occupancy' => :'occupancy',
        :'rooms' => :'rooms',
        :'checkout_tasks' => :'checkoutTasks',
        :'vrbo' => :'vrbo',
        :'pricing' => :'pricing',
        :'policies' => :'policies',
        :'checkin_guide' => :'checkinGuide',
        :'permits' => :'permits',
        :'photos' => :'photos',
        :'photos_mode' => :'photosMode'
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
        :'locale' => :'String',
        :'title' => :'String',
        :'name' => :'String',
        :'description' => :'String',
        :'summary' => :'String',
        :'space' => :'String',
        :'guest_access' => :'String',
        :'interaction_with_guests' => :'String',
        :'neighborhood_overview' => :'String',
        :'transit' => :'String',
        :'notes' => :'String',
        :'amenities' => :'ListingContentUpdateRequestAmenities',
        :'address' => :'ListingContentUpdateRequestAddress',
        :'details' => :'ListingContentUpdateRequestDetails',
        :'stay_rules' => :'ListingContentUpdateRequestStayRules',
        :'occupancy' => :'ListingContentUpdateRequestOccupancy',
        :'rooms' => :'Array<ListingContentUpdateRequestRoomsInner>',
        :'checkout_tasks' => :'Array<ListingContentUpdateRequestCheckoutTasksInner>',
        :'vrbo' => :'ListingContentUpdateRequestVrbo',
        :'pricing' => :'ListingContentUpdateRequestPricing',
        :'policies' => :'ListingContentUpdateRequestPolicies',
        :'checkin_guide' => :'ListingContentUpdateRequestCheckinGuide',
        :'permits' => :'Array<ListingContentUpdateRequestPermitsInner>',
        :'photos' => :'Array<ListingContentUpdateRequestPhotosInner>',
        :'photos_mode' => :'String'
      }
    end

    # List of attributes with nullable: true
    def self.openapi_nullable
      Set.new([
        :'title',
        :'name',
        :'description',
        :'summary',
        :'space',
        :'guest_access',
        :'interaction_with_guests',
        :'neighborhood_overview',
        :'transit',
        :'notes',
        :'rooms',
        :'checkout_tasks',
        :'vrbo',
      ])
    end

    # Initializes the object
    # @param [Hash] attributes Model attributes in the form of hash
    def initialize(attributes = {})
      if (!attributes.is_a?(Hash))
        fail ArgumentError, "The input argument (attributes) must be a hash in `Repull::ListingContentUpdateRequest` initialize method"
      end

      # check to see if the attribute exists and convert string to symbol for hash key
      acceptable_attribute_map = self.class.acceptable_attribute_map
      attributes = attributes.each_with_object({}) { |(k, v), h|
        if (!acceptable_attribute_map.key?(k.to_sym))
          fail ArgumentError, "`#{k}` is not a valid attribute in `Repull::ListingContentUpdateRequest`. Please check the name to make sure it's valid. List of attributes: " + acceptable_attribute_map.keys.inspect
        end
        h[k.to_sym] = v
      }

      if attributes.key?(:'locale')
        self.locale = attributes[:'locale']
      end

      if attributes.key?(:'title')
        self.title = attributes[:'title']
      end

      if attributes.key?(:'name')
        self.name = attributes[:'name']
      end

      if attributes.key?(:'description')
        self.description = attributes[:'description']
      end

      if attributes.key?(:'summary')
        self.summary = attributes[:'summary']
      end

      if attributes.key?(:'space')
        self.space = attributes[:'space']
      end

      if attributes.key?(:'guest_access')
        self.guest_access = attributes[:'guest_access']
      end

      if attributes.key?(:'interaction_with_guests')
        self.interaction_with_guests = attributes[:'interaction_with_guests']
      end

      if attributes.key?(:'neighborhood_overview')
        self.neighborhood_overview = attributes[:'neighborhood_overview']
      end

      if attributes.key?(:'transit')
        self.transit = attributes[:'transit']
      end

      if attributes.key?(:'notes')
        self.notes = attributes[:'notes']
      end

      if attributes.key?(:'amenities')
        self.amenities = attributes[:'amenities']
      end

      if attributes.key?(:'address')
        self.address = attributes[:'address']
      end

      if attributes.key?(:'details')
        self.details = attributes[:'details']
      end

      if attributes.key?(:'stay_rules')
        self.stay_rules = attributes[:'stay_rules']
      end

      if attributes.key?(:'occupancy')
        self.occupancy = attributes[:'occupancy']
      end

      if attributes.key?(:'rooms')
        if (value = attributes[:'rooms']).is_a?(Array)
          self.rooms = value
        end
      end

      if attributes.key?(:'checkout_tasks')
        if (value = attributes[:'checkout_tasks']).is_a?(Array)
          self.checkout_tasks = value
        end
      end

      if attributes.key?(:'vrbo')
        self.vrbo = attributes[:'vrbo']
      end

      if attributes.key?(:'pricing')
        self.pricing = attributes[:'pricing']
      end

      if attributes.key?(:'policies')
        self.policies = attributes[:'policies']
      end

      if attributes.key?(:'checkin_guide')
        self.checkin_guide = attributes[:'checkin_guide']
      end

      if attributes.key?(:'permits')
        if (value = attributes[:'permits']).is_a?(Array)
          self.permits = value
        end
      end

      if attributes.key?(:'photos')
        if (value = attributes[:'photos']).is_a?(Array)
          self.photos = value
        end
      end

      if attributes.key?(:'photos_mode')
        self.photos_mode = attributes[:'photos_mode']
      else
        self.photos_mode = 'replace'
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
          locale == o.locale &&
          title == o.title &&
          name == o.name &&
          description == o.description &&
          summary == o.summary &&
          space == o.space &&
          guest_access == o.guest_access &&
          interaction_with_guests == o.interaction_with_guests &&
          neighborhood_overview == o.neighborhood_overview &&
          transit == o.transit &&
          notes == o.notes &&
          amenities == o.amenities &&
          address == o.address &&
          details == o.details &&
          stay_rules == o.stay_rules &&
          occupancy == o.occupancy &&
          rooms == o.rooms &&
          checkout_tasks == o.checkout_tasks &&
          vrbo == o.vrbo &&
          pricing == o.pricing &&
          policies == o.policies &&
          checkin_guide == o.checkin_guide &&
          permits == o.permits &&
          photos == o.photos &&
          photos_mode == o.photos_mode
    end

    # @see the `==` method
    # @param [Object] Object to be compared
    def eql?(o)
      self == o
    end

    # Calculates hash code according to all attributes.
    # @return [Integer] Hash code
    def hash
      [locale, title, name, description, summary, space, guest_access, interaction_with_guests, neighborhood_overview, transit, notes, amenities, address, details, stay_rules, occupancy, rooms, checkout_tasks, vrbo, pricing, policies, checkin_guide, permits, photos, photos_mode].hash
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
