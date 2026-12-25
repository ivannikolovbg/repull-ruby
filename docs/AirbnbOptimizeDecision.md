# Repull::AirbnbOptimizeDecision

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **activated** | **Boolean** | &#x60;true&#x60;: opted in. &#x60;false&#x60;: opted out. |  |
| **held_nights** | [**Array&lt;AirbnbOptimizePeriod&gt;**](AirbnbOptimizePeriod.md) | On an opt-in: the nights kept for Airbnb (sent to Airbnb, closed on the other channels during the booking period). |  |
| **excluded_nights** | **Array&lt;Date&gt;** | Nights you asked to keep open on the other channels. |  |
| **decided_at** | **Time** |  |  |
| **airbnb_status** | **String** | Whether Airbnb has the decision. &#x60;confirmed&#x60;: Airbnb has it. &#x60;retrying&#x60;: Airbnb could not be reached; Repull retries every hour. &#x60;rolled_back&#x60;: the opt-in was withdrawn because the nights could not be closed elsewhere. &#x60;failed&#x60; / &#x60;not_enabled&#x60;: Airbnb refused it. |  |
| **airbnb_error** | **String** | Why, when &#x60;airbnbStatus&#x60; is not &#x60;confirmed&#x60;. |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeDecision.new(
  activated: null,
  held_nights: null,
  excluded_nights: null,
  decided_at: null,
  airbnb_status: null,
  airbnb_error: null
)
```

