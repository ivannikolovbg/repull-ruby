# Repull::UpdateBookingListingRoomsRequestRoomsInnerBedsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** | Airbnb&#39;s bed words (single_bed, twin_bed, double_bed, full_bed, queen_bed, king_bed, bunk_bed, sofa_bed, couch, futon) or Booking.com&#39;s (large_bed, extra_large_double_bed, futon_mat). Send this or &#x60;bed_type_id&#x60;. | [optional] |
| **bed_type_id** | **Integer** | Booking.com bed type id instead of &#x60;type&#x60;. | [optional] |
| **quantity** | **Integer** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::UpdateBookingListingRoomsRequestRoomsInnerBedsInner.new(
  type: queen_bed,
  bed_type_id: null,
  quantity: null
)
```

