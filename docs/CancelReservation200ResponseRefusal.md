# Repull::CancelReservation200ResponseRefusal

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **Integer** |  | [optional] |
| **code** | **String** |  | [optional] |
| **message** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CancelReservation200ResponseRefusal.new(
  status: 409,
  code: reservation_owned_by_channel,
  message: null
)
```

