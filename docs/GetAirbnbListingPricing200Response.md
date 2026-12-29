# Repull::GetAirbnbListingPricing200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**GetAirbnbListingPricing200ResponseData**](GetAirbnbListingPricing200ResponseData.md) |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingPricing200Response.new(
  data: null,
  data_freshness: null,
  import_notice: null
)
```

