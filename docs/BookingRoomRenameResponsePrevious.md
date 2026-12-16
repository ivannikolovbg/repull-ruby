# Repull::BookingRoomRenameResponsePrevious

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **room_name** | **String** |  | [optional] |
| **unit_name_id** | **String** |  | [optional] |
| **unit_type_id** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingRoomRenameResponsePrevious.new(
  room_name: Apartment,
  unit_name_id: 9,
  unit_type_id: 1
)
```

