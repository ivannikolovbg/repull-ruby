# Repull::ReservationBookingRatePlan

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The channel&#39;s rate plan id. |  |
| **name** | **String** | Rate plan name as the channel shows it. |  |
| **benefits** | **Array&lt;String&gt;** | What the rate includes, as the channel names it (e.g. &#x60;Breakfast&#x60;, &#x60;Free WiFi&#x60;). &#x60;[]&#x60; when the channel lists none. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationBookingRatePlan.new(
  id: 9589912,
  name: Breakfast,
  benefits: [&quot;Breakfast&quot;,&quot;Free WiFi&quot;]
)
```

