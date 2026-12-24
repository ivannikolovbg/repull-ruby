# Repull::GetAirbnbListingDetails200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;AirbnbListingDetailsResponse&gt;**](AirbnbListingDetailsResponse.md) |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingDetails200Response.new(
  data: null,
  data_freshness: null,
  import_notice: null
)
```

