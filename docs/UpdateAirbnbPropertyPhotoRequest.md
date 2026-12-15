# Repull::UpdateAirbnbPropertyPhotoRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **photo_id** | **String** | &#x60;photoId&#x60; from &#x60;GET /photos&#x60;. |  |
| **caption** | **String** |  | [optional] |
| **collection** | **String** |  | [optional] |
| **position** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbPropertyPhotoRequest.new(
  photo_id: null,
  caption: null,
  collection: null,
  position: null
)
```

