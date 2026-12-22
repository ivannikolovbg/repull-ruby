# Repull::TransactionPayout

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **payout_id** | **String** | Reference of the payout this row belongs to. A payout row carries its own reference, so a payout and the lines it paid share one value (group on it to reconcile a deposit). |  |
| **payout_date** | **String** |  |  |
| **paid_out_amount** | **Float** | On a payout row: the net paid out to the host. When an Airbnb payout also paid lines on listings inactive in Repull (not served), the sum of the lines served, not the bank transfer. |  |
| **bank_destination** | **String** | Masked destination bank account the payout was sent to (Booking.com payouts, from the statement PDF). Null on channels/rows without one. | [optional] |
| **statement_url** | **String** | Repull-hosted download link for the original payout statement PDF (the authoritative settlement record). Add &#x60;?format&#x3D;csv&#x60; for the CSV. Served by &#x60;GET /v1/transactions/{id}/statement&#x60; — no channel session needed. Null when none is stored. | [optional] |
| **statement_id** | **String** | The channel&#39;s own numeric statement id (Booking.com, e.g. \&quot;010747030095\&quot;). Null when none. | [optional] |
| **statement_unavailable_reason** | **String** | Why &#x60;statementUrl&#x60; is null although a statement is stored: &#x60;covers_inactive_listings&#x60; — the statement also lists bookings on listings inactive in Repull, and a statement cannot be redacted (&#x60;GET /v1/transactions/{id}/statement&#x60; answers &#x60;403 listing_inactive&#x60;). Activate those listings to download it. Null otherwise. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::TransactionPayout.new(
  payout_id: gkvDj0Jm9ZaA6IiO,
  payout_date: null,
  paid_out_amount: 18597.12,
  bank_destination: NO***********404,
  statement_url: null,
  statement_id: 010747030095,
  statement_unavailable_reason: null
)
```

