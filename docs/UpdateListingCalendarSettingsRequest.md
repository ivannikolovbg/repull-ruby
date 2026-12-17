# Repull::UpdateListingCalendarSettingsRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **default_min_nights** | **Integer** |  | [optional] |
| **default_max_nights** | **Integer** |  | [optional] |
| **allow_requests_above_max_nights** | **Boolean** |  | [optional] |
| **advance_notice_hours** | **Integer** | 0-24, 48, 72 or 168. | [optional] |
| **allow_requests_inside_advance_notice** | **Boolean** |  | [optional] |
| **booking_window_days** | **Integer** | &#x60;null&#x60; &#x3D; no limit. | [optional] |
| **allow_requests_beyond_booking_window** | **Boolean** |  | [optional] |
| **preparation_nights** | **Integer** |  | [optional] |
| **check_in_days** | **Array&lt;Integer&gt;** |  | [optional] |
| **check_out_days** | **Array&lt;Integer&gt;** |  | [optional] |
| **min_nights_by_weekday** | [**Array&lt;UpdateListingCalendarSettingsRequestMinNightsByWeekdayInner&gt;**](UpdateListingCalendarSettingsRequestMinNightsByWeekdayInner.md) | One entry per weekday. &#x60;[]&#x60; clears them. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingCalendarSettingsRequest.new(
  default_min_nights: null,
  default_max_nights: null,
  allow_requests_above_max_nights: null,
  advance_notice_hours: null,
  allow_requests_inside_advance_notice: null,
  booking_window_days: null,
  allow_requests_beyond_booking_window: null,
  preparation_nights: null,
  check_in_days: null,
  check_out_days: null,
  min_nights_by_weekday: null
)
```

