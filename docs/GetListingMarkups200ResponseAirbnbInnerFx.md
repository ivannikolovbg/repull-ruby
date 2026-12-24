# Repull::GetListingMarkups200ResponseAirbnbInnerFx

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **enabled** | **Boolean** | Convert prices to the channel&#39;s currency when they are sent. Off: a price for a channel in another currency is refused (&#x60;422 currency_mismatch&#x60;). | [optional] |
| **markup_pct** | **Float** | Percent added on top of the converted price, 0-20. Default 0. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingMarkups200ResponseAirbnbInnerFx.new(
  enabled: null,
  markup_pct: 2
)
```

