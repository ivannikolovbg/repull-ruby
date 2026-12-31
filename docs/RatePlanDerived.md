# Repull::RatePlanDerived

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **parent_rate_plan_id** | **String** |  | [optional] |
| **adjust_percent** | **Float** | Price change against the parent in percent (-10 &#x3D; 10% cheaper). | [optional] |
| **kind** | **String** | Expedia: which kind of derived plan Partner Central made — &#x60;non_refundable&#x60; (sold to every traveler, non-refundable) or &#x60;package&#x60; (sold only in Expedia packages). Null on Booking.com. | [optional] |
| **follows_restrictions** | **Boolean** |  | [optional] |
| **follows_closed** | **Boolean** |  | [optional] |
| **follows_cancellation_policy** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanDerived.new(
  parent_rate_plan_id: booking:69393571,
  adjust_percent: -10,
  kind: null,
  follows_restrictions: null,
  follows_closed: null,
  follows_cancellation_policy: null
)
```

