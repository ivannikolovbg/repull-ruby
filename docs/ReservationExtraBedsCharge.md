# Repull::ReservationExtraBedsCharge

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **amount** | **Float** | Total for the stay. |  |
| **currency** | **String** | ISO 4217 currency code. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationExtraBedsCharge.new(
  amount: 20,
  currency: EUR
)
```

