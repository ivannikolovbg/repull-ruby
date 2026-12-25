# Repull::ReservationChannelDetailsAirbnb

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **exclusive_for_airbnb** | **Boolean** | &#x60;true&#x60; when the booked nights were held for Airbnb by Optimize for Airbnb when the booking arrived (closed on every other channel), &#x60;false&#x60; when they were not, &#x60;null&#x60; when not known (bookings made before Repull recorded it). See https://repull.dev/docs/channels/airbnb-optimize. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationChannelDetailsAirbnb.new(
  exclusive_for_airbnb: true
)
```

