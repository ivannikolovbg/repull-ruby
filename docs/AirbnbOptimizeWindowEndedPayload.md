# Repull::AirbnbOptimizeWindowEndedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **object** | [**AirbnbOptimizeWindowObject**](AirbnbOptimizeWindowObject.md) |  |  |
| **reason** | **String** | &#x60;booking_period_over&#x60;: the booking period ended. &#x60;opted_out&#x60;: the host opted out. &#x60;opportunity_gone&#x60;: Airbnb withdrew the opportunity. &#x60;opportunity_changed&#x60; / &#x60;redecided&#x60;: replaced by a new hold (a &#x60;window_started&#x60; for it follows when it is in force). &#x60;rolled_back&#x60;: the opt-in was withdrawn. |  |
| **ended_at** | **Time** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeWindowEndedPayload.new(
  object: null,
  reason: null,
  ended_at: null
)
```

