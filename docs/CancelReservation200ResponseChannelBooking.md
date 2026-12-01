# Repull::CancelReservation200ResponseChannelBooking

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** | The booking&#39;s own channel, which still holds it: &#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;vrbo&#x60;, &#x60;tiket&#x60;, …. | [optional] |
| **still_on_channel** | **Boolean** | The booking is NOT cancelled on its channel. The channel keeps those nights closed until it processes the cancellation; then &#x60;reservation.cancelled&#x60; fires again with &#x60;cancelledIn: \&quot;channel\&quot;&#x60;. | [optional] |
| **released_on** | **Array&lt;String&gt;** | The other channels the nights were reopened on. | [optional] |
| **not_released_on** | [**Array&lt;CancelReservation200ResponseChannelBookingNotReleasedOnInner&gt;**](CancelReservation200ResponseChannelBookingNotReleasedOnInner.md) | Other channels that did not accept the update. Retry with &#x60;PUT /v1/availability/{listingId}&#x60;. | [optional] |
| **note** | **String** | Present when no other channel was updated: none is connected, or the stay is in the past. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CancelReservation200ResponseChannelBooking.new(
  channel: vrbo,
  still_on_channel: null,
  released_on: [&quot;airbnb&quot;,&quot;booking&quot;],
  not_released_on: null,
  note: null
)
```

