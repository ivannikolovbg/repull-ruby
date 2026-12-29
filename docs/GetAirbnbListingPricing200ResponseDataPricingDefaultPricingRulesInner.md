# Repull::GetAirbnbListingPricing200ResponseDataPricingDefaultPricingRulesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **rule_type** | **String** | &#x60;STAYED_AT_LEAST_X_DAYS&#x60; (length of stay), &#x60;BOOKED_WITHIN_AT_MOST_X_DAYS&#x60; (last minute), &#x60;BOOKED_BEYOND_AT_LEAST_X_DAYS&#x60; (early bird). | [optional] |
| **price_change** | **Float** | Negative &#x3D; discount. | [optional] |
| **threshold_one** | **Integer** | Nights (length of stay) or days before check-in. | [optional] |
| **price_change_type** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingPricing200ResponseDataPricingDefaultPricingRulesInner.new(
  rule_type: STAYED_AT_LEAST_X_DAYS,
  price_change: -15,
  threshold_one: 7,
  price_change_type: PERCENT
)
```

