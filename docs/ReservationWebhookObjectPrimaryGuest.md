# Repull::ReservationWebhookObjectPrimaryGuest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reputation** | [**GuestReputation**](GuestReputation.md) | Same as &#x60;primaryGuest.reputation&#x60; on &#x60;GET /v1/reservations/{id}&#x60;: Airbnb reputation, or the Booking.com trust details of a Request to Book. | [optional] |
| **reputation_at_booking** | [**GuestReputation**](GuestReputation.md) | Same as &#x60;primaryGuest.reputationAtBooking&#x60; on &#x60;GET /v1/reservations/{id}&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationWebhookObjectPrimaryGuest.new(
  reputation: null,
  reputation_at_booking: null
)
```

