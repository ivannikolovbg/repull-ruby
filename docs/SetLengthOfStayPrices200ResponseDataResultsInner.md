# Repull::SetLengthOfStayPrices200ResponseDataResultsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  | [optional] |
| **status** | **String** |  | [optional] |
| **applied** | **String** |  | [optional] |
| **rate_plan_ids** | **Array&lt;String&gt;** |  | [optional] |
| **records** | **Integer** | Airbnb: records sent (one per check-in date and party size). | [optional] |
| **error** | [**SyncVrboTransactions200ResponseAccountsInnerError**](SyncVrboTransactions200ResponseAccountsInnerError.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SetLengthOfStayPrices200ResponseDataResultsInner.new(
  channel: null,
  status: null,
  applied: null,
  rate_plan_ids: null,
  records: null,
  error: null
)
```

