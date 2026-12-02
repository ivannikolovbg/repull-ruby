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
  id: 215709,
  confirmation_code: CB3279855914878-2,
  listing_id: 30909,
  status: confirmed,
  unit: null,
  total_price: null
)
```

