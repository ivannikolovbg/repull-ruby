# Repull::GetBookingListingRooms200ResponseDataInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **room_number** | **Integer** | Position among the rooms of the same type, as on Airbnb. | [optional] |
| **room_type** | **String** | &#x60;bedroom&#x60;, &#x60;living_room&#x60;, or &#x60;studio&#x60; (the one room of a single-room unit type). | [optional] |
| **booking_type** | **String** |  | [optional] |
| **beds** | [**Array&lt;GetBookingListingRooms200ResponseDataInnerBedsInner&gt;**](GetBookingListingRooms200ResponseDataInnerBedsInner.md) | The default bed setup. | [optional] |
| **alternative_beds** | **Array&lt;Array&lt;GetBookingListingRooms200ResponseDataInnerBedsInner&gt;&gt;** | Other bed setups Booking.com offers for the room. Absent when there is one. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingRooms200ResponseDataInner.new(
  room_number: 1,
  room_type: bedroom,
  booking_type: BEDROOM_SUBROOM,
  beds: null,
  alternative_beds: null
)
```

