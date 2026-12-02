# Repull::ReservationUnitLine

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **Integer** | The listing (room type). |  |
| **quantity** | **Integer** | How many units of it. Must be 1 with &#x60;unitId&#x60;. | [optional][default to 1] |
| **unit_id** | **String** | Book this unit (&#x60;GET /v1/listings/{id}/units&#x60; → &#x60;id&#x60;); otherwise the PMS assigns units. | [optional] |
| **adults** | **Integer** | Adults in EACH unit of the line. | [optional] |
| **children** | **Integer** | Children in EACH unit of the line. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationUnitLine.new(
  listing_id: 30908,
  quantity: 2,
  unit_id: 679315-4,
  adults: 2,
  children: 0
)
```

