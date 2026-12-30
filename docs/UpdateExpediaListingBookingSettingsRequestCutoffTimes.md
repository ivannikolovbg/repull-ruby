# Repull::UpdateExpediaListingBookingSettingsRequestCutoffTimes

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **cancellation_time** | **String** |  | [optional] |
| **booking_cutoff_time** | **String** | The same-day booking cut-off, \&quot;HH:MM\&quot;. Deprecated alias of &#x60;sameDayCutoff&#x60; on &#x60;PATCH /v1/listings/{id}/settings&#x60;, which sets the same Partner Central cut-off and the Airbnb and Booking.com equivalents in one call. Still works. | [optional] |
| **booking_cutoff_day** | **String** | &#x60;SameDay&#x60; (default) or &#x60;NextDay&#x60; (after midnight). Deprecated alias of &#x60;sameDayCutoff&#x60; on &#x60;PATCH /v1/listings/{id}/settings&#x60;, which sets the same Partner Central cut-off and the Airbnb and Booking.com equivalents in one call. Still works. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingBookingSettingsRequestCutoffTimes.new(
  cancellation_time: 18:00,
  booking_cutoff_time: 23:00,
  booking_cutoff_day: null
)
```

