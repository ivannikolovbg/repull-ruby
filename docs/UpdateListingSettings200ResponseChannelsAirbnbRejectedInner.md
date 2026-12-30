# Repull::UpdateListingSettings200ResponseChannelsAirbnbRejectedInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **field** | **String** |  |  |
| **code** | **String** | &#x60;setting_not_supported&#x60; — the channel has no such setting. &#x60;value_not_supported&#x60; — it has the setting but not this value. &#x60;conflicting_settings&#x60; — &#x60;sameDayCutoff&#x60; and &#x60;advanceNotice&#x60; were both sent for Airbnb or Booking.com, where they are one setting (&#x60;advanceNotice&#x60; is applied). &#x60;not_sent&#x60; — Expedia: check-in/out and the cut-off are two Partner Central calls, and the check-in/out call before the cut-off failed, so the cut-off was not sent. &#x60;channel_not_supported&#x60; — this endpoint does not change that channel yet (&#x60;fix&#x60; names the one that does). &#x60;channel_not_connected&#x60; — the listing is not on that channel. &#x60;booking_push_failed&#x60; — saved for Booking.com but Booking.com did not take it. &#x60;expedia_pending&#x60; — Partner Central was still applying it when the answer was sent (&#x60;detail.jobId&#x60;). Otherwise the channel&#39;s own error code (for example &#x60;listing_not_api_connected&#x60;, &#x60;airbnb_rejected&#x60;). |  |
| **message** | **String** |  |  |
| **fix** | **String** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingSettings200ResponseChannelsAirbnbRejectedInner.new(
  field: null,
  code: setting_not_supported,
  message: null,
  fix: null
)
```

