# Repull::GetVrboListingCancellation200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**GetVrboListingCancellation200ResponseData**](GetVrboListingCancellation200ResponseData.md) |  |  |
| **data_freshness** | [**GetVrboListingAdditionalInfo200ResponseDataFreshness**](GetVrboListingAdditionalInfo200ResponseDataFreshness.md) |  |  |
| **vrbo_listing_number** | **String** | The Vrbo listing number this is about. |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetVrboListingCancellation200Response.new(
  data: null,
  data_freshness: null,
  vrbo_listing_number: null,
  import_notice: null
)
```

