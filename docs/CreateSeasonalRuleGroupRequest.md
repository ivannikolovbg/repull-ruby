# Repull::CreateSeasonalRuleGroupRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **title** | **String** | Shown on the host&#39;s Airbnb multi-calendar together with &#x60;color&#x60;. If either is &#x60;null&#x60; the group is not shown there, but it still applies. | [optional] |
| **color** | **Integer** | 0 Red, 1 Brown, 2 Orange, 3 Yellow, 4 Green, 5 Blue, 6 Purple, 7 Pink. | [optional] |
| **pricing_rules** | [**Array&lt;CreateSeasonalRuleGroupRequestPricingRulesInner&gt;**](CreateSeasonalRuleGroupRequestPricingRulesInner.md) | The group&#39;s pricing rules. Of several rules of the same &#x60;ruleType&#x60;, Airbnb applies only the last one. On &#x60;pricingModel&#x3D;los&#x60; only &#x60;BOOKED_WITHIN_AT_MOST_X_DAYS&#x60; and &#x60;BOOKED_BEYOND_AT_LEAST_X_DAYS&#x60; are accepted. Last-minute rules do not stack with length-of-stay rules. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CreateSeasonalRuleGroupRequest.new(
  title: Christmas week,
  color: 0,
  pricing_rules: null
)
```

