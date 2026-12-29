# Repull::GetAirbnbListingFees200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner&gt;**](GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner.md) |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingFees200Response.new(
  data: null,
  data_freshness: null,
  import_notice: null
)
```

