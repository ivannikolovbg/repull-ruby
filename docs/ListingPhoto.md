# Repull::ListingPhoto

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **url** | **String** | Public URL for the photo. | [optional] |
| **path** | **String** | Storage path — pass to &#x60;DELETE /v1/listings/{id}/photos&#x60; to remove this photo. | [optional] |
| **size** | **Integer** | File size in bytes. | [optional] |
| **room_id** | **Integer** | The listing room this photo is in, when the file is one of the listing&#39;s photos (&#x60;PUT /v1/listings/{id}/content&#x60; &#x60;photos&#x60;); else &#x60;null&#x60;. | [optional] |
| **tags** | **Array&lt;String&gt;** | The photo&#39;s channel-neutral tags, when the file is one of the listing&#39;s photos and has tags; else &#x60;null&#x60;. | [optional] |
| **created_at** | **Time** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingPhoto.new(
  url: null,
  path: null,
  size: null,
  room_id: 7101,
  tags: [&quot;exterior&quot;],
  created_at: null
)
```

