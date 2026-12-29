# Repull::GetLengthOfStayPrices200ResponseDataSendsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **sent_at** | **Time** |  | [optional] |
| **currency** | **String** |  | [optional] |
| **rate_plan_id** | **String** |  | [optional] |
| **rates** | [**Array&lt;GetLengthOfStayPrices200ResponseDataSendsInnerRatesInner&gt;**](GetLengthOfStayPrices200ResponseDataSendsInnerRatesInner.md) |  | [optional] |
| **results** | [**Array&lt;GetLengthOfStayPrices200ResponseDataSendsInnerResultsInner&gt;**](GetLengthOfStayPrices200ResponseDataSendsInnerResultsInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetLengthOfStayPrices200ResponseDataSendsInner.new(
  sent_at: null,
  currency: null,
  rate_plan_id: null,
  rates: null,
  results: null
)
```

