# Repull::ReservationCancelledPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **object** | [**ReservationWebhookObject**](ReservationWebhookObject.md) |  |  |
| **cancelled_at** | **Time** | When the cancellation was recorded. | [optional] |
| **cancelled_by** | **String** | Who initiated the cancellation. | [optional] |
| **reason** | **String** | Free-form cancellation reason from the source channel, if available. | [optional] |
| **cancelled_in** | **String** | Where it was cancelled. &#x60;repull&#x60;: in Repull (API or dashboard). For a channel booking cancelled with &#x60;scope: \&quot;repull\&quot;&#x60; the channel still holds the booking until it processes the cancellation. &#x60;channel&#x60;: the channel (or PMS) cancelled it and the sync brought it in, including, once, the channel catching up with an earlier &#x60;repull&#x60; cancellation. Absent on events from before this field existed. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationCancelledPayload.new(
  object: null,
  cancelled_at: 2026-05-01T14:00Z,
  cancelled_by: guest,
  reason: guest_requested,
  cancelled_in: channel
)
```

