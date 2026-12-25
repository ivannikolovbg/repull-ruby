# Repull::UpdateListingSettings200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **channels** | [**UpdateListingSettings200ResponseChannels**](UpdateListingSettings200ResponseChannels.md) |  |  |
| **listing** | [**UpdateListingSettings200ResponseListing**](UpdateListingSettings200ResponseListing.md) |  |  |
| **settings** | [**UpdateListingSettings200ResponseSettings**](UpdateListingSettings200ResponseSettings.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingSettings200Response.new(
  listing_id: 43939,
  channels: null,
  listing: null,
  settings: null
)
```

