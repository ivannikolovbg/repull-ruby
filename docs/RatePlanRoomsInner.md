# Repull::RatePlanRoomsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **room_id** | **String** |  | [optional] |
| **sellable** | **Boolean** | The channel sells this plan on this room now. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanRoomsInner.new(
  listing_id: null,
  room_id: null,
  sellable: null
)
```

