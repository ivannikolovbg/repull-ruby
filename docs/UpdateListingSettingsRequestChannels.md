# Repull::UpdateListingSettingsRequestChannels

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb** | [**UpdateListingSettingsRequestChannelsAirbnb**](UpdateListingSettingsRequestChannelsAirbnb.md) |  | [optional] |
| **booking** | [**UpdateListingSettingsRequestChannelsAirbnb**](UpdateListingSettingsRequestChannelsAirbnb.md) |  | [optional] |
| **vrbo** | [**UpdateListingSettingsRequestChannelsAirbnb**](UpdateListingSettingsRequestChannelsAirbnb.md) |  | [optional] |
| **expedia** | [**UpdateListingSettingsRequestChannelsAirbnb**](UpdateListingSettingsRequestChannelsAirbnb.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingSettingsRequestChannels.new(
  airbnb: null,
  booking: null,
  vrbo: null,
  expedia: null
)
```

