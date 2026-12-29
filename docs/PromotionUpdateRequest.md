# Repull::PromotionUpdateRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** |  | [optional] |
| **discount_percent** | **Integer** |  | [optional] |
| **rules** | [**PromotionRules**](PromotionRules.md) |  | [optional] |
| **confirm_shared** | **Boolean** | Required when the promotion also covers other listings’ rooms — the change applies to them too. | [optional] |
| **rate_plan_ids** | **Array&lt;String&gt;** | Expedia only: the rate plans the promotion covers. | [optional] |
| **active** | **Boolean** | Expedia only: &#x60;false&#x60; pauses the promotion (how Expedia ends one), &#x60;true&#x60; resumes it. Can be sent alone, or with the changes. | [optional] |
| **blackout_dates** | [**PromotionBlackoutDatesChange**](PromotionBlackoutDatesChange.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PromotionUpdateRequest.new(
  name: null,
  discount_percent: null,
  rules: null,
  confirm_shared: null,
  rate_plan_ids: null,
  active: null,
  blackout_dates: null
)
```

