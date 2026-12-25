# Repull::AirbnbOptimizeWindowStartedPayloadChannelsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** | The channel, as &#x60;source&#x60; names channels. |  |
| **state** | **String** | &#x60;closed&#x60;: the channel has the nights closed. &#x60;failed&#x60;: it refused; Repull retries every hour. |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeWindowStartedPayloadChannelsInner.new(
  channel: booking,
  state: null
)
```

