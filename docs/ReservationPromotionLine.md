# Repull::ReservationPromotionLine

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **promotion_id** | **String** | The channel’s promotion id. Omitted when the channel did not send one. | [optional] |
| **type** | **String** | The channel’s promotion type, verbatim. | [optional] |
| **promotion_type** | **String** | The promotion type as &#x60;GET /v1/listings/{id}/promotions&#x60; names it. | [optional] |
| **amount** | **Float** | Discount it gave, a positive amount in the reservation &#x60;currency&#x60;. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationPromotionLine.new(
  promotion_id: 1725584553616326207,
  type: HIGH_RATED_GUEST_DISCOUNT,
  promotion_type: null,
  amount: 45.6
)
```

