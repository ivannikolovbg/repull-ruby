# Repull::GetExpediaProperty200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property** | [**ExpediaPropertySummary**](ExpediaPropertySummary.md) |  | [optional] |
| **room_types** | [**Array&lt;ExpediaPropertyDetailRoomTypesInner&gt;**](ExpediaPropertyDetailRoomTypesInner.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaProperty200Response.new(
  property: null,
  room_types: null,
  import_notice: null
)
```

