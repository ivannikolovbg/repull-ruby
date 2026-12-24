# Repull::ListAirbnbTransactions200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;AirbnbTransaction&gt;**](AirbnbTransaction.md) |  |  |
| **pagination** | [**Pagination**](Pagination.md) |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListAirbnbTransactions200Response.new(
  data: null,
  pagination: null,
  data_freshness: null,
  import_notice: null
)
```

