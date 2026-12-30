# Repull::RatePlanUpdateRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** |  | [optional] |
| **derived** | [**RatePlanUpdateRequestDerived**](RatePlanUpdateRequestDerived.md) |  | [optional] |
| **meal_plan** | **String** |  | [optional] |
| **cancellation_policy** | **String** |  | [optional] |
| **listing_ids** | **Array&lt;Integer&gt;** | The full set of listings to sell the plan on. | [optional] |
| **active** | **Boolean** | &#x60;false&#x60; deactivates, &#x60;true&#x60; reactivates. | [optional] |
| **property_id** | **String** |  | [optional] |
| **pricing_type** | **String** | Booking.com: switch every room-rate of the plan to this pricing type. **Booking.com removes the existing prices of each room-rate that changes type** — send &#x60;confirm: true&#x60;, then send the prices again. &#x60;obp&#x60; and &#x60;los&#x60; work only where Booking.com has enabled them for the property. | [optional] |
| **max_occupancy** | **Integer** | With &#x60;pricingType: \&quot;rlo\&quot;&#x60; only: the occupancy the single price is for (at most the room&#39;s max adults). Default: the room&#39;s max adults. | [optional] |
| **confirm** | **Boolean** | Required as &#x60;true&#x60; with a &#x60;pricingType&#x60; that changes a room-rate: you accept that Booking.com removes its prices. Without it the request is refused with &#x60;422 confirmation_required&#x60; and nothing is sent. Expedia: required as &#x60;true&#x60; with a derived plan&#39;s new &#x60;adjustPercent&#x60; while other plans of the same kind on the room type use the old one (Partner Central moves them all). | [optional] |
| **occupancy_rules** | [**RatePlanUpdateRequestOccupancyRules**](RatePlanUpdateRequestOccupancyRules.md) |  | [optional] |
| **verify** | **Boolean** | With &#x60;occupancyRules&#x60;: read the rules back off Booking.com. | [optional][default to true] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanUpdateRequest.new(
  name: null,
  derived: null,
  meal_plan: null,
  cancellation_policy: null,
  listing_ids: null,
  active: null,
  property_id: null,
  pricing_type: standard,
  max_occupancy: 2,
  confirm: null,
  occupancy_rules: null,
  verify: null
)
```

