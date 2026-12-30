# Repull::RatePlanUpdateRequestDerived

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **parent_rate_plan_id** | **String** |  | [optional] |
| **adjust_percent** | **Float** |  | [optional] |
| **kind** | **String** |  | [optional] |
| **follows_restrictions** | **Boolean** |  | [optional] |
| **follows_closed** | **Boolean** |  | [optional] |
| **follows_cancellation_policy** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanUpdateRequestDerived.new(
  parent_rate_plan_id: null,
  adjust_percent: null,
  kind: null,
  follows_restrictions: null,
  follows_closed: null,
  follows_cancellation_policy: null
)
```

