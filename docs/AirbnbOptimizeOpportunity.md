# Repull::AirbnbOptimizeOpportunity

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Airbnb&#39;s id for the opportunity. Pass it as &#x60;{opportunityId}&#x60;. |  |
| **listing_id** | **String** |  |  |
| **airbnb_listing_id** | **String** |  |  |
| **state** | **String** | &#x60;open&#x60;: no decision yet. &#x60;opted_in&#x60; / &#x60;opted_out&#x60;: the latest decision. &#x60;expired&#x60;: the booking period is over. &#x60;gone&#x60;: Airbnb withdrew it. |  |
| **booking_period** | [**AirbnbOptimizePeriod**](AirbnbOptimizePeriod.md) | When guests book: while today is inside it, the held stay nights sell on Airbnb only. |  |
| **stay_period** | [**AirbnbOptimizePeriod**](AirbnbOptimizePeriod.md) | The nights Airbnb offers to optimize. |  |
| **updated_at** | **Time** | When Airbnb last changed the opportunity. |  |
| **gone_at** | **Time** | When Airbnb withdrew it. |  |
| **decision** | [**AirbnbOptimizeDecision**](AirbnbOptimizeDecision.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeOpportunity.new(
  id: f7d9c2a4-5b1e-4f0a-9c3d-2e8b6a1f4d70,
  listing_id: 12345,
  airbnb_listing_id: 1234567890123456789,
  state: null,
  booking_period: null,
  stay_period: null,
  updated_at: null,
  gone_at: null,
  decision: null
)
```

