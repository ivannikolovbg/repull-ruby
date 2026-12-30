# Repull::ReservationFinancialsRatePlan

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The rate plan id from the source the booking was read from: the channel&#39;s (the Booking.com rate id, the Expedia rate plan id), or the PMS&#39;s rate id for a booking through a PMS (Cloudbeds) — &#x60;pmsReservationId&#x60; is set on those. |  |
| **name** | **String** | Rate plan name as the channel shows it, without the deals applied to the booking. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationFinancialsRatePlan.new(
  id: 70403228,
  name: 3Nights Rate
)
```

