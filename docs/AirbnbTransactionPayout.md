# Repull::AirbnbTransactionPayout

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **payout_id** | **String** | The payout this line was settled in (its own id on a Payout row). &#x60;null&#x60; on an unpaid (&#x60;RELEASED&#x60; / &#x60;UPCOMING&#x60;) line. |  |
| **payout_id_synthetic** | **Boolean** | &#x60;true&#x60; when Airbnb sent no payout id (a payout netting to $0.00) and Repull derived a stable one. |  |
| **payout_date** | **Date** |  |  |
| **line_index** | **Integer** | Position within the payout, from 1. &#x60;null&#x60; on the Payout row and on unpaid lines. |  |
| **paid_out_amount** | **Float** | On the Payout row only: the amount paid out. Its lines sum to it. When the payout also paid lines on listings inactive in Repull (not served), the sum of the lines served, not the bank transfer. |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbTransactionPayout.new(
  payout_id: M-HQLLNSWKUWK7R,
  payout_id_synthetic: null,
  payout_date: null,
  line_index: null,
  paid_out_amount: null
)
```

