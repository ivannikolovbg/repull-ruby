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
  # The full event envelope POSTed to your webhook URL. Discriminated on `type` — narrow `event.data` by switching on `event.type`. Use the matching `*Event` variant directly if your SDK lacks discriminator support. Events about an inactive listing (reservations, messages, alterations, reviews, payments, calendar and listing events) are not delivered. The data keeps syncing while the listing is inactive, but its events are never sent — including after you reactivate it; webhooks resume for events that happen from reactivation on. Account-level events are always delivered.
  module WebhookEvent
    class << self
      # List of class defined in oneOf (OpenAPI v3)
      def openapi_one_of
        [
          :'AccountCalendarAccessChangedEvent',
          :'AccountCardVaultResumedEvent',
          :'AccountCardVaultSuspendedEvent',
          :'AccountCreatedEvent',
          :'AccountDisconnectedEvent',
          :'AccountImportCompletedEvent',
          :'AccountImportFailedEvent',
          :'AccountImportStartedEvent',
          :'AccountNotificationsMissingEvent',
          :'AccountUnitsAddedEvent',
          :'AiOperationCompletedEvent',
          :'AiOperationFailedEvent',
          :'AirbnbOptimizeOpportunitiesRefreshedEvent',
          :'AirbnbOptimizeWindowEndedEvent',
          :'AirbnbOptimizeWindowStartedEvent',
          :'AirbnbSeamlessEntryDisconnectedEvent',
          :'BookingUnacknowledgedEvent',
          :'ChannelDegradedEvent',
          :'ChannelSyncFailedEvent',
          :'ConnectSessionAbandonedEvent',
          :'ConnectSessionCompletedEvent',
          :'ConversationMessageStatusChangedEvent',
          :'InquiryCreatedEvent',
          :'InquiryUpdatedEvent',
          :'ListingContentReviewStatusChangedEvent',
          :'ListingContractStatusChangedEvent',
          :'ListingCreatedEvent',
          :'ListingDeletedEvent',
          :'ListingIcalFeedChangedEvent',
          :'ListingReactivatedEvent',
          :'ListingSuspendedEvent',
          :'ListingUpdatedEvent',
          :'MigrationCompletedEvent',
          :'MigrationFailedEvent',
          :'PaymentCompletedEvent',
          :'PaymentRefundedEvent',
          :'PayoutCompletedEvent',
          :'RepullPingEvent',
          :'ReservationAlterationCreatedEvent',
          :'ReservationAlterationRespondedEvent',
          :'ReservationCancelledEvent',
          :'ReservationCardDeletedEvent',
          :'ReservationCardStatusChangedEvent',
          :'ReservationCardTokenizedEvent',
          :'ReservationCreatedEvent',
          :'ReservationMessageReactionEvent',
          :'ReservationMessageReadEvent',
          :'ReservationMessageReceivedEvent',
          :'ReservationMessageSentEvent',
          :'ReservationMessageUpdatedEvent',
          :'ReservationRequestCreatedEvent',
          :'ReservationRequestUpdatedEvent',
          :'ReservationThreadAssignedEvent',
          :'ReservationUpdatedEvent',
          :'ReviewCreatedEvent',
          :'ReviewRespondedEvent',
          :'UsageQuotaWarningEvent'
        ]
      end

      # Discriminator's property name (OpenAPI v3)
      def openapi_discriminator_name
        :'event'
      end

      # Discriminator's mapping (OpenAPI v3)
      def openapi_discriminator_mapping
        {
          :'account.calendar_access_changed' => :'AccountCalendarAccessChangedEvent',
          :'account.card_vault.resumed' => :'AccountCardVaultResumedEvent',
          :'account.card_vault.suspended' => :'AccountCardVaultSuspendedEvent',
          :'account.created' => :'AccountCreatedEvent',
          :'account.disconnected' => :'AccountDisconnectedEvent',
          :'account.import.completed' => :'AccountImportCompletedEvent',
          :'account.import.failed' => :'AccountImportFailedEvent',
          :'account.import.started' => :'AccountImportStartedEvent',
          :'account.notifications_missing' => :'AccountNotificationsMissingEvent',
          :'account.units.added' => :'AccountUnitsAddedEvent',
          :'ai.operation.completed' => :'AiOperationCompletedEvent',
          :'ai.operation.failed' => :'AiOperationFailedEvent',
          :'airbnb.optimize.opportunities_refreshed' => :'AirbnbOptimizeOpportunitiesRefreshedEvent',
          :'airbnb.optimize.window_ended' => :'AirbnbOptimizeWindowEndedEvent',
          :'airbnb.optimize.window_started' => :'AirbnbOptimizeWindowStartedEvent',
          :'airbnb.seamless_entry.disconnected' => :'AirbnbSeamlessEntryDisconnectedEvent',
          :'booking.unacknowledged' => :'BookingUnacknowledgedEvent',
          :'channel.degraded' => :'ChannelDegradedEvent',
          :'channel.sync.failed' => :'ChannelSyncFailedEvent',
          :'connect.session.abandoned' => :'ConnectSessionAbandonedEvent',
          :'connect.session.completed' => :'ConnectSessionCompletedEvent',
          :'conversation.message.status_changed' => :'ConversationMessageStatusChangedEvent',
          :'inquiry.created' => :'InquiryCreatedEvent',
          :'inquiry.updated' => :'InquiryUpdatedEvent',
          :'listing.content_review.status_changed' => :'ListingContentReviewStatusChangedEvent',
          :'listing.contract.status_changed' => :'ListingContractStatusChangedEvent',
          :'listing.created' => :'ListingCreatedEvent',
          :'listing.deleted' => :'ListingDeletedEvent',
          :'listing.ical_feed_changed' => :'ListingIcalFeedChangedEvent',
          :'listing.reactivated' => :'ListingReactivatedEvent',
          :'listing.suspended' => :'ListingSuspendedEvent',
          :'listing.updated' => :'ListingUpdatedEvent',
          :'migration.completed' => :'MigrationCompletedEvent',
          :'migration.failed' => :'MigrationFailedEvent',
          :'payment.completed' => :'PaymentCompletedEvent',
          :'payment.refunded' => :'PaymentRefundedEvent',
          :'payout.completed' => :'PayoutCompletedEvent',
          :'repull.ping' => :'RepullPingEvent',
          :'reservation.alteration.created' => :'ReservationAlterationCreatedEvent',
          :'reservation.alteration.responded' => :'ReservationAlterationRespondedEvent',
          :'reservation.cancelled' => :'ReservationCancelledEvent',
          :'reservation.card.deleted' => :'ReservationCardDeletedEvent',
          :'reservation.card.status_changed' => :'ReservationCardStatusChangedEvent',
          :'reservation.card.tokenized' => :'ReservationCardTokenizedEvent',
          :'reservation.created' => :'ReservationCreatedEvent',
          :'reservation.message.reaction' => :'ReservationMessageReactionEvent',
          :'reservation.message.read' => :'ReservationMessageReadEvent',
          :'reservation.message.received' => :'ReservationMessageReceivedEvent',
          :'reservation.message.sent' => :'ReservationMessageSentEvent',
          :'reservation.message.updated' => :'ReservationMessageUpdatedEvent',
          :'reservation.request.created' => :'ReservationRequestCreatedEvent',
          :'reservation.request.updated' => :'ReservationRequestUpdatedEvent',
          :'reservation.thread.assigned' => :'ReservationThreadAssignedEvent',
          :'reservation.updated' => :'ReservationUpdatedEvent',
          :'review.created' => :'ReviewCreatedEvent',
          :'review.responded' => :'ReviewRespondedEvent',
          :'usage.quota.warning' => :'UsageQuotaWarningEvent'
        }
      end

      # Builds the object
      # @param [Mixed] Data to be matched against the list of oneOf items
      # @return [Object] Returns the model or the data itself
      def build(data)
        discriminator_value = data[openapi_discriminator_name]
        return nil if discriminator_value.nil?

        klass = openapi_discriminator_mapping[discriminator_value.to_s.to_sym]
        return nil unless klass

        Repull.const_get(klass).build_from_hash(data)
      end
    end
  end

end
