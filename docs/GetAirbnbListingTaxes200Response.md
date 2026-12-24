# Repull::GetAirbnbListingTaxes200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;GetAirbnbListingTaxes200ResponseDataInner&gt;**](GetAirbnbListingTaxes200ResponseDataInner.md) |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingTaxes200Response.new(
  data: null,
  data_freshness: null,
  import_notice: null
)
```

