# Repull::GetAirbnbAlteration200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**AirbnbAlteration**](AirbnbAlteration.md) |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbAlteration200Response.new(
  data: null,
  data_freshness: null,
  import_notice: null
)
```

