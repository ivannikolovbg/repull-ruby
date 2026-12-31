# Repull::AirbnbOptimizeWindowObject

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The hold id (&#x60;holds[].id&#x60;). |  |
| **listing_id** | **String** |  |  |
| **opportunity_id** | **String** |  |  |
| **channel** | **String** | The channel the nights sell on during the window. |  |
| **nights** | [**AirbnbOptimizePeriod**](AirbnbOptimizePeriod.md) |  |  |
| **booking_period** | [**AirbnbOptimizePeriod**](AirbnbOptimizePeriod.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeWindowObject.new(
  id: 812,
  listing_id: 12345,
  opportunity_id: null,
  channel: null,
  nights: null,
  booking_period: null
)
```

