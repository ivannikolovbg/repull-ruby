# Repull::TransactionDetailsBooking

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **commission** | **Float** | Booking.com commission deducted. | [optional] |
| **payment_service_fee** | **Float** | Payments by Booking.com service fee deducted. | [optional] |
| **processing_fee** | **Float** |  | [optional] |
| **bank_destination** | **String** | Masked bank account the payout was sent to. | [optional] |
| **statement_id** | **String** | Booking.com&#39;s own statement id. | [optional] |
| **payments_api** | **Object** | The same breakdown as the row&#39;s &#x60;bookingPaymentsApi&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::TransactionDetailsBooking.new(
  commission: null,
  payment_service_fee: null,
  processing_fee: null,
  bank_destination: null,
  statement_id: null,
  payments_api: null
)
```

