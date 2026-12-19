# Repull::RatePlanAvailabilityBatchWriteRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **items** | [**Array&lt;RatePlanAvailabilityBatchWriteRequestItemsInner&gt;**](RatePlanAvailabilityBatchWriteRequestItemsInner.md) |  |  |
| **verify** | **Boolean** | Read every write back off Booking.com. | [optional][default to true] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanAvailabilityBatchWriteRequest.new(
  items: null,
  verify: null
)
```

