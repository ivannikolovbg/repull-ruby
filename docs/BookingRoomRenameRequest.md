# Repull::BookingRoomRenameRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **unit_name_id** | **Integer** | Booking.com unit name id, from &#x60;GET …/rooms/{roomId}/names&#x60;. | [optional] |
| **name** | **String** | The exact text of a Booking.com unit name (case-insensitive), resolved to its id. | [optional] |
| **unit_type_id** | **Integer** | Change the room&#39;s unit type too (one of &#x60;unitTypes[].unitTypeId&#x60; from &#x60;GET …/rooms/{roomId}/names&#x60;). Needs a name of that type. The room&#39;s beds and sub-rooms stay as they are. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingRoomRenameRequest.new(
  unit_name_id: 865,
  name: One-Bedroom Apartment,
  unit_type_id: 29
)
```

