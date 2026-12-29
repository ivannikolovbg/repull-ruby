# Repull::PromotionAppliesTo

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **rooms** | **Array&lt;String&gt;** |  | [optional] |
| **rate_plans** | **Array&lt;String&gt;** | Expedia: the rate plan ids the promotion covers (&#x60;GET /v1/listings/{id}/rate-plans&#x60;). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PromotionAppliesTo.new(
  rooms: null,
  rate_plans: null
)
```

