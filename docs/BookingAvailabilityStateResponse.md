# Repull::BookingAvailabilityStateResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Booking.com hotel/property id echoed back. | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingAvailabilityStateResponse.new(
  property_id: null,
  import_notice: null
)
```

