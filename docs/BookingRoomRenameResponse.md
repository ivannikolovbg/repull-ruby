# Repull::BookingRoomRenameResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **hotel_id** | **String** | Booking.com hotel id of the room. | [optional] |
| **listing_id** | **String** | Repull listing id echoed back. | [optional] |
| **room_id** | **String** | Booking.com room id. | [optional] |
| **room_name** | **String** | The name Booking.com now shows for the room. | [optional] |
| **unit_name_id** | **String** | Booking.com unit name id of &#x60;roomName&#x60;. | [optional] |
| **unit_type_id** | **String** | Booking.com unit type id of the room. | [optional] |
| **unit_type_name** | **String** |  | [optional] |
| **bedrooms** | **Integer** | Bedrooms of the room on Booking.com. | [optional] |
| **changed** | **Boolean** | &#x60;false&#x60; when the room already had this name and type; nothing was sent to Booking.com. | [optional] |
| **stored** | **Boolean** | Repull&#39;s stored copy of the room was updated, so &#x60;GET …/rooms&#x60; shows the new name. | [optional] |
| **previous** | [**BookingRoomRenameResponsePrevious**](BookingRoomRenameResponsePrevious.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingRoomRenameResponse.new(
  hotel_id: null,
  listing_id: null,
  room_id: null,
  room_name: One-Bedroom Apartment,
  unit_name_id: 865,
  unit_type_id: 1,
  unit_type_name: Apartment,
  bedrooms: 1,
  changed: null,
  stored: null,
  previous: null
)
```

