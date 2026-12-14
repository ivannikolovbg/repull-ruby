# Repull::ReservationFinancials

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **total_price** | **Float** | GUEST-side stay total in &#x60;currency&#x60; — what the guest paid, not the host payout. Number, not string. For the host payout see &#x60;financials.host.revenue&#x60;. | [optional] |
| **currency** | **String** | ISO 4217 currency code. | [optional] |
| **payment_status** | **String** | Payment lifecycle status (e.g. &#x60;pending&#x60;, &#x60;paid&#x60;, &#x60;refunded&#x60;). | [optional] |
| **cancellation_policy** | **String** | The cancellation policy the booking was made under, verbatim from the channel. Airbnb codes look like &#x60;strict_14_with_grace_period&#x60;, &#x60;moderate&#x60;, &#x60;flexible&#x60;, &#x60;tiered_pricing_non_refundable&#x60;. Booking.com reports a numeric policy id on an official connection, and on an Extranet connection the policy exactly as Booking.com shows it on the reservation (e.g. &#x60;The guest can cancel free of charge until 7 days before arrival. The guest will be charged 50% of the total price if they cancel in the 7 days before arrival.&#x60;). Omitted when the channel did not supply one. | [optional] |
| **free_cancellation_until** | **Time** | The last moment the guest can cancel free of charge (ISO 8601, UTC), worked out from the policy against the check-in date in the property&#39;s own time zone. &#x60;null&#x60; when cancelling is never free (non-refundable, or charged from the moment of booking) or the channel did not state the policy. Filled for Booking.com Extranet reservations. | [optional] |
| **rate_plan** | [**ReservationFinancialsRatePlan**](ReservationFinancialsRatePlan.md) |  | [optional] |
| **host** | [**ReservationHostFinancials**](ReservationHostFinancials.md) |  | [optional] |
| **guest** | [**ReservationGuestFinancials**](ReservationGuestFinancials.md) |  | [optional] |
| **card_status** | **String** | Booking.com bookings (Smart Pay at Property): Booking.com&#39;s view of the guest&#39;s card. &#x60;verified&#x60; — the card checked out; &#x60;check_failed&#x60; — Booking.com&#39;s first card check failed; &#x60;invalid&#x60; — the card was reported or found invalid; &#x60;pending_update&#x60; — the guest was asked for a new card and has not given one; &#x60;unknown&#x60; — Booking.com could not tell. &#x60;null&#x60; on every other channel, and on a Booking.com booking until Booking.com reports one. When it changes, &#x60;reservation.card.status_changed&#x60; fires. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationFinancials.new(
  total_price: 1250,
  currency: USD,
  payment_status: null,
  cancellation_policy: strict_14_with_grace_period,
  free_cancellation_until: 2026-12-18T22:00Z,
  rate_plan: null,
  host: null,
  guest: null,
  card_status: verified
)
```

