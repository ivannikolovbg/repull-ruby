# Repull::ReservationCreateResponseReservationsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  | [optional] |
| **confirmation_code** | **String** |  | [optional] |
| **listing_id** | **String** |  | [optional] |
| **status** | **String** |  | [optional] |
| **unit** | [**ReservationCreateResponseReservationsInnerUnit**](ReservationCreateResponseReservationsInnerUnit.md) |  | [optional] |
| **total_price** | **Float** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationCreateResponseReservationsInner.new(
  id: 987606,
  confirmation_code: CB1234567890123-2,
  listing_id: 98710,
  status: confirmed,
  unit: null,
  total_price: null
)
```

