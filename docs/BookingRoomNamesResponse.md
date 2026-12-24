# Repull::BookingRoomNamesResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **hotel_id** | **String** | Booking.com hotel id of the room. | [optional] |
| **listing_id** | **String** | Repull listing id echoed back. | [optional] |
| **room_id** | **String** | Booking.com room id. | [optional] |
| **room_name** | **String** | The room&#39;s name on Booking.com now. | [optional] |
| **unit_name_id** | **String** |  | [optional] |
| **unit_type_id** | **String** | The room&#39;s unit type. | [optional] |
| **unit_type_name** | **String** |  | [optional] |
| **bedrooms** | **Integer** | Bedrooms of the room on Booking.com. Names that state another bedroom count are left out. | [optional] |
| **names_for_unit_type_id** | **String** | The unit type &#x60;names&#x60; belongs to: the room&#39;s own, or &#x60;?unitTypeId&#x3D;&#x60;. | [optional] |
| **names** | [**Array&lt;BookingRoomNamesResponseNamesInner&gt;**](BookingRoomNamesResponseNamesInner.md) |  | [optional] |
| **unit_types** | [**Array&lt;BookingRoomNamesResponseUnitTypesInner&gt;**](BookingRoomNamesResponseUnitTypesInner.md) | The unit types a room can be given, for &#x60;unitTypeId&#x60;. | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingRoomNamesResponse.new(
  hotel_id: null,
  listing_id: null,
  room_id: null,
  room_name: Apartment,
  unit_name_id: 9,
  unit_type_id: 1,
  unit_type_name: Apartment,
  bedrooms: 1,
  names_for_unit_type_id: 1,
  names: null,
  unit_types: null,
  import_notice: null
)
```

