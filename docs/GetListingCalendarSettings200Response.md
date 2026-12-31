# Repull::GetListingCalendarSettings200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **channel** | **String** | The channel these settings belong to. | [optional] |
| **default_min_nights** | **Integer** | Shortest stay, in nights, unless a date sets its own. | [optional] |
| **default_max_nights** | **Integer** | Longest stay, in nights, unless a date sets its own. | [optional] |
| **allow_requests_above_max_nights** | **Boolean** | Whether guests may still request a stay longer than &#x60;defaultMaxNights&#x60;. | [optional] |
| **advance_notice_hours** | **Integer** | Notice a booking needs: 0-24, 48, 72 or 168 hours. Airbnb counts it back from 11:59 PM on the check-in day in the listing&#39;s time zone, so 0-23 is a same-day cutoff (&#x60;3&#x60; &#x3D; same-day bookings until 9 PM); 24 and above means no same-day bookings. | [optional] |
| **allow_requests_inside_advance_notice** | **Boolean** | Whether guests may still request to book inside the notice period. | [optional] |
| **booking_window_days** | **Integer** | How far ahead guests may book, in days. &#x60;null&#x60; when there is no limit (&#x60;bookingWindowUnlimited: true&#x60;) or none is stored. | [optional] |
| **booking_window_unlimited** | **Boolean** |  | [optional] |
| **allow_requests_beyond_booking_window** | **Boolean** | Whether guests may request dates beyond the booking window. | [optional] |
| **preparation_nights** | **Integer** | Nights blocked before and after each stay. | [optional] |
| **check_in_days** | **Array&lt;Integer&gt;** | Weekdays a stay may start on. All seven &#x3D; any day. | [optional] |
| **check_out_days** | **Array&lt;Integer&gt;** | Weekdays a stay may end on. All seven &#x3D; any day. | [optional] |
| **min_nights_by_weekday** | [**Array&lt;GetListingCalendarSettings200ResponseMinNightsByWeekdayInner&gt;**](GetListingCalendarSettings200ResponseMinNightsByWeekdayInner.md) | Minimum stay for stays starting on a given weekday. | [optional] |
| **updated_at** | **Time** | When Repull last stored these settings. | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingCalendarSettings200Response.new(
  listing_id: 12345,
  channel: null,
  default_min_nights: 2,
  default_max_nights: 30,
  allow_requests_above_max_nights: null,
  advance_notice_hours: 24,
  allow_requests_inside_advance_notice: null,
  booking_window_days: 365,
  booking_window_unlimited: null,
  allow_requests_beyond_booking_window: null,
  preparation_nights: null,
  check_in_days: null,
  check_out_days: null,
  min_nights_by_weekday: [{&quot;day&quot;:5,&quot;minNights&quot;:2},{&quot;day&quot;:6,&quot;minNights&quot;:2}],
  updated_at: null,
  import_notice: null
)
```

