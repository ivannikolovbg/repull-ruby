# Repull::AirbnbOptimizeDecisionResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**AirbnbOptimizeDecisionResult**](AirbnbOptimizeDecisionResult.md) |  | [optional] |
| **warning** | **String** | Only on &#x60;202&#x60;: Airbnb has the opt-in, but the nights are not closed on every other channel yet. Repull keeps trying every hour. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeDecisionResponse.new(
  data: null,
  warning: null
)
```

