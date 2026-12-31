# Repull::AirbnbOptimizeDecisionResult

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **opportunity_id** | **String** |  |  |
| **activated** | **Boolean** |  |  |
| **decision** | [**AirbnbOptimizeDecision**](AirbnbOptimizeDecision.md) |  |  |
| **held_nights** | [**Array&lt;AirbnbOptimizePeriod&gt;**](AirbnbOptimizePeriod.md) | The nights kept for Airbnb. |  |
| **excluded_nights** | **Array&lt;Date&gt;** |  |  |
| **declined_nights** | [**Array&lt;AirbnbOptimizeDeclinedNight&gt;**](AirbnbOptimizeDeclinedNight.md) | Stay nights not kept for Airbnb, and why. |  |
| **airbnb_status** | **String** |  |  |
| **airbnb_error** | **String** |  |  |
| **holds** | [**Array&lt;AirbnbOptimizeHold&gt;**](AirbnbOptimizeHold.md) | The listing&#39;s active holds after the decision. |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeDecisionResult.new(
  listing_id: 12345,
  opportunity_id: null,
  activated: null,
  decision: null,
  held_nights: null,
  excluded_nights: null,
  declined_nights: null,
  airbnb_status: null,
  airbnb_error: null,
  holds: null
)
```

