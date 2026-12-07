# Repull::BookingContentPolicyRatePlansInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **rate_id** | **String** | Booking.com rate plan id. | [optional] |
| **name** | **String** |  | [optional] |
| **room_ids** | **Array&lt;String&gt;** | Booking.com room ids the rate plan is sold on. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingContentPolicyRatePlansInner.new(
  rate_id: null,
  name: null,
  room_ids: null
)
```

