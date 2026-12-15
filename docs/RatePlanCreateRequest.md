# Repull::RatePlanCreateRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  |  |
| **name** | **String** |  |  |
| **type** | **String** | Booking.com. Default: &#x60;derived&#x60; when &#x60;derived&#x60; is sent, else &#x60;standalone&#x60;. | [optional] |
| **derived** | [**RatePlanCreateRequestDerived**](RatePlanCreateRequestDerived.md) |  | [optional] |
| **meal_plan** | **String** |  | [optional] |
| **cancellation_policy** | **String** | Booking.com. Without it a plan uses its parent&#39;s (derived) or the calendar plan&#39;s policy. | [optional] |
| **listing_ids** | **Array&lt;Integer&gt;** | Booking.com: listings (rooms of the same property) to sell the plan on. Default: this listing. | [optional] |
| **property_id** | **String** | Booking.com Hotel ID, when the listing is on several. | [optional] |
| **base_rate** | **Float** | Expedia: the nightly rate. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanCreateRequest.new(
  channel: null,
  name: null,
  type: null,
  derived: null,
  meal_plan: null,
  cancellation_policy: null,
  listing_ids: null,
  property_id: null,
  base_rate: null
)
```

