# Repull::UpdateAirbnbListingFees200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **fees** | [**Array&lt;GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner&gt;**](GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner.md) | The listing&#39;s fees as Airbnb holds them after the write (read back from Airbnb). |  |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbListingFees200Response.new(
  listing_id: 98765,
  fees: null
)
```

