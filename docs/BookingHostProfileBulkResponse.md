# Repull::BookingHostProfileBulkResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **total** | **Integer** |  | [optional] |
| **applied** | **Integer** |  | [optional] |
| **failed** | **Integer** |  | [optional] |
| **skipped** | **Integer** |  | [optional] |
| **results** | [**Array&lt;BookingHostProfileBulkResponseResultsInner&gt;**](BookingHostProfileBulkResponseResultsInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingHostProfileBulkResponse.new(
  total: 233,
  applied: 231,
  failed: 1,
  skipped: 1,
  results: null
)
```

