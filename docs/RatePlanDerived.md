# Repull::RatePlanDerived

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **parent_rate_plan_id** | **String** |  | [optional] |
| **adjust_percent** | **Float** | Price change against the parent in percent (-10 &#x3D; 10% cheaper). | [optional] |
| **follows_restrictions** | **Boolean** |  | [optional] |
| **follows_closed** | **Boolean** |  | [optional] |
| **follows_cancellation_policy** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanDerived.new(
  parent_rate_plan_id: booking:69393571,
  adjust_percent: -10,
  follows_restrictions: null,
  follows_closed: null,
  follows_cancellation_policy: null
)
```

