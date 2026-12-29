# Repull::CreateSeasonalRuleGroupRequestPricingRulesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **rule_type** | **String** | &#x60;SEASONAL_ADJUSTMENT&#x60; raises or lowers the nightly price on the dates; &#x60;STAYED_AT_LEAST_X_DAYS&#x60; long-stay discount (supersedes weekly/monthly); &#x60;BOOKED_WITHIN_AT_MOST_X_DAYS&#x60; last minute; &#x60;BOOKED_BEYOND_AT_LEAST_X_DAYS&#x60; early bird. |  |
| **price_change** | **Float** | Negative lowers the price, positive raises it. |  |
| **price_change_type** | **String** | As in Airbnb&#39;s examples, &#x60;PERCENT&#x60;. Not a closed list: Repull passes the value to Airbnb, which refuses one it does not take (&#x60;422 airbnb_rejected&#x60;). |  |
| **threshold_one** | **Integer** | Nights (length of stay) or days before check-in, per &#x60;ruleType&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CreateSeasonalRuleGroupRequestPricingRulesInner.new(
  rule_type: null,
  price_change: -15,
  price_change_type: PERCENT,
  threshold_one: 60
)
```

