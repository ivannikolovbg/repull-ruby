# Repull::GetReservation200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account** | [**RecordAccount**](RecordAccount.md) | The connected account this reservation belongs to. On the list and on &#x60;GET /v1/reservations/{id}&#x60;, resolved the same way for every platform. Null when it cannot be resolved. | [optional] |
| **channel_data** | **Object** | Only with &#x60;?include&#x3D;channel_data&#x60;. The booking as its channel describes it, from the same read as the channel&#39;s own endpoint: Airbnb — &#x60;GET /v1/channels/airbnb/reservations/{code}&#x60; (on the list: a row of &#x60;GET /v1/channels/airbnb/reservations&#x60;); Booking.com — the reservation as Booking.com returns it (detail only, read live); tiket.com — the rows of &#x60;GET /v1/channels/tiket/reservations&#x60;; Vrbo / Expedia — their live view (detail only). &#x60;null&#x60; for a direct booking, a stay that came through a PMS, or (on the list) a channel read live. | [optional] |
| **channel_data_error** | [**ReservationChannelDataError**](ReservationChannelDataError.md) |  | [optional] |
| **id** | **String** | Internal Repull reservation ID |  |
| **listing_id** | **String** | Internal Repull listing ID this reservation is on. |  |
| **listing_name** | **String** | Name of the listing this reservation is on, so a report or message can name it without a second lookup. | [optional] |
| **guest_id** | **String** | DEPRECATED — use &#x60;primaryGuest.id&#x60;. Internal Repull guest ID. Kept populated for back-compat. | [optional] |
| **check_in** | **Date** |  |  |
| **check_out** | **Date** |  |  |
| **check_in_time** | **String** | Local check-in time for this stay, &#x60;HH:MM&#x60; on a 24-hour clock in the **property&#39;s own timezone** — not UTC. Usually inherited from the listing policy, overridden per reservation where an early check-in was agreed. &#x60;null&#x60; when unknown. This is the same field &#x60;PATCH /v1/reservations/{id}&#x60; writes. | [optional] |
| **check_out_time** | **String** | Local check-out time for this stay, &#x60;HH:MM&#x60; on a 24-hour clock in the property&#39;s own timezone. Pair with &#x60;checkOut&#x60; to schedule the turnover clean. &#x60;null&#x60; when unknown. This is the same field &#x60;PATCH /v1/reservations/{id}&#x60; writes. | [optional] |
| **guest_notes** | **String** | What the guest wrote with the booking, as the channel sent it. Booking.com puts the estimated arrival time and special requests here; on a Booking.com Request to Book (or inquiry) it is the message the guest asked with. Free text, never parsed. &#x60;null&#x60; when the guest left none. | [optional] |
| **conversation_id** | **String** | The conversation with this guest — pass it to &#x60;GET /v1/conversations/{id}&#x60; and &#x60;/v1/conversations/{id}/messages&#x60;. It is the same conversation from inquiry through pre-approval to the confirmed booking, and the same id the message webhooks carry, so a booking links straight to the messages that led to it. &#x60;null&#x60; when the channel has no conversation for this booking. | [optional] |
| **external_thread_id** | **String** | The channel&#39;s own id for that conversation (Airbnb thread id, Booking.com conversation id, …). &#x60;null&#x60; when there is none. | [optional] |
| **inquiry_id** | **String** | The inquiry this booking came from (&#x60;GET /v1/inquiries&#x60;), when the guest asked before booking. When an inquiry turns into a booking, &#x60;inquiry.updated&#x60; fires with &#x60;status: \&quot;booked\&quot;&#x60; and this reservation&#39;s id. &#x60;null&#x60; for bookings with no inquiry. | [optional] |
| **status** | **String** | Lifecycle status. The API normalises a multi-decade internal taxonomy down to these four buckets, so the value you receive is always one of the enum constants. &#x60;completed&#x60; is derived from &#x60;checkOut &lt; today&#x60;. A &#x60;pending&#x60; booking request the channel already let lapse — Airbnb, Vrbo and Booking.com expire an unanswered request 24 hours after the guest asks, Booking.com gives the guest 24 hours to book an inquiry the host approved, and no request can be answered once its check-in has passed — is reported as &#x60;cancelled&#x60; with &#x60;statusDetail: \&quot;request_expired\&quot;&#x60;, even when the channel never told us. Every &#x60;cancelled&#x60; reservation says how it ended in &#x60;statusDetail&#x60; when the channel tells us. |  |
| **status_detail** | **String** | On a &#x60;cancelled&#x60; reservation: how it ended. &#x60;no_show&#x60; — the host reported a no-show (&#x60;POST /v1/reservations/{id}/no-show&#x60;); Booking.com released the room and the booking cannot change any more. &#x60;cancelled_invalid_card&#x60; — the booking was cancelled because the guest&#39;s card was invalid (&#x60;POST /v1/reservations/{id}/invalid-card&#x60; with &#x60;cancel: true&#x60;). &#x60;request_expired&#x60; — a booking request nobody answered in time (the channel&#39;s 24-hour window passed — Airbnb, Vrbo, Booking.com — or the check-in did), whether the channel reported it or we derived it. &#x60;declined&#x60; — the host declined the request. &#x60;request_voided&#x60; — the request was withdrawn or voided before anyone answered it. &#x60;verification_failed&#x60; — the guest failed Airbnb&#39;s identity verification. &#x60;hold_voided&#x60; — Airbnb voided a booking it was holding for the guest&#39;s payment or verification. &#x60;cancelled_by_guest&#x60; / &#x60;cancelled_by_host&#x60; / &#x60;cancelled_by_platform&#x60; — a booking cancelled by that party (&#x60;platform&#x60; is the channel itself, e.g. Airbnb support). Matches what the webhooks report for the same change. Absent on every other status, and on a cancellation whose channel gives no reason. | [optional] |
| **pending_reason** | **String** | Why a &#x60;pending&#x60; reservation is pending — who has to act next. &#x60;host_approval&#x60;: a booking request the host must accept or decline (see &#x60;respondBy&#x60;). &#x60;guest_payment&#x60;: Airbnb is waiting for the guest to pay, or the host approved a Booking.com inquiry and the guest has 24 hours to book (it reads &#x60;cancelled&#x60; / &#x60;request_expired&#x60; after that). &#x60;guest_verification&#x60;: Airbnb is holding the booking while the guest completes identity verification. The last two need no action from the host, and no &#x60;respondBy&#x60; is reported for them. Present only while &#x60;status&#x60; is &#x60;pending&#x60;; when it changes you receive &#x60;reservation.updated&#x60; with the previous raw status in &#x60;previousAttributes.status&#x60;, even if &#x60;status&#x60; stays &#x60;pending&#x60;. | [optional] |
| **respond_by** | **Time** | On a &#x60;pending&#x60; Airbnb, Vrbo or Booking.com booking request (&#x60;pendingReason: host_approval&#x60;) that can still be answered: when it lapses (24 hours after the guest asked; on Booking.com, Booking&#39;s own request time). Accept or decline before then with &#x60;POST /v1/reservations/{id}/accept&#x60; / &#x60;/decline&#x60;. Absent on every other reservation, including bookings held for the guest&#39;s payment or verification — those have no host deadline. | [optional] |
| **source** | **String** | Booking source / channel. Lowercase. May be null on legacy rows. Booking.com reservations are &#x60;booking&#x60;. Canonical name as of 2026-05; &#x60;platform&#x60; is kept as an alias. | [optional] |
| **platform** | **String** | DEPRECATED alias for &#x60;source&#x60;. Same value, kept for back-compat. | [optional] |
| **confirmation_code** | **String** | Channel-side confirmation code (Airbnb HMxxx, Booking.com numeric, etc.). |  |
| **unit** | [**ReservationUnit**](ReservationUnit.md) |  | [optional] |
| **pms_reservation_id** | **String** | The PMS&#39;s own id for this reservation (for example Guesty&#39;s reservation &#x60;_id&#x60;), so you can look it up in the PMS. &#x60;null&#x60; when the reservation did not come from a PMS. | [optional] |
| **access_codes** | [**Array&lt;ReservationAccessCode&gt;**](ReservationAccessCode.md) | Door codes for the stay from the PMS&#39;s lock manager (today: Guesty Locks Manager), refreshed about every 30 minutes for stays checking in within 14 days that have not checked out. &#x60;null&#x60; when the reservation&#39;s codes are not read from a PMS. &#x60;[]&#x60; when they are and there is none yet, and for a cancelled stay. | [optional] |
| **suggested_door_code** | **String** | Airbnb reservations only, when Airbnb sends it: the door code Airbnb suggests — the last 4 digits of the booker&#39;s verified phone number, or random digits when there is none. Use it instead of deriving a code from the guest&#39;s phone, which Airbnb no longer shares. Omitted on every other reservation. | [optional] |
| **channel_details** | [**ReservationChannelDetails**](ReservationChannelDetails.md) |  | [optional] |
| **primary_guest** | [**ReservationPrimaryGuest**](ReservationPrimaryGuest.md) | Inline guest summary. May be undefined for owner-blocks / pre-arrival rows. | [optional] |
| **occupancy** | [**ReservationOccupancy**](ReservationOccupancy.md) | Normalized guest counts. May be undefined when the source channel did not provide counts. | [optional] |
| **financials** | [**ReservationFinancials**](ReservationFinancials.md) | Normalized money block. Always populated for paid reservations. | [optional] |
| **total_price** | **String** | DEPRECATED — use &#x60;financials.totalPrice&#x60; (a number). Decimal-as-string (precision 10, scale 2) kept for back-compat. | [optional] |
| **currency** | **String** | DEPRECATED — use &#x60;financials.currency&#x60;. ISO 4217 currency code. | [optional] |
| **guest_details** | **Hash&lt;String, Object&gt;** | DEPRECATED — use &#x60;occupancy&#x60; for normalized counts and &#x60;primaryGuest&#x60; for guest identity. Raw guest details from the source channel; shape varies by platform. | [optional] |
| **created_at** | **Time** | When the reservation row was created in Repull (not the booking-on-channel timestamp). |  |
| **updated_at** | **Time** | Last time this reservation was modified (dates, status, price, or guest details). Advances on every amendment or cancellation — poll or compare this value to reconcile changes instead of fingerprinting individual fields. |  |
| **booked_at** | **Time** | When the booking was made on the source channel (when reported by the channel). | [optional] |
| **guest_name** | **String** | Pre-resolved display name (&#x60;firstName lastName&#x60;) from the joined guest row. Undefined when no first name is available. | [optional] |
| **rate_plan** | [**ReservationBookingRatePlan**](ReservationBookingRatePlan.md) | The rate plan the booking was sold on, with what it includes. &#x60;null&#x60; when the channel did not state it. Filled for Booking.com reservations that carry their rate plan (&#x60;benefits&#x60; is then &#x60;[]&#x60;), and whenever the channel stated a meal plan (&#x60;mealPlan&#x60;: Booking.com, Expedia, bookings through Cloudbeds) — then &#x60;id&#x60; and &#x60;name&#x60; may be null. &#x60;financials.ratePlan&#x60; keeps serving the id and name. | [optional] |
| **sales_channel** | [**ReservationSalesChannel**](ReservationSalesChannel.md) | The channel&#39;s own sales sub-channel the booking came through (e.g. its mobile app). Not the platform — that is &#x60;source&#x60;. &#x60;null&#x60; when the channel does not report one. | [optional] |
| **promotions** | [**Array&lt;ReservationPromotion&gt;**](ReservationPromotion.md) | Promotions the channel applied to the booking. &#x60;[]&#x60; when none were applied or the channel does not report them. For the discount amounts see &#x60;financials.host.discounts&#x60;. | [optional] |
| **extra_beds** | [**ReservationExtraBeds**](ReservationExtraBeds.md) | Extra beds booked with the stay, and their charge. &#x60;null&#x60; when none were booked or the channel does not report them. | [optional] |
| **special_requests** | **Array&lt;String&gt;** | The guest&#39;s special requests as separate items (e.g. &#x60;Non-smoking room&#x60;, &#x60;Late check-in&#x60;), when the channel sends them as a list. &#x60;[]&#x60; otherwise. Free-text remarks stay in &#x60;guestNotes&#x60;. | [optional] |
| **payment_collection** | [**ReservationPaymentCollection**](ReservationPaymentCollection.md) | Who collects the guest&#39;s payment, and the virtual card the channel pays with. Filled for Expedia reservations paid by an Expedia virtual card (Expedia Collect → &#x60;channel&#x60; with the card&#39;s summary; the full card is at &#x60;virtualCard.detailsUrl&#x60;) and Booking.com reservations (Payments by Booking.com or a virtual card → &#x60;channel&#x60;; paid to the property → &#x60;property&#x60;; a virtual card&#39;s fields are &#x60;null&#x60; when Booking.com did not share its details). &#x60;null&#x60; when the channel did not state it. | [optional] |
| **card** | [**VaultCard**](VaultCard.md) | Only for workspaces with the card vault on (&#x60;PATCH /v1/workspace/settings&#x60;); absent otherwise. The card stored on the reservation, masked, with its token: show it once with &#x60;POST /v1/cards/{token}/reveal&#x60;, wipe it with &#x60;DELETE /v1/cards/{token}&#x60;. Never the number or security code. &#x60;null&#x60; when the reservation has no stored card. | [optional] |
| **capabilities** | [**ReservationActionCapabilities**](ReservationActionCapabilities.md) | Only on &#x60;GET /v1/reservations/{id}&#x60; (absent on list rows and webhooks): which reservation actions work on it right now, and when the window-bound ones open and close. | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetReservation200Response.new(
  account: null,
  channel_data: null,
  channel_data_error: null,
  id: null,
  listing_id: null,
  listing_name: Lakeside Cabin,
  guest_id: null,
  check_in: Wed Apr 15 00:00:00 UTC 2026,
  check_out: Mon Apr 20 00:00:00 UTC 2026,
  check_in_time: 16:00,
  check_out_time: 10:00,
  guest_notes: Approximate time of arrival: between 15:00 and 16:00,
  conversation_id: 9870001,
  external_thread_id: 2680544213,
  inquiry_id: 987001,
  status: confirmed,
  status_detail: declined,
  pending_reason: guest_verification,
  respond_by: 2026-09-23T09:00Z,
  source: airbnb,
  platform: airbnb,
  confirmation_code: HMXYZ123,
  unit: null,
  pms_reservation_id: 6a0374cd5eeb88f1381f9ac1,
  access_codes: null,
  suggested_door_code: 5446,
  channel_details: null,
  primary_guest: null,
  occupancy: null,
  financials: null,
  total_price: 1250.00,
  currency: USD,
  guest_details: null,
  created_at: null,
  updated_at: null,
  booked_at: null,
  guest_name: null,
  rate_plan: null,
  sales_channel: null,
  promotions: null,
  extra_beds: null,
  special_requests: [Non-smoking room, Late check-in],
  payment_collection: null,
  card: null,
  capabilities: null,
  import_notice: null
)
```

