# Repull::RatePlanUpdateRequestOccupancyRules

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **leading_occupancy** | **Integer** | The guest count the nightly price is for: the rate plan&#39;s &#x60;maxPersons&#x60;. Any other value is refused, because Booking.com would drop every nightly price on the rate plan. |  |
| **occupancies** | [**Array&lt;RatePlanUpdateRequestOccupancyRulesOccupanciesInner&gt;**](RatePlanUpdateRequestOccupancyRulesOccupanciesInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanUpdateRequestOccupancyRules.new(
  leading_occupancy: null,
  occupancies: null
)
```

