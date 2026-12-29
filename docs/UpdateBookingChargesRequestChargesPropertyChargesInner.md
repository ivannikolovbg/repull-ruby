# Repull::UpdateBookingChargesRequestChargesPropertyChargesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **charge_key** | [**UpdateBookingChargesRequestChargesPropertyChargesInnerChargeKey**](UpdateBookingChargesRequestChargesPropertyChargesInnerChargeKey.md) |  | [optional] |
| **charge_periods** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | &#x60;{ applicable: { from }, configuration: { amount: { value, mode, base }, excluded } | null }&#x60; — &#x60;configuration: null&#x60; removes the charge for that period. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateBookingChargesRequestChargesPropertyChargesInner.new(
  charge_key: null,
  charge_periods: null
)
```

