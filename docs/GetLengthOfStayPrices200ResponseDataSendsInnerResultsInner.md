# Repull::GetLengthOfStayPrices200ResponseDataSendsInnerResultsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  | [optional] |
| **status** | **String** |  | [optional] |
| **applied** | **String** |  | [optional] |
| **rate_plan_ids** | **Array&lt;String&gt;** |  | [optional] |
| **channel_listing_ids** | **Array&lt;String&gt;** | Airbnb: the listing written. | [optional] |
| **records** | **Integer** | Airbnb: records sent (one per check-in date and party size). | [optional] |
| **error** | [**SyncVrboTransactions200ResponseAccountsInnerError**](SyncVrboTransactions200ResponseAccountsInnerError.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetLengthOfStayPrices200ResponseDataSendsInnerResultsInner.new(
  channel: null,
  status: null,
  applied: null,
  rate_plan_ids: null,
  channel_listing_ids: null,
  records: null,
  error: null
)
```

