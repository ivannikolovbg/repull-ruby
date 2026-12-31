# Repull::AirbnbOptimizeHold

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |
| **listing_id** | **String** |  |  |
| **opportunity_id** | **String** |  |  |
| **exclusive_channel** | **String** |  |  |
| **nights** | [**AirbnbOptimizePeriod**](AirbnbOptimizePeriod.md) |  |  |
| **booking_period** | [**AirbnbOptimizePeriod**](AirbnbOptimizePeriod.md) |  |  |
| **status** | **String** |  |  |
| **in_force** | **Boolean** | Today (in the listing&#39;s timezone) is inside the booking period: the nights are closed on the other channels now. |  |
| **release_reason** | **String** | Why the hold ended. Null while active. |  |
| **channels** | [**Array&lt;AirbnbOptimizeHoldChannel&gt;**](AirbnbOptimizeHoldChannel.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeHold.new(
  id: 812,
  listing_id: 12345,
  opportunity_id: null,
  exclusive_channel: null,
  nights: null,
  booking_period: null,
  status: null,
  in_force: null,
  release_reason: null,
  channels: null
)
```

