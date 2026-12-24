# Repull::ListTransactions200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;Transaction&gt;**](Transaction.md) |  | [optional] |
| **pagination** | [**Pagination**](Pagination.md) |  | [optional] |
| **data_freshness** | [**LedgerFreshness**](LedgerFreshness.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListTransactions200Response.new(
  data: null,
  pagination: null,
  data_freshness: null,
  import_notice: null
)
```

