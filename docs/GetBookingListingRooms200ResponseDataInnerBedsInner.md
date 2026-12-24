# Repull::GetBookingListingRooms200ResponseDataInnerBedsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** | The bed in Airbnb&#39;s words (the listing&#39;s vocabulary): single_bed, double_bed, queen_bed, king_bed, bunk_bed, sofa_bed, futon. | [optional] |
| **quantity** | **Integer** |  | [optional] |
| **bed_type_id** | **String** | Booking.com bed type id. | [optional] |
| **booking_type** | **String** | Booking.com&#39;s name: single_bed, double_bed, large_bed (King size, 151-180 cm), extra_large_double_bed (Super-king, 181-210 cm), bunk_bed, sofa_bed, futon_mat, double_bunk_bed. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingRooms200ResponseDataInnerBedsInner.new(
  type: queen_bed,
  quantity: 1,
  bed_type_id: 6,
  booking_type: large_bed
)
```

