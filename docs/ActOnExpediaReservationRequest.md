# Repull::ActOnExpediaReservationRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **action** | **String** |  |  |
| **name** | **String** |  | [optional] |
| **reason** | **String** |  | [optional] |
| **reason_code** | **String** |  | [optional] |
| **confirmation_code** | **String** |  | [optional] |
| **amount** | **Float** |  | [optional] |
| **payment_id** | **String** |  | [optional] |
| **refund_level** | **String** |  | [optional] |
| **preview** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ActOnExpediaReservationRequest.new(
  action: null,
  name: null,
  reason: null,
  reason_code: null,
  confirmation_code: null,
  amount: null,
  payment_id: null,
  refund_level: null,
  preview: null
)
```

