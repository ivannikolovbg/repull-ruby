# Repull::GetBookingCharges200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **errors** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | Booking.com&#39;s errors for the read. Empty on a successful read. |  |
| **warnings** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | Booking.com&#39;s warnings for the read, usually empty. |  |
| **meta** | **Hash&lt;String, Object&gt;** | Booking.com&#39;s request metadata (&#x60;ruid&#x60;, its request id). | [optional] |
| **data** | [**GetBookingCharges200ResponseData**](GetBookingCharges200ResponseData.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingCharges200Response.new(
  errors: null,
  warnings: null,
  meta: null,
  data: null
)
```

