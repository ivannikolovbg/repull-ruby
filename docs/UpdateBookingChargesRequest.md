# Repull::UpdateBookingChargesRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Booking.com hotel/property id. |  |
| **charges** | [**UpdateBookingChargesRequestCharges**](UpdateBookingChargesRequestCharges.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::UpdateBookingChargesRequest.new(
  property_id: null,
  charges: null
)
```

