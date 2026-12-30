# Repull::GetCard200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **token** | **String** | The card token (&#x60;card_…&#x60;). &#x60;null&#x60; only while the vault is suspended and the card has not been tokenized yet (&#x60;status: \&quot;vault_suspended\&quot;&#x60;). |  |
| **brand** | **String** | Card brand as the channel reports it. |  |
| **last4** | **String** | Last 4 digits. |  |
| **exp_month** | **Integer** |  |  |
| **exp_year** | **Integer** |  |  |
| **holder_name** | **String** |  |  |
| **is_virtual** | **Boolean** | A channel&#39;s one-off virtual card (for example Expedia Collect or a Booking.com virtual card). |  |
| **chargeable_from** | **Date** | First day a virtual card can be charged (YYYY-MM-DD). |  |
| **status** | **String** | &#x60;active&#x60; — stored, can be revealed. &#x60;deleted&#x60; — number and security code wiped (&#x60;DELETE /v1/cards/{token}&#x60; or &#x60;deleteAfterDays&#x60; after check-out). &#x60;expired&#x60; — the card&#39;s expiry month has passed. &#x60;vault_suspended&#x60; — the card arrived while the vault was suspended for an unpaid invoice; it is tokenized when the invoice is paid. |  |
| **reservation_id** | **String** |  |  |
| **tokenized_at** | **Time** |  |  |
| **deleted_at** | **Time** |  |  |
| **reveals** | [**Array&lt;GetCard200ResponseAllOfRevealsInner&gt;**](GetCard200ResponseAllOfRevealsInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetCard200Response.new(
  token: card_7Hq2LmX9pR4tVb8KzN3wYc6D,
  brand: mastercard,
  last4: 4444,
  exp_month: 3,
  exp_year: 2027,
  holder_name: Expedia VirtualCard,
  is_virtual: true,
  chargeable_from: Sun Jan 10 00:00:00 UTC 2027,
  status: active,
  reservation_id: 700501,
  tokenized_at: 2026-12-30T17:00Z,
  deleted_at: null,
  reveals: null
)
```

