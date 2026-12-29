# Repull::BookingChargeConfiguration

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **amount** | [**BookingChargeConfigurationAmount**](BookingChargeConfigurationAmount.md) |  | [optional] |
| **child_ages** | **Array&lt;Object&gt;** |  | [optional] |
| **excluded** | **Boolean** | True when the charge is not included in the room price. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingChargeConfiguration.new(
  amount: null,
  child_ages: null,
  excluded: null
)
```

