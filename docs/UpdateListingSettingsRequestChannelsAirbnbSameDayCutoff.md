# Repull::UpdateListingSettingsRequestChannelsAirbnbSameDayCutoff

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **time** | **String** | The last time a same-day booking is taken, \&quot;HH:MM\&quot; (24-hour), in the property&#39;s local time. |  |
| **day** | **String** | &#x60;same_day&#x60; — on the check-in day. &#x60;next_day&#x60; — in the early hours after it (e.g. &#x60;02:00&#x60; for late arrivals). Midnight ending the check-in day is &#x60;{\&quot;time\&quot;: \&quot;00:00\&quot;, \&quot;day\&quot;: \&quot;next_day\&quot;}&#x60;; &#x60;{\&quot;time\&quot;: \&quot;00:00\&quot;, \&quot;day\&quot;: \&quot;same_day\&quot;}&#x60; takes no same-day bookings. | [optional][default to &#39;same_day&#39;] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingSettingsRequestChannelsAirbnbSameDayCutoff.new(
  time: 20:00,
  day: null
)
```

