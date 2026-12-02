# Repull::UpdateExpediaListingCheckinGuideRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in_out** | [**UpdateExpediaListingBookingSettingsRequestCheckInOut**](UpdateExpediaListingBookingSettingsRequestCheckInOut.md) |  | [optional] |
| **check_out** | [**UpdateExpediaListingCheckinGuideRequestCheckOut**](UpdateExpediaListingCheckinGuideRequestCheckOut.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingCheckinGuideRequest.new(
  check_in_out: null,
  check_out: null
)
```

