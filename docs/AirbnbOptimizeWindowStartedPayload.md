# Repull::AirbnbOptimizeWindowStartedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **object** | [**AirbnbOptimizeWindowObject**](AirbnbOptimizeWindowObject.md) |  |  |
| **channels** | [**Array&lt;AirbnbOptimizeWindowStartedPayloadChannelsInner&gt;**](AirbnbOptimizeWindowStartedPayloadChannelsInner.md) | Each other connected channel and what it did with the push that closes the nights. |  |
| **started_at** | **Time** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeWindowStartedPayload.new(
  object: null,
  channels: null,
  started_at: null
)
```

