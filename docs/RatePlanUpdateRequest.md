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
  property_id: null
)
```

