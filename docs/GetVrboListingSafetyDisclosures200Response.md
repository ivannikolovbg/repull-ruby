# Repull::GetVrboListingSafetyDisclosures200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**GetVrboListingSafetyDisclosures200ResponseData**](GetVrboListingSafetyDisclosures200ResponseData.md) |  |  |
| **data_freshness** | [**GetVrboListingAdditionalInfo200ResponseDataFreshness**](GetVrboListingAdditionalInfo200ResponseDataFreshness.md) |  |  |
| **vrbo_listing_number** | **String** | The Vrbo listing number this is about. |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetVrboListingSafetyDisclosures200Response.new(
  data: null,
  data_freshness: null,
  vrbo_listing_number: null,
  import_notice: null
)
```

