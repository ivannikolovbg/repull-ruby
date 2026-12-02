# Repull::KeptClosedNightReservation

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull reservation id — &#x60;GET /v1/reservations/{id}&#x60;. | [optional] |
| **confirmation_code** | **String** |  | [optional] |
| **source** | **String** | The channel the reservation came from. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::KeptClosedNightReservation.new(
  id: null,
  confirmation_code: HMABC12345,
  source: booking
)
```

