# Repull::AvailabilityWriteResultSynced

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **attempted** | **Integer** |  | [optional] |
| **succeeded** | **Integer** |  | [optional] |
| **failed** | **Integer** |  | [optional] |
| **skipped** | **Integer** | Connected PMSs the write was not sent to (listed in &#x60;channels&#x60; with &#x60;status: \&quot;skipped\&quot;&#x60; and the reason). | [optional] |
| **auth_errors** | **Integer** | Channels whose token has expired — these need reconnecting, not retrying. | [optional] |
| **channels** | [**Array&lt;AvailabilityWriteResultSyncedChannelsInner&gt;**](AvailabilityWriteResultSyncedChannelsInner.md) | One entry per listing per channel the write was sent to: which channel took the write and which refused it — plus each connected PMS the write was not sent to, as &#x60;skipped&#x60; with the reason. A channel whose sync is off is not listed, and neither is an Expedia property whose availability and rates another channel manager holds. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AvailabilityWriteResultSynced.new(
  attempted: null,
  succeeded: null,
  failed: null,
  skipped: null,
  auth_errors: null,
  channels: null
)
```

