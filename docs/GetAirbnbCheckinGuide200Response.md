# Repull::GetAirbnbCheckinGuide200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | **Array&lt;Hash&lt;String, Object&gt;&gt;** |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbCheckinGuide200Response.new(
  data: null,
  data_freshness: null,
  import_notice: null
)
```

