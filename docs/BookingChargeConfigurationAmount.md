# Repull::BookingChargeConfigurationAmount

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **value** | **Float** | A fixed amount in &#x60;currency&#x60;, or a percentage when &#x60;mode&#x60; is &#x60;PERCENTAGE&#x60;. | [optional] |
| **mode** | **String** |  | [optional] |
| **base** | **Array&lt;String&gt;** | What a &#x60;PERCENTAGE&#x60; is taken of, e.g. &#x60;NET_ROOM_PRICE&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingChargeConfigurationAmount.new(
  value: null,
  mode: null,
  base: null
)
```

