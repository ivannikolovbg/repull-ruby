# Repull::Transaction

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **transaction_id** | **String** | Stable id of the transaction. Upsert on it. Airbnb rows: &#x60;c&lt;workspace&gt;:&lt;the line&#39;s Airbnb ledger id&gt;&#x60; (the ledger id alone is &#x60;details.airbnb.transactionId&#x60;); Expedia rows: &#x60;expedia:&lt;property id&gt;:payment:&lt;id&gt;&#x60; / &#x60;…:invoice:&lt;number&gt;&#x60;. |  |
| **platform** | **String** | Normalized channel: &#x60;airbnb&#x60;, &#x60;booking&#x60; (Booking.com, however connected — never &#x60;booking_extranet&#x60;), &#x60;vrbo&#x60; or &#x60;expedia&#x60; (other sources, such as website payments, pass through as stored). |  |
| **type** | **String** | Transaction type: &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Refund&#x60;, …. | [optional] |
| **is_payout** | **Boolean** | &#x60;true&#x60; when this is money that reached the host (a payout). |  |
| **status** | **String** | Normalized settlement status: &#x60;COMPLETED&#x60; (paid out), &#x60;RELEASED&#x60; (Airbnb released it and has not paid it out yet — the payout is held or accumulating toward the next one; it becomes &#x60;COMPLETED&#x60; under its payout), &#x60;UPCOMING&#x60; (not released / scheduled). The stored value passes through when it maps to none. | [optional] |
| **date** | **String** | Transaction / payout date: &#x60;YYYY-MM-DD&#x60;, an ISO timestamp (Airbnb), or Booking.com&#39;s display form. | [optional] |
| **currency** | **String** |  | [optional] |
| **amount** | **Float** | Net amount; for a payout, what the host received. | [optional] |
| **gross_amount** | **Float** | Guest-paid gross (payouts). | [optional] |
| **fees** | [**TransactionFees**](TransactionFees.md) |  |  |
| **payout** | [**TransactionPayout**](TransactionPayout.md) |  |  |
| **confirmation_code** | **String** |  | [optional] |
| **reservation_id** | **String** | The Repull reservation id, when the reservation is in the workspace. A string, like every id in API responses. | [optional] |
| **listing_id** | **String** | The Repull listing id. A string, like every id in API responses. The channel&#39;s own listing id is in &#x60;details&#x60; (e.g. &#x60;details.airbnb.airbnbListingId&#x60;). | [optional] |
| **on_inactive_listing** | **Boolean** | Deprecated: always &#x60;false&#x60;. Rows on listings inactive in Repull (not billed) are never served, so no row is on one. Activate the listings to see their rows. | [optional] |
| **collapsed_line_count** | **Integer** | Deprecated: always &#x60;null&#x60;. Rows on inactive listings are no longer summed into one row. | [optional] |
| **synced_at** | **Time** |  | [optional] |
| **account** | [**RecordAccount**](RecordAccount.md) | The connected account this row belongs to — the same block as on reservations and webhooks (Airbnb: the host; Booking.com: the hotel&#39;s account; Vrbo: the sign-in; Expedia: the Partner Central login, &#x60;hotelId&#x60; the property). Filter on it with &#x60;?account&#x3D;&#x60;. Null when it cannot be resolved. | [optional] |
| **details** | [**TransactionDetails**](TransactionDetails.md) | The channel&#39;s own fields (always on &#x60;GET /v1/transactions&#x60;; not on the deprecated per-channel endpoints). | [optional] |
| **booking_payments_api** | [**TransactionBookingPaymentsApi**](TransactionBookingPaymentsApi.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::Transaction.new(
  transaction_id: booking_payout_1234567890_bank_transfer,
  platform: booking,
  type: Payout,
  is_payout: null,
  status: COMPLETED,
  date: 27 Aug 2026,
  currency: NOK,
  amount: 18597.12,
  gross_amount: 22272,
  fees: null,
  payout: null,
  confirmation_code: 1234567890,
  reservation_id: 900123,
  listing_id: 12345,
  on_inactive_listing: null,
  collapsed_line_count: null,
  synced_at: null,
  account: null,
  details: null,
  booking_payments_api: null
)
```

