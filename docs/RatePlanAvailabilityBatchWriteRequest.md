# Repull::RatePlanAvailabilityBatchWriteRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **items** | [**Array&lt;RatePlanAvailabilityBatchWriteRequestItemsInner&gt;**](RatePlanAvailabilityBatchWriteRequestItemsInner.md) | Booking.com rate plans only. An Expedia rate plan (&#x60;expedia:&lt;id&gt;&#x60;) is written one listing at a time with &#x60;PUT /v1/availability/{propertyId}&#x60;. |  |
| **verify** | **Boolean** | Read every write back off Booking.com. | [optional][default to true] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanAvailabilityBatchWriteRequest.new(
  items: null,
  verify: null
)
```

