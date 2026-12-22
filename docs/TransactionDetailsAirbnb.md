# Repull::TransactionDetailsAirbnb

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **transaction_id** | **String** | The line&#39;s id on the Airbnb ledger: the payout id for a payout, &#x60;&lt;payoutId&gt;:&lt;type&gt;:&lt;confirmationCode&gt;:&lt;n&gt;&#x60; for a line. | [optional] |
| **account_name** | **String** |  | [optional] |
| **airbnb_listing_id** | **String** | Airbnb listing id (&#x60;listingId&#x60; on the row is the Repull listing). | [optional] |
| **listing_name** | **String** |  | [optional] |
| **guest_name** | **String** |  | [optional] |
| **nights** | **Integer** |  | [optional] |
| **reservation_start_date** | **Date** |  | [optional] |
| **description** | **String** | Airbnb&#39;s description: the stay dates, the resolution, or on a payout the payout method. | [optional] |
| **reference** | **String** | The resolution id on resolution payouts and adjustments. | [optional] |
| **line_index** | **Integer** | Position within the payout, from 1. Null on the payout row, unpaid lines, and history Repull read before its own ledger. | [optional] |
| **payout_id_synthetic** | **Boolean** | &#x60;true&#x60; when Airbnb sent no payout id (a payout netting to $0.00) and Repull derived a stable one. | [optional] |
| **gross_amount** | **Float** | Before Airbnb&#39;s host service fee: &#x60;amount - hostServiceFee&#x60;. | [optional] |
| **host_service_fee** | **Float** | Airbnb&#39;s host service fee, as a deduction (negative). Already taken out of &#x60;amount&#x60;. | [optional] |
| **cleaning_fee** | **Float** | Cleaning fee included in the line&#39;s gross. | [optional] |
| **unavailable_fields** | **Array&lt;String&gt;** | What Airbnb&#39;s transaction history does not carry: &#x60;taxes&#x60; (those Airbnb remits itself), &#x60;guest_paid_total&#x60;, &#x60;original_transaction_id&#x60;, &#x60;currency_conversion&#x60;, &#x60;management_fee&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::TransactionDetailsAirbnb.new(
  transaction_id: M-HQLLNSWKUWK7R:reservation:HMRQ8FC4YN:1,
  account_name: null,
  airbnb_listing_id: null,
  listing_name: null,
  guest_name: null,
  nights: null,
  reservation_start_date: null,
  description: null,
  reference: null,
  line_index: null,
  payout_id_synthetic: null,
  gross_amount: 48.05,
  host_service_fee: -7.45,
  cleaning_fee: null,
  unavailable_fields: null
)
```

