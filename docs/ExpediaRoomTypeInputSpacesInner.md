# Repull::ExpediaRoomTypeInputSpacesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **space** | **String** | &#x60;Bedroom&#x60; or &#x60;LivingRoom&#x60;. |  |
| **number** | **Integer** |  | [optional][default to 1] |
| **beds** | [**Array&lt;ExpediaRoomTypeInputSpacesInnerBedsInner&gt;**](ExpediaRoomTypeInputSpacesInnerBedsInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaRoomTypeInputSpacesInner.new(
  space: Bedroom,
  number: null,
  beds: null
)
```

