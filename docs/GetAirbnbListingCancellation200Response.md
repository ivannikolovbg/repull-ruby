# Repull::GetAirbnbListingCancellation200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**GetAirbnbBookingSettings200ResponseDataCancellation**](GetAirbnbBookingSettings200ResponseDataCancellation.md) |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingCancellation200Response.new(
  data: null,
  data_freshness: null,
  import_notice: null
)
```

