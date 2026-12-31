# Repull::RatePlanAvailabilityBatchWriteRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **items** | [**Array&lt;RatePlanAvailabilityBatchWriteRequestItemsInner&gt;**](RatePlanAvailabilityBatchWriteRequestItemsInner.md) | Booking.com rate plans only: &#x60;ratePlanId&#x60; is &#x60;booking:&lt;id&gt;&#x60; (or the bare Booking.com id) and &#x60;channels&#x60;, if sent, is &#x60;[\&quot;booking\&quot;]&#x60;. An Expedia rate plan (&#x60;expedia:&lt;id&gt;&#x60;) is written one listing at a time with &#x60;PUT /v1/availability/{propertyId}&#x60;. |  |
| **verify** | **Boolean** | Read every write back off Booking.com. | [optional][default to true] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanAvailabilityBatchWriteRequest.new(
  items: null,
  verify: null
)
```

