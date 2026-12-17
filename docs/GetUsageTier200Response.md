# Repull::GetUsageTier200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **tier** | **String** |  | [optional] |
| **limits** | [**GetUsageTier200ResponseLimits**](GetUsageTier200ResponseLimits.md) |  | [optional] |
| **used** | [**GetUsageTier200ResponseUsed**](GetUsageTier200ResponseUsed.md) |  | [optional] |
| **remaining** | [**GetUsageTier200ResponseRemaining**](GetUsageTier200ResponseRemaining.md) |  | [optional] |
| **daily_resets_at** | **Time** |  | [optional] |
| **resets_at** | **Time** |  | [optional] |
| **billing_unit** | **String** | What the plan counts: &#x60;listing&#x60; (each billable listing counts 1, the default) or &#x60;room&#x60; (for hotels that list room types as listings: each billable listing counts its rooms, at least 1). A sub-workspace follows the plan of the workspace that opened it. &#x60;null&#x60; if it could not be read. | [optional] |
| **billable** | [**GetUsageTier200ResponseBillable**](GetUsageTier200ResponseBillable.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetUsageTier200Response.new(
  tier: null,
  limits: null,
  used: null,
  remaining: null,
  daily_resets_at: null,
  resets_at: null,
  billing_unit: null,
  billable: null
)
```

