# Repull::CancelReservationRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reason** | **String** | Why it was cancelled; recorded on the reservation (and in the PMS&#39;s notes). | [optional] |
| **scope** | **String** | &#x60;repull&#x60;: cancel a channel booking (any channel connected directly: Airbnb, Booking.com, Vrbo, tiket.com and every other channel) in Repull only, while the channel processes the guest&#39;s cancellation. Its nights reopen on your other channels; the booking stays on its channel until the channel cancels it. Leave it out to cancel where the booking lives (a channel booking is then refused with &#x60;409 reservation_owned_by_channel&#x60;). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CancelReservationRequest.new(
  reason: null,
  scope: null
)
```

