# Repull::AirbnbOptimizeHoldChannel

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** | The channel, as &#x60;source&#x60; names channels. |  |
| **external_id** | **String** | The channel&#39;s id for the listing (room, unit or property). |  |
| **state** | **String** | &#x60;scheduled&#x60;: the booking period has not started. &#x60;pending&#x60;: being closed now. &#x60;closed&#x60;: the channel has the nights closed. &#x60;failed&#x60;: the channel refused; Repull retries every hour. &#x60;reopened&#x60;: the hold ended and the free nights were reopened. |  |
| **error** | **String** | Why the last push failed. |  |
| **updated_at** | **Time** | When Repull last pushed this hold to the channel. |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeHoldChannel.new(
  channel: booking,
  external_id: 123456701,
  state: null,
  error: null,
  updated_at: null
)
```

