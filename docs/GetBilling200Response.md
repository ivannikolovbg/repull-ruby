# Repull::GetBilling200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **plan** | **String** |  | [optional] |
| **limits** | [**GetBilling200ResponseLimits**](GetBilling200ResponseLimits.md) |  | [optional] |
| **used** | [**GetBilling200ResponseUsed**](GetBilling200ResponseUsed.md) |  | [optional] |
| **resets_at** | **Time** |  | [optional] |
| **manage_url** | **String** |  | [optional] |
| **billing_unit** | **String** | What the plan counts: &#x60;listing&#x60; (each billable listing counts 1, the default) or &#x60;room&#x60; (for hotels that list room types as listings: each billable listing counts its rooms, at least 1). A sub-workspace follows the plan of the workspace that opened it. &#x60;null&#x60; if it could not be read. | [optional] |
| **billable** | [**GetBilling200ResponseBillable**](GetBilling200ResponseBillable.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBilling200Response.new(
  plan: starter,
  limits: null,
  used: null,
  resets_at: null,
  manage_url: https://repull.dev/dashboard/settings,
  billing_unit: null,
  billable: null
)
```

