# Repull::SetLengthOfStayPricesRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **rates** | [**Array&lt;SetLengthOfStayPricesRequestRatesInner&gt;**](SetLengthOfStayPricesRequestRatesInner.md) |  |  |
| **channels** | **Array&lt;String&gt;** | Default: every connected Airbnb / Booking.com channel. | [optional] |
| **rate_plan_id** | **String** | Booking.com only: one rate plan, e.g. &#x60;booking:58016537&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SetLengthOfStayPricesRequest.new(
  rates: null,
  channels: null,
  rate_plan_id: null
)
```

