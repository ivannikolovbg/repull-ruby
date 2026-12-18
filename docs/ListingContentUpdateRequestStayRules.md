# Repull::ListingContentUpdateRequestStayRules

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **max_nights** | **Integer** | Longest stay, in nights. | [optional] |
| **booking_window_days** | **Integer** | How many days ahead a stay can be booked. | [optional] |
| **preparation_days** | **Integer** | Nights blocked before and after each stay. | [optional] |
| **advance_notice_hours** | **Integer** | Hours of notice a guest must give before check-in. | [optional] |
| **allow_request_to_book** | **Boolean** | Whether guests may still request a stay inside the notice window. Sent to Airbnb together with &#x60;advanceNoticeHours&#x60;, so set that too. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestStayRules.new(
  max_nights: 90,
  booking_window_days: 365,
  preparation_days: 1,
  advance_notice_hours: 24,
  allow_request_to_book: true
)
```

