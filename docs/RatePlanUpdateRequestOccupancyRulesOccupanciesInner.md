# Repull::RatePlanUpdateRequestOccupancyRulesOccupanciesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **persons** | **Integer** |  |  |
| **additional** | **Float** | Signed amount added to the full-occupancy price, in the rate plan&#39;s currency (&#x60;-10&#x60; &#x3D; 10 less). | [optional] |
| **percentage** | **Float** | Signed percent change (&#x60;-10&#x60; &#x3D; 10% less). Send &#x60;additional&#x60; or &#x60;percentage&#x60;, not both. | [optional] |
| **round** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanUpdateRequestOccupancyRulesOccupanciesInner.new(
  persons: null,
  additional: null,
  percentage: null,
  round: null
)
```

