# Repull::GetBookingListingDetails200ResponseBooking

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **hotel_id** | **String** |  | [optional] |
| **room_id** | **String** | The Booking.com room the listing is mapped to. Null for a listing mapped to the property as a whole. | [optional] |
| **other_hotel_ids** | **Array&lt;String&gt;** | Other Booking.com properties this listing is published under (pass one as &#x60;?hotel_id&#x3D;&#x60;). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingDetails200ResponseBooking.new(
  listing_id: 30084,
  hotel_id: 17319836,
  room_id: 1731983601,
  other_hotel_ids: null
)
```

