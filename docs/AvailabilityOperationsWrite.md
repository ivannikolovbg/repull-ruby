# Repull::AvailabilityOperationsWrite

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **operations** | [**Array&lt;ChannelScopedAvailabilityChange&gt;**](ChannelScopedAvailabilityChange.md) | The changes, each with its own nights and values. |  |
| **channels** | **Array&lt;String&gt;** | Optional. Send the change to these channels only (the calendar is written either way). A &#x60;price&#x60; with &#x60;channels&#x60; is the price those channels show. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AvailabilityOperationsWrite.new(
  operations: null,
  channels: null
)
```

