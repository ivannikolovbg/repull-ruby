# Repull::ReportGuestMisconduct200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The Repull reservation id. |  |
| **confirmation_code** | **String** |  |  |
| **listing_id** | **String** |  |  |
| **channel** | **String** | The channel the report went to. |  |
| **action** | **String** | What was reported. &#x60;cancel_invalid_card&#x60;: the booking was cancelled because the card is invalid (&#x60;POST …/invalid-card&#x60; with &#x60;cancel: true&#x60;). |  |
| **status** | **String** | &#x60;reported&#x60;: the channel took the report. &#x60;cancelled&#x60;: the channel cancelled the booking (a cancel for an invalid card). After a no-show the reservation itself reads &#x60;status: cancelled&#x60;, &#x60;statusDetail: no_show&#x60;. |  |
| **channel_status** | **String** | Booking.com&#39;s answer: &#x60;ok&#x60; (done) or &#x60;enqueued&#x60; (accepted; Booking.com applies it shortly). Expedia: &#x60;ok&#x60;. |  |
| **ruid** | **String** | &#x60;ruid&#x60; is Booking.com&#39;s id for the call — quote it to Booking.com support. &#x60;null&#x60; on Expedia. |  |
| **reported_at** | **Time** |  |  |
| **waived_fees** | **Boolean** | No-show on Booking.com: whether the no-show fee was waived (Booking.com then charges no commission for the booking). &#x60;null&#x60; for other reports. |  |
| **rooms** | **Array&lt;String&gt;** | No-show on Booking.com: the room reservation ids reported, when not the whole reservation. &#x60;null&#x60; &#x3D; the whole reservation. |  |
| **released** | [**ReportGuestMisconduct200ResponseReleased**](ReportGuestMisconduct200ResponseReleased.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ReportGuestMisconduct200Response.new(
  id: 987602,
  confirmation_code: 4312338472,
  listing_id: 12345,
  channel: booking,
  action: no_show,
  status: reported,
  channel_status: enqueued,
  ruid: UmFuZG9tSVYkc2RlIyh9Yb,
  reported_at: 2026-12-14T19:00Z,
  waived_fees: false,
  rooms: null,
  released: null
)
```

