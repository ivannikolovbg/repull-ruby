# Repull::ReservationWebhookObject

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull-internal reservation id. Pass to &#x60;GET /v1/reservations/{id}&#x60;. |  |
| **uid** | **String** | Channel-side confirmation code (Airbnb HM-prefixed, Booking.com numeric, etc.). Stable across the lifetime of the reservation. |  |
| **channel** | **String** | Source channel — &#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;vrbo&#x60;, &#x60;direct&#x60;, &#x60;owner&#x60;, &#x60;mid_stay_clean&#x60;, etc. |  |
| **listing_id** | **Integer** | Repull listing id this reservation is on. |  |
| **customer_id** | **Integer** | Workspace (customer) id this reservation belongs to. |  |
| **checkin_date** | **Date** | Check-in date (local property date, no timezone). |  |
| **checkout_date** | **Date** | Check-out date (local property date, no timezone). |  |
| **status** | **String** | Lifecycle status — typically &#x60;confirmed&#x60;, &#x60;cancelled&#x60;, &#x60;pending&#x60;, &#x60;inquiry&#x60;. |  |
| **status_detail** | **String** | On a &#x60;cancelled&#x60; reservation: how it ended, as &#x60;Reservation.statusDetail&#x60; — including &#x60;no_show&#x60; (a reported no-show) and &#x60;cancelled_invalid_card&#x60; (cancelled because the card was invalid). Absent otherwise. | [optional] |
| **cancellation_policy** | **String** | Cancellation policy the booking was made under, **verbatim from the source channel** — not normalised, because the codes do not mean the same thing across channels.  - Airbnb, Vrbo, direct and owner bookings carry a named code: &#x60;flexible&#x60;, &#x60;moderate&#x60;, &#x60;firm_14&#x60;, &#x60;strict_14_with_grace_period&#x60;, &#x60;better_strict_with_grace_period&#x60;, &#x60;super_strict_30&#x60;, &#x60;super_strict_60&#x60;, &#x60;tiered_pricing_non_refundable&#x60;, &#x60;long_term_flexible&#x60;, &#x60;flexible_new&#x60;. - **Booking.com carries its numeric policy id as a string** (&#x60;\&quot;1\&quot;&#x60;, &#x60;\&quot;74\&quot;&#x60;, &#x60;\&quot;121\&quot;&#x60;). It is not self-describing — resolve it against the property&#39;s policy set on Booking.com.  &#x60;null&#x60; when the channel supplied none (iCal-imported bookings, some legacy direct rows). | [optional] |
| **check_in_time** | **String** | Local check-in time, &#x60;HH:MM&#x60; on a 24-hour clock in the **property&#39;s own timezone** — not UTC, and not the subscriber&#39;s. Usually inherited from the listing policy, but per-reservation where the channel or an agreed early check-in overrides it. &#x60;null&#x60; when unknown. | [optional] |
| **check_out_time** | **String** | Local check-out time, &#x60;HH:MM&#x60; on a 24-hour clock in the property&#39;s own timezone. Pair it with &#x60;checkoutDate&#x60; to schedule the turnover. &#x60;null&#x60; when unknown. | [optional] |
| **guest_notes** | **String** | What the guest wrote with the booking — on Booking.com, the estimated arrival time and special requests, or on a Request to Book the message the guest asked with. Free text. &#x60;null&#x60; when there were none. | [optional] |
| **conversation_id** | **String** | The conversation with this guest — pass it to &#x60;GET /v1/conversations/{id}&#x60; and &#x60;/v1/conversations/{id}/messages&#x60;. It is the same conversation from inquiry through pre-approval to the confirmed booking, and the same id the message webhooks carry, so a booking links straight to the messages that led to it. &#x60;null&#x60; when the channel has no conversation for this booking. | [optional] |
| **external_thread_id** | **String** | The channel&#39;s own id for that conversation (Airbnb thread id, Booking.com conversation id, …). &#x60;null&#x60; when there is none. | [optional] |
| **inquiry_id** | **String** | The inquiry this booking came from (&#x60;GET /v1/inquiries&#x60;), when the guest asked before booking. When an inquiry turns into a booking, &#x60;inquiry.updated&#x60; fires with &#x60;status: \&quot;booked\&quot;&#x60; and this reservation&#39;s id. &#x60;null&#x60; for bookings with no inquiry. | [optional] |
| **rate_plan** | [**ReservationBookingRatePlan**](ReservationBookingRatePlan.md) | Same as &#x60;ratePlan&#x60; on &#x60;GET /v1/reservations/{id}&#x60;. | [optional] |
| **sales_channel** | [**ReservationSalesChannel**](ReservationSalesChannel.md) | Same as &#x60;salesChannel&#x60; on &#x60;GET /v1/reservations/{id}&#x60;. | [optional] |
| **promotions** | [**Array&lt;ReservationPromotion&gt;**](ReservationPromotion.md) | Same as &#x60;promotions&#x60; on &#x60;GET /v1/reservations/{id}&#x60;. | [optional] |
| **extra_beds** | [**ReservationExtraBeds**](ReservationExtraBeds.md) | Same as &#x60;extraBeds&#x60; on &#x60;GET /v1/reservations/{id}&#x60;. | [optional] |
| **special_requests** | **Array&lt;String&gt;** | Same as &#x60;specialRequests&#x60; on &#x60;GET /v1/reservations/{id}&#x60;. | [optional] |
| **payment_collection** | [**ReservationPaymentCollection**](ReservationPaymentCollection.md) | Same as &#x60;paymentCollection&#x60; on &#x60;GET /v1/reservations/{id}&#x60;. | [optional] |
| **card** | [**VaultCard**](VaultCard.md) | Same as &#x60;card&#x60; on &#x60;GET /v1/reservations/{id}&#x60;: only with the card vault on. | [optional] |
| **primary_guest** | [**ReservationWebhookObjectPrimaryGuest**](ReservationWebhookObjectPrimaryGuest.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationWebhookObject.new(
  id: 900001,
  uid: HMEXAMPLE1,
  channel: airbnb,
  listing_id: 5668,
  customer_id: 1,
  checkin_date: Wed Jun 10 00:00:00 UTC 2026,
  checkout_date: Tue Jun 16 00:00:00 UTC 2026,
  status: confirmed,
  status_detail: no_show,
  cancellation_policy: firm_14,
  check_in_time: 16:00,
  check_out_time: 10:00,
  guest_notes: Approximate time of arrival: between 15:00 and 16:00,
  conversation_id: 9870001,
  external_thread_id: 2680544213,
  inquiry_id: 987001,
  rate_plan: null,
  sales_channel: null,
  promotions: null,
  extra_beds: null,
  special_requests: null,
  payment_collection: null,
  card: null,
  primary_guest: null
)
```

