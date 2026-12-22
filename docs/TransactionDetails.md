# Repull::TransactionDetails

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb** | [**TransactionDetailsAirbnb**](TransactionDetailsAirbnb.md) |  |  |
| **booking** | [**TransactionDetailsBooking**](TransactionDetailsBooking.md) |  |  |
| **vrbo** | [**TransactionDetailsVrbo**](TransactionDetailsVrbo.md) |  |  |
| **expedia** | [**TransactionDetailsExpedia**](TransactionDetailsExpedia.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::TransactionDetails.new(
  airbnb: null,
  booking: null,
  vrbo: null,
  expedia: null
)
```

