# Repull::GetListingQuality200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **channels** | [**GetListingQuality200ResponseChannels**](GetListingQuality200ResponseChannels.md) |  |  |
| **not_connected** | **Array&lt;String&gt;** | Channels this listing is not connected to. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetListingQuality200Response.new(
  listing_id: 30084,
  channels: null,
  not_connected: null
)
```

