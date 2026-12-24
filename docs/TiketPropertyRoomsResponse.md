# Repull::TiketPropertyRoomsResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  |  |
| **rooms** | [**Array&lt;TiketRoom&gt;**](TiketRoom.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::TiketPropertyRoomsResponse.new(
  property_id: null,
  rooms: null,
  import_notice: null
)
```

