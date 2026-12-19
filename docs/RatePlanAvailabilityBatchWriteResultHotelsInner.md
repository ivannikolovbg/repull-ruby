# Repull::RatePlanAvailabilityBatchWriteResultHotelsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **hotel_id** | **String** |  | [optional] |
| **items** | **Array&lt;Integer&gt;** |  | [optional] |
| **applied** | **String** |  | [optional] |
| **rates** | **Hash&lt;String, Object&gt;** | The body &#x60;PUT /v1/channels/booking/availability&#x60; with &#x60;type: \&quot;rates\&quot;&#x60; returns for the same updates. | [optional] |
| **availability** | **Hash&lt;String, Object&gt;** | The body &#x60;PUT /v1/channels/booking/availability&#x60; with &#x60;type: \&quot;availability\&quot;&#x60; returns for the same updates. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanAvailabilityBatchWriteResultHotelsInner.new(
  hotel_id: null,
  items: null,
  applied: null,
  rates: null,
  availability: null
)
```

