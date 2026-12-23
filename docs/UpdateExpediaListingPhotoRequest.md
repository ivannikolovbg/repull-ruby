# Repull::UpdateExpediaListingPhotoRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **photo_id** | **String** |  |  |
| **caption** | **String** |  | [optional] |
| **label** | **String** |  | [optional] |
| **room_type_ids** | **Array&lt;String&gt;** |  | [optional] |
| **room_cover** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingPhotoRequest.new(
  photo_id: null,
  caption: null,
  label: null,
  room_type_ids: null,
  room_cover: null
)
```

