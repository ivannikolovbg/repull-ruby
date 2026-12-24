# Repull::ListingPhotosResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **photos** | [**Array&lt;ListingPhoto&gt;**](ListingPhoto.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingPhotosResponse.new(
  listing_id: null,
  photos: null,
  import_notice: null
)
```

