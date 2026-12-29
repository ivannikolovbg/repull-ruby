# Repull::UpdateBookingChargesRequestChargesPropertyChargesInnerChargeKey

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** |  | [optional] |
| **guest_origin** | **String** |  | [optional] |
| **travel_purpose** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateBookingChargesRequestChargesPropertyChargesInnerChargeKey.new(
  type: CLEANINGFEE,
  guest_origin: ANY,
  travel_purpose: ANY
)
```

