# Repull::ReservationUpdateRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in** | **Date** |  | [optional] |
| **check_out** | **Date** |  | [optional] |
| **check_in_time** | **String** |  | [optional] |
| **check_out_time** | **String** |  | [optional] |
| **guest_count** | **Integer** |  | [optional] |
| **listing_id** | **Integer** | Move the reservation to another property in this workspace. Combined with dates, it is applied as ONE move so the access code is re-issued once. | [optional] |
| **total** | **Float** | Booking.com stay change only: the new total for the whole stay, in the booking&#39;s currency, on a Booking.com booking that has checked in (with or without &#x60;checkOut&#x60;, and nothing else). Refused by name (&#x60;422 unsupported_field&#x60;) on any other reservation. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationUpdateRequest.new(
  check_in: Fri Oct 02 00:00:00 UTC 2026,
  check_out: Wed Oct 07 00:00:00 UTC 2026,
  check_in_time: 16:00,
  check_out_time: 10:00,
  guest_count: 3,
  listing_id: 98701,
  total: 410
)
```

