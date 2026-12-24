# Repull::ListAirbnbPropertyPhotos200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  | [optional] |
| **photos** | [**Array&lt;ListAirbnbPropertyPhotos200ResponsePhotosInner&gt;**](ListAirbnbPropertyPhotos200ResponsePhotosInner.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListAirbnbPropertyPhotos200Response.new(
  property_id: null,
  photos: null,
  import_notice: null
)
```

