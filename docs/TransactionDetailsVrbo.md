# Repull::TransactionDetailsVrbo

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **transaction_id** | **String** | The line&#39;s id on the Vrbo ledger (the same as the row&#39;s &#x60;transactionId&#x60;). | [optional] |
| **account_name** | **String** |  | [optional] |
| **vrbo_listing_number** | **String** |  | [optional] |
| **guest_name** | **String** |  | [optional] |
| **upcoming_status** | **String** | On a scheduled payout: Vrbo&#39;s status (&#x60;Scheduled&#x60;, &#x60;Blocked&#x60;, …). | [optional] |
| **bank_destination** | **String** | The bank account, as Vrbo shows it (masked). | [optional] |
| **line_index** | **Integer** |  | [optional] |
| **unavailable_fields** | **Array&lt;String&gt;** | What Vrbo&#39;s payout reports do not carry: the fee split per booking, taxes, the stay&#39;s nights and dates. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::TransactionDetailsVrbo.new(
  transaction_id: null,
  account_name: null,
  vrbo_listing_number: null,
  guest_name: null,
  upcoming_status: null,
  bank_destination: null,
  line_index: null,
  unavailable_fields: null
)
```

