# Repull::GetLengthOfStayPrices200ResponseDataSendsInnerRatesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in** | [**GetLengthOfStayPrices200ResponseDataSendsInnerRatesInnerCheckIn**](GetLengthOfStayPrices200ResponseDataSendsInnerRatesInnerCheckIn.md) |  | [optional] |
| **guests** | **Integer** |  | [optional] |
| **prices** | [**Array&lt;GetLengthOfStayPrices200ResponseDataSendsInnerRatesInnerPricesInner&gt;**](GetLengthOfStayPrices200ResponseDataSendsInnerRatesInnerPricesInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetLengthOfStayPrices200ResponseDataSendsInnerRatesInner.new(
  check_in: null,
  guests: null,
  prices: null
)
```

