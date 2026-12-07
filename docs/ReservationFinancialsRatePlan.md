# Repull::ReservationFinancialsRatePlan

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Channel rate plan id (Booking.com rate id). |  |
| **name** | **String** | Rate plan name as the channel shows it, without the deals applied to the booking. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationFinancialsRatePlan.new(
  id: 70403228,
  name: 3Nights Rate
)
```

