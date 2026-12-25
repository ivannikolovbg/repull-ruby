# Repull::ChannelClosure

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** | The channel the night is closed on, as &#x60;source&#x60; names channels. |  |
| **reason** | **String** | &#x60;airbnb_exclusive&#x60;: held for Airbnb by Optimize for Airbnb. |  |
| **_until** | **Date** | The last day the night stays closed on this channel (the last day of the booking period). |  |

## Example

```ruby
require 'repull'

instance = Repull::ChannelClosure.new(
  channel: booking,
  reason: null,
  _until: Wed Sep 30 00:00:00 UTC 2026
)
```

