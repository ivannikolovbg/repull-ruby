# Repull::ListingChannelFx

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **enabled** | **Boolean** | Prices are converted to &#x60;channelCurrency&#x60; with the day&#39;s ECB reference rate when sent. | [optional] |
| **markup_pct** | **Float** | Percent added on top of the converted price. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingChannelFx.new(
  enabled: null,
  markup_pct: null
)
```

