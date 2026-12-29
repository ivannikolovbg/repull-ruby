# Repull::PromotionInput

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  |  |
| **type** | [**PromotionType**](PromotionType.md) |  |  |
| **name** | **String** | Booking.com and Expedia (required there; no \&quot;_\&quot;); only you see it. | [optional] |
| **discount_percent** | **Integer** | Booking.com and Expedia (1–75) — Airbnb sets its own rates. Limits per type are in the catalog. On an Expedia member-only deal it is the Blue tier (&#x60;rules.memberTiers&#x60;). | [optional] |
| **rules** | [**PromotionRules**](PromotionRules.md) |  | [optional] |
| **rate_plan_ids** | **Array&lt;String&gt;** | Expedia only: the rate plans the promotion covers (&#x60;GET /v1/listings/{id}/rate-plans&#x60;). Omitted: every rate plan of the property. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PromotionInput.new(
  channel: null,
  type: null,
  name: null,
  discount_percent: null,
  rules: null,
  rate_plan_ids: null
)
```

