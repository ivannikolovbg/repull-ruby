# Repull::AirbnbOptimizeDecisionRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **activated** | **Boolean** | &#x60;true&#x60; to opt in, &#x60;false&#x60; to opt out. |  |
| **exclusions** | [**Array&lt;AirbnbOptimizePeriod&gt;**](AirbnbOptimizePeriod.md) | Opt-in only: stay nights to keep open on your other channels. Each range must be inside the opportunity&#39;s &#x60;stayPeriod&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeDecisionRequest.new(
  activated: null,
  exclusions: null
)
```

