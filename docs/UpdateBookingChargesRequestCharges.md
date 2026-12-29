# Repull::UpdateBookingChargesRequestCharges

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_charges** | [**Array&lt;UpdateBookingChargesRequestChargesPropertyChargesInner&gt;**](UpdateBookingChargesRequestChargesPropertyChargesInner.md) | Property-level charges: &#x60;{ charge_key: { type, guest_origin, travel_purpose }, charge_periods: [{ applicable: { from }, configuration: { amount: { value, mode, base }, excluded } | null }] }&#x60;. | [optional] |
| **room_charges** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | Room-level charges, each with a &#x60;room_id&#x60;. Leave empty to leave room charges alone. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateBookingChargesRequestCharges.new(
  property_charges: null,
  room_charges: null
)
```

