# Repull::UpdateListingSettingsRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **advance_notice** | [**UpdateListingSettingsRequestAdvanceNotice**](UpdateListingSettingsRequestAdvanceNotice.md) |  | [optional] |
| **booking_window** | [**UpdateListingSettingsRequestBookingWindow**](UpdateListingSettingsRequestBookingWindow.md) |  | [optional] |
| **instant_book** | [**UpdateListingSettingsRequestInstantBook**](UpdateListingSettingsRequestInstantBook.md) |  | [optional] |
| **preparation_time** | [**UpdateListingSettingsRequestPreparationTime**](UpdateListingSettingsRequestPreparationTime.md) |  | [optional] |
| **check_in** | [**UpdateListingSettingsRequestCheckIn**](UpdateListingSettingsRequestCheckIn.md) |  | [optional] |
| **check_out** | [**UpdateListingSettingsRequestCheckOut**](UpdateListingSettingsRequestCheckOut.md) |  | [optional] |
| **same_day_cutoff** | [**UpdateListingSettingsRequestSameDayCutoff**](UpdateListingSettingsRequestSameDayCutoff.md) |  | [optional] |
| **channels** | [**UpdateListingSettingsRequestChannels**](UpdateListingSettingsRequestChannels.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingSettingsRequest.new(
  advance_notice: null,
  booking_window: null,
  instant_book: null,
  preparation_time: null,
  check_in: null,
  check_out: null,
  same_day_cutoff: null,
  channels: null
)
```

