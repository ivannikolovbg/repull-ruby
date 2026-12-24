# Repull::GetBookingListingDetails200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **interior_size** | [**GetBookingListingDetails200ResponseDataInteriorSize**](GetBookingListingDetails200ResponseDataInteriorSize.md) |  | [optional] |
| **floors** | **Array&lt;Integer&gt;** | The floors the unit is on (0 &#x3D; ground floor); empty when Booking.com has none. | [optional] |
| **unit_type_id** | **String** | Booking.com unit type of the room. | [optional] |
| **unit_name_id** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingDetails200ResponseData.new(
  interior_size: null,
  floors: null,
  unit_type_id: null,
  unit_name_id: null
)
```

