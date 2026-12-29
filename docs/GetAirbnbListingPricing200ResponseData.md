# Repull::GetAirbnbListingPricing200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **model** | [**GetAirbnbListingPricing200ResponseDataModel**](GetAirbnbListingPricing200ResponseDataModel.md) |  |  |
| **pricing** | [**GetAirbnbListingPricing200ResponseDataPricing**](GetAirbnbListingPricing200ResponseDataPricing.md) |  |  |
| **fees** | [**Array&lt;GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner&gt;**](GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner.md) |  |  |
| **taxes** | [**Array&lt;GetAirbnbListingPricing200ResponseDataTaxesInner&gt;**](GetAirbnbListingPricing200ResponseDataTaxesInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingPricing200ResponseData.new(
  model: null,
  pricing: null,
  fees: null,
  taxes: null
)
```

