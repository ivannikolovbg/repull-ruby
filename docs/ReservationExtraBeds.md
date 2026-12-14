# Repull::ReservationExtraBeds

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **count** | **Integer** | Number of extra beds booked. |  |
| **charge** | [**ReservationExtraBedsCharge**](ReservationExtraBedsCharge.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationExtraBeds.new(
  count: 1,
  charge: null
)
```

