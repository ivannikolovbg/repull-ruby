# Repull::ErrorErrorUpstream

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **provider** | **String** | The channel that answered. |  |
| **status** | **Integer** | The HTTP status Booking.com answered with. |  |
| **body** | [**ErrorErrorUpstreamBody**](ErrorErrorUpstreamBody.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ErrorErrorUpstream.new(
  provider: null,
  status: null,
  body: null
)
```

