# Repull::ConfirmReservation200ResponseChannels

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **closed_on** | **Array&lt;String&gt;** | Channels that accepted the update. | [optional] |
| **not_closed_on** | [**Array&lt;CancelReservation200ResponseChannelBookingNotReleasedOnInner&gt;**](CancelReservation200ResponseChannelBookingNotReleasedOnInner.md) | Channels that did not accept the update. Retry with &#x60;PUT /v1/availability/{listingId}&#x60;. | [optional] |
| **note** | **String** | Present when no channel was updated: none is connected, or the stay is in the past. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ConfirmReservation200ResponseChannels.new(
  closed_on: [&quot;airbnb&quot;,&quot;booking&quot;,&quot;vrbo&quot;],
  not_closed_on: null,
  note: null
)
```

