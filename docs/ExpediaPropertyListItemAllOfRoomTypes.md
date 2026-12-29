# Repull::ExpediaPropertyListItemAllOfRoomTypes

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **room_type_id** | **String** |  |  |
| **name** | **String** |  |  |
| **units** | **Integer** | Partner Central&#39;s count for the room type, else the listings mapped as its units. &#x60;null&#x60; only when neither is known. |  |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaPropertyListItemAllOfRoomTypes.new(
  room_type_id: 800000001,
  name: Studio,
  units: 1
)
```

