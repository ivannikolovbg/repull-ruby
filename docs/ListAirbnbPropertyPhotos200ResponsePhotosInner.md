# Repull::ListAirbnbPropertyPhotos200ResponsePhotosInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **photo_id** | **String** |  | [optional] |
| **url** | **String** |  | [optional] |
| **collection** | **String** | &#x60;overview&#x60;: the property page&#39;s main gallery — its first photo is the cover. &#x60;additional&#x60;: further photos. | [optional] |
| **position** | **Integer** | 1-based position inside its collection. | [optional] |
| **caption** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListAirbnbPropertyPhotos200ResponsePhotosInner.new(
  photo_id: 2347154218,
  url: null,
  collection: null,
  position: null,
  caption: null
)
```

