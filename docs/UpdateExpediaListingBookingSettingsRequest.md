# Repull::UpdateExpediaListingBookingSettingsRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in_out** | [**UpdateExpediaListingBookingSettingsRequestCheckInOut**](UpdateExpediaListingBookingSettingsRequestCheckInOut.md) |  | [optional] |
| **cutoff_times** | [**UpdateExpediaListingBookingSettingsRequestCutoffTimes**](UpdateExpediaListingBookingSettingsRequestCutoffTimes.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingBookingSettingsRequest.new(
  check_in_out: null,
  cutoff_times: null
)
```

