# Repull::UpdateExpediaListingBookingSettingsRequestCutoffTimes

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **cancellation_time** | **String** |  | [optional] |
| **booking_cutoff_time** | **String** |  | [optional] |
| **booking_cutoff_day** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingBookingSettingsRequestCutoffTimes.new(
  cancellation_time: 18:00,
  booking_cutoff_time: 23:00,
  booking_cutoff_day: null
)
```

