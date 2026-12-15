# Repull::SetLengthOfStayPricesRequestRatesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in** | [**SetLengthOfStayPricesRequestRatesInnerCheckIn**](SetLengthOfStayPricesRequestRatesInnerCheckIn.md) |  |  |
| **guests** | **Integer** | The party size these prices are for. |  |
| **prices** | [**Array&lt;SetLengthOfStayPricesRequestRatesInnerPricesInner&gt;**](SetLengthOfStayPricesRequestRatesInnerPricesInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::SetLengthOfStayPricesRequestRatesInner.new(
  check_in: null,
  guests: null,
  prices: null
)
```

