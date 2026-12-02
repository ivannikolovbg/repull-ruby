# Repull::ExpediaRoomTypeInput

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **room_type_id** | **String** | Update this room type; omit to create one. | [optional] |
| **room_type** | **String** | apartment, bungalow, cabin, chalet, condo, cottage, duplex, house, loft, penthouse, room, studio, studio_suite, suite, townhome, villa (and the hotel room types: single_room, double_room, twin_room, double_or_twin_room, triple_room, quadruple_room…). | [optional][default to &#39;condo&#39;] |
| **units** | **Integer** | How many identical units this room type sells. Each maps to one of your listings. |  |
| **bedrooms** | **Integer** |  | [optional][default to 1] |
| **living_rooms** | **Integer** |  | [optional][default to 0] |
| **max_occupancy** | **Integer** |  |  |
| **base_rate** | **Float** | Nightly base rate in the property&#39;s currency. Once sync is on, the mapped listings&#39; prices replace it night by night. | [optional] |
| **spaces** | [**Array&lt;ExpediaRoomTypeInputSpacesInner&gt;**](ExpediaRoomTypeInputSpacesInner.md) | Rooms and their beds. |  |
| **amenities** | **Hash&lt;String, Array&lt;ExpediaRoomTypeInputAmenitiesValueInner&gt;&gt;** | Room amenities by Partner Central group (&#x60;bathroom-pco&#x60;, &#x60;kitchen-pco&#x60;, &#x60;climateControl-pco&#x60;, &#x60;roomView-pco&#x60;, …). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaRoomTypeInput.new(
  room_type_id: null,
  room_type: null,
  units: null,
  bedrooms: null,
  living_rooms: null,
  max_occupancy: null,
  base_rate: null,
  spaces: null,
  amenities: null
)
```

