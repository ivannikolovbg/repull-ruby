# Repull::ExpediaPropertyDetail

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property** | [**ExpediaPropertySummary**](ExpediaPropertySummary.md) |  | [optional] |
| **room_types** | [**Array&lt;ExpediaPropertyDetailRoomTypesInner&gt;**](ExpediaPropertyDetailRoomTypesInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaPropertyDetail.new(
  property: null,
  room_types: null
)
```

