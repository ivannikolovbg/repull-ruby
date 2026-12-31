# Repull::AirbnbOptimizeListingResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **airbnb_listing_id** | **String** |  |  |
| **feature** | [**AirbnbOptimizeFeature**](AirbnbOptimizeFeature.md) |  |  |
| **opportunities** | [**Array&lt;AirbnbOptimizeOpportunity&gt;**](AirbnbOptimizeOpportunity.md) |  |  |
| **holds** | [**Array&lt;AirbnbOptimizeHold&gt;**](AirbnbOptimizeHold.md) | The listing&#39;s active holds. |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeListingResponseData.new(
  listing_id: 12345,
  airbnb_listing_id: 1234567890123456789,
  feature: null,
  opportunities: null,
  holds: null
)
```

