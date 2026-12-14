# Repull::ReservationUpdateResponseStayChange

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  | [optional] |
| **channel_status** | **String** | &#x60;ok&#x60; (done) or &#x60;enqueued&#x60; (Booking.com applies it shortly). | [optional] |
| **ruid** | **String** | &#x60;ruid&#x60; is Booking.com&#39;s id for the call — quote it to Booking.com support. | [optional] |
| **total** | **Float** | The new total sent to Booking.com. | [optional] |
| **released** | [**ReportGuestMisconduct200ResponseReleased**](ReportGuestMisconduct200ResponseReleased.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationUpdateResponseStayChange.new(
  channel: booking,
  channel_status: ok,
  ruid: UmFuZG9tSVYkc2RlIyh9Yb,
  total: 410,
  released: null
)
```

