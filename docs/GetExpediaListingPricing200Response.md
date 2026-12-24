# Repull::GetExpediaListingPricing200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **channel** | **String** |  | [optional] |
| **expedia** | [**GetExpediaListingAvailability200ResponseExpedia**](GetExpediaListingAvailability200ResponseExpedia.md) |  | [optional] |
| **currency** | **String** |  | [optional] |
| **range** | [**GetVrboListingAvailability200ResponseRange**](GetVrboListingAvailability200ResponseRange.md) |  | [optional] |
| **days** | [**Array&lt;GetExpediaListingPricing200ResponseDaysInner&gt;**](GetExpediaListingPricing200ResponseDaysInner.md) |  | [optional] |
| **coverage** | [**GetExpediaListingAvailability200ResponseCoverage**](GetExpediaListingAvailability200ResponseCoverage.md) |  | [optional] |
| **warning** | **String** |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaListingPricing200Response.new(
  listing_id: null,
  channel: null,
  expedia: null,
  currency: null,
  range: null,
  days: null,
  coverage: null,
  warning: null,
  import_notice: null
)
```

