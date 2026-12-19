# Repull::RatePlanAvailabilityBatchWriteResultItemsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **index** | **Integer** |  | [optional] |
| **property_id** | **String** |  | [optional] |
| **hotel_id** | **String** |  | [optional] |
| **room_id** | **String** |  | [optional] |
| **rate_plan_id** | **String** |  | [optional] |
| **applied** | **String** | The outcome of the writes to this item&#39;s Booking.com property. | [optional] |
| **rate_updates** | **Array&lt;Integer&gt;** | Positions of this item&#39;s nights in that property&#39;s &#x60;rates&#x60; report (&#x60;occupancy[]&#x60;, verification rows). | [optional] |
| **availability_updates** | **Array&lt;Integer&gt;** | Positions of this item&#39;s nights in that property&#39;s &#x60;availability&#x60; report. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanAvailabilityBatchWriteResultItemsInner.new(
  index: null,
  property_id: null,
  hotel_id: null,
  room_id: null,
  rate_plan_id: null,
  applied: null,
  rate_updates: null,
  availability_updates: null
)
```

