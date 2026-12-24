# Repull::AvailabilityWriteResultSyncedChannelsInnerPriceRefused

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** |  | [optional] |
| **message** | **String** |  | [optional] |
| **listing_currency** | **String** |  | [optional] |
| **channel_currency** | **String** |  | [optional] |
| **dates** | **Array&lt;Date&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AvailabilityWriteResultSyncedChannelsInnerPriceRefused.new(
  code: null,
  message: null,
  listing_currency: USD,
  channel_currency: EUR,
  dates: null
)
```

