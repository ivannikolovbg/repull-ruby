# Repull::RatePlanCreateRequestDerived

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **parent_rate_plan_id** | **String** | An active standalone plan of the same property. |  |
| **adjust_percent** | **Float** | Price change against the parent in percent, not 0. |  |
| **follows_restrictions** | **Boolean** |  | [optional][default to true] |
| **follows_closed** | **Boolean** |  | [optional][default to true] |
| **follows_cancellation_policy** | **Boolean** | Default: true without &#x60;cancellationPolicy&#x60;, false with one. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanCreateRequestDerived.new(
  parent_rate_plan_id: booking:69393571,
  adjust_percent: -10,
  follows_restrictions: null,
  follows_closed: null,
  follows_cancellation_policy: null
)
```

