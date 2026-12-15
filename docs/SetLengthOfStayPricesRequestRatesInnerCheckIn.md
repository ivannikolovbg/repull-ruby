# Repull::SetLengthOfStayPricesRequestRatesInnerCheckIn

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **start** | **Date** |  |  |
| **_end** | **Date** | Inclusive; at most 366 check-in dates. Defaults to &#x60;start&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SetLengthOfStayPricesRequestRatesInnerCheckIn.new(
  start: null,
  _end: null
)
```

