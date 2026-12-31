# Repull::RatePlanCreateRequestDerived

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **parent_rate_plan_id** | **String** | An active standalone plan of the same property (Booking.com) or of the listing&#39;s room type (Expedia, &#x60;expedia:&lt;id&gt;&#x60;). |  |
| **adjust_percent** | **Float** | Price change against the parent in percent, not 0. Expedia: a discount only (below 0), within the limits Partner Central sets for the property. |  |
| **kind** | **String** | Expedia, required there: &#x60;non_refundable&#x60; (sold to every traveler, non-refundable) or &#x60;package&#x60; (sold only in Expedia packages, under the parent&#39;s policy). &#x60;cancellationPolicy: \&quot;non_refundable\&quot;&#x60; alone means &#x60;non_refundable&#x60;. | [optional] |
| **follows_restrictions** | **Boolean** | Expedia: always true. | [optional][default to true] |
| **follows_closed** | **Boolean** | Expedia: always true. | [optional][default to true] |
| **follows_cancellation_policy** | **Boolean** | Default: true without &#x60;cancellationPolicy&#x60;, false with one. Expedia: false for &#x60;non_refundable&#x60;, true for &#x60;package&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanCreateRequestDerived.new(
  parent_rate_plan_id: booking:69393571,
  adjust_percent: -10,
  kind: null,
  follows_restrictions: null,
  follows_closed: null,
  follows_cancellation_policy: null
)
```

