# Repull::GetListingSettings200ResponseChannelsAirbnb

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **advance_notice** | [**GetListingSettings200ResponseChannelsAirbnbAdvanceNotice**](GetListingSettings200ResponseChannelsAirbnbAdvanceNotice.md) |  | [optional] |
| **booking_window** | [**GetListingSettings200ResponseChannelsAirbnbBookingWindow**](GetListingSettings200ResponseChannelsAirbnbBookingWindow.md) |  | [optional] |
| **instant_book** | [**GetListingSettings200ResponseChannelsAirbnbInstantBook**](GetListingSettings200ResponseChannelsAirbnbInstantBook.md) |  | [optional] |
| **preparation_time** | [**GetListingSettings200ResponseChannelsAirbnbPreparationTime**](GetListingSettings200ResponseChannelsAirbnbPreparationTime.md) |  | [optional] |
| **check_in** | [**GetListingSettings200ResponseChannelsAirbnbCheckIn**](GetListingSettings200ResponseChannelsAirbnbCheckIn.md) |  | [optional] |
| **check_out** | [**GetListingSettings200ResponseChannelsAirbnbCheckOut**](GetListingSettings200ResponseChannelsAirbnbCheckOut.md) |  | [optional] |
| **same_day_cutoff** | [**GetListingSettings200ResponseChannelsAirbnbSameDayCutoff**](GetListingSettings200ResponseChannelsAirbnbSameDayCutoff.md) |  | [optional] |
| **last_pushed_at** | **Time** | Booking.com only: when the advance booking window last reached every Booking.com room of the listing. | [optional] |
| **last_push_error** | **String** | Booking.com only: why the last push did not reach every room, in Booking.com&#39;s words. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingSettings200ResponseChannelsAirbnb.new(
  advance_notice: null,
  booking_window: null,
  instant_book: null,
  preparation_time: null,
  check_in: null,
  check_out: null,
  same_day_cutoff: null,
  last_pushed_at: null,
  last_push_error: null
)
```

