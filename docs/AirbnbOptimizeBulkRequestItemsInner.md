# Repull::AirbnbOptimizeBulkRequestItemsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **Integer** |  |  |
| **opportunity_id** | **String** |  |  |
| **exclusions** | [**Array&lt;AirbnbOptimizePeriod&gt;**](AirbnbOptimizePeriod.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeBulkRequestItemsInner.new(
  listing_id: 12345,
  opportunity_id: null,
  exclusions: null
)
```

