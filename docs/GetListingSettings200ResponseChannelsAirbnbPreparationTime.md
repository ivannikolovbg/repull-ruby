# Repull::GetListingSettings200ResponseChannelsAirbnbPreparationTime

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **supported** | **Boolean** | Whether this endpoint can change this setting on this channel. |  |
| **value** | [**GetListingSettings200ResponseChannelsAirbnbPreparationTimeValue**](GetListingSettings200ResponseChannelsAirbnbPreparationTimeValue.md) |  |  |
| **source** | **String** | &#x60;listing&#x60; — the channel holds the listing&#39;s own value (&#x60;settings&#x60;). &#x60;channel&#x60; — a value set for this channel only. &#x60;channel_default&#x60; — Repull holds no value; the channel keeps its own (for example what was set in the Booking.com Extranet). &#x60;null&#x60; when not supported. |  |
| **reason** | **String** | Present when &#x60;supported&#x60; is false: why. | [optional] |
| **fix** | **String** | Present when &#x60;supported&#x60; is false: where to change it instead. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingSettings200ResponseChannelsAirbnbPreparationTime.new(
  supported: null,
  value: null,
  source: null,
  reason: null,
  fix: null
)
```

