# Repull::GetListingSettings200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **connected_channels** | **Array&lt;String&gt;** |  |  |
| **settings** | [**GetListingSettings200ResponseSettings**](GetListingSettings200ResponseSettings.md) |  |  |
| **channels** | [**GetListingSettings200ResponseChannels**](GetListingSettings200ResponseChannels.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetListingSettings200Response.new(
  listing_id: 12345,
  connected_channels: null,
  settings: null,
  channels: null
)
```

