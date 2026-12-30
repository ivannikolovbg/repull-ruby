# Repull::GetWorkspaceSettings200ResponseCardVault

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **enabled** | **Boolean** | Whether the card vault is on for this workspace (and its sub-workspaces). |  |
| **status** | **String** | &#x60;suspended&#x60;: a Repull invoice is unpaid — no new cards are tokenized and reveals are refused until it is paid. |  |
| **enabled_at** | **Time** |  |  |
| **enabled_by** | **String** | &#x60;apiKey:&lt;id&gt;&#x60; or &#x60;user:&lt;id&gt;&#x60;. |  |
| **delete_after_days** | **Integer** | Days after check-out before a card is deleted automatically. &#x60;null&#x60; keeps cards. Default 30. |  |
| **suspended_reason** | **String** |  |  |
| **pay_url** | **String** | Where to pay the unpaid invoice, while suspended. |  |
| **price_per_card** | [**GetWorkspaceSettings200ResponseCardVaultPricePerCard**](GetWorkspaceSettings200ResponseCardVaultPricePerCard.md) |  |  |
| **cards_to_tokenize** | **Integer** | While off: how many stored cards (current and future stays) turning it on would tokenize now, billed once each. | [optional] |
| **tokenized_now** | **Integer** | On the PATCH that turned it on: how many stored cards were tokenized at once. | [optional] |
| **usage** | [**GetWorkspaceSettings200ResponseCardVaultUsage**](GetWorkspaceSettings200ResponseCardVaultUsage.md) |  | [optional] |
| **docs_url** | **String** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetWorkspaceSettings200ResponseCardVault.new(
  enabled: null,
  status: null,
  enabled_at: null,
  enabled_by: null,
  delete_after_days: 30,
  suspended_reason: null,
  pay_url: null,
  price_per_card: null,
  cards_to_tokenize: 20,
  tokenized_now: 20,
  usage: null,
  docs_url: https://repull.dev/docs/card-vault
)
```

