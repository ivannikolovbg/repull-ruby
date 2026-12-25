# Repull::GetListingSettings200ResponseChannels

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb** | [**GetListingSettings200ResponseChannelsAirbnb**](GetListingSettings200ResponseChannelsAirbnb.md) |  | [optional] |
| **booking** | [**GetListingSettings200ResponseChannelsAirbnb**](GetListingSettings200ResponseChannelsAirbnb.md) |  | [optional] |
| **vrbo** | [**GetListingSettings200ResponseChannelsAirbnb**](GetListingSettings200ResponseChannelsAirbnb.md) |  | [optional] |
| **expedia** | [**GetListingSettings200ResponseChannelsAirbnb**](GetListingSettings200ResponseChannelsAirbnb.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingSettings200ResponseChannels.new(
  airbnb: null,
  booking: null,
  vrbo: null,
  expedia: null
)
```

