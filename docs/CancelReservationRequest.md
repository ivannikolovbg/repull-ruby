# Repull::CancelReservationRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reason** | **String** | Why it was cancelled; recorded on the reservation (and in the PMS&#39;s notes). | [optional] |
| **scope** | **String** | &#x60;repull&#x60;: cancel a channel booking (any channel connected directly: Airbnb, Booking.com, Vrbo, tiket.com and every other channel) in Repull only, while the channel processes the guest&#39;s cancellation. Its nights reopen on your other channels; the booking stays on its channel until the channel cancels it. Leave it out to cancel where the booking lives (a channel booking is then refused with &#x60;409 reservation_owned_by_channel&#x60;). Not with &#x60;reasonCode&#x60;. | [optional] |
| **reason_code** | **String** | Airbnb only: cancel this confirmed Airbnb booking **on Airbnb, as the host**, with Airbnb’s own reason. Airbnb’s host cancellation penalties apply — preview with &#x60;dryRun&#x60; first. Without it an Airbnb booking is refused with &#x60;409 reservation_owned_by_channel&#x60;, as before. Other channels: &#x60;422 channel_not_supported&#x60;. On a PMS or direct booking it is recorded as the reason. | [optional] |
| **dry_run** | **Boolean** | &#x60;true&#x60;: change nothing anywhere and answer what would happen — where it would be cancelled (or the refusal it would get), the policy and the payout at stake. &#x60;hostPenalty&#x60; is always &#x60;null&#x60; (Airbnb does not preview the host penalty). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CancelReservationRequest.new(
  reason: null,
  scope: null,
  reason_code: null,
  dry_run: null
)
```

