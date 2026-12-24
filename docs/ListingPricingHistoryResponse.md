# Repull::ListingPricingHistoryResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;ListingPricingHistoryEntry&gt;**](ListingPricingHistoryEntry.md) |  | [optional] |
| **pagination** | [**Pagination**](Pagination.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingPricingHistoryResponse.new(
  data: null,
  pagination: null,
  import_notice: null
)
```

