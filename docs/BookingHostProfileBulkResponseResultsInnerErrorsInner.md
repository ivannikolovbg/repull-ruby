# Repull::BookingHostProfileBulkResponseResultsInnerErrorsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **step** | **String** |  | [optional] |
| **code** | **String** |  | [optional] |
| **message** | **String** | Booking.com&#39;s reason, in its words. | [optional] |
| **booking_ruid** | **String** | Booking.com&#39;s request id, for Booking.com support. | [optional] |
| **upstream_status** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingHostProfileBulkResponseResultsInnerErrorsInner.new(
  step: messages.aboutHost.sv,
  code: booking_rejected,
  message: null,
  booking_ruid: null,
  upstream_status: null
)
```

