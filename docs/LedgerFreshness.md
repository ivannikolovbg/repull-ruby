# Repull::LedgerFreshness

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **last_synced_at** | **Time** |  | [optional] |
| **stale** | **Boolean** |  | [optional] |
| **reason** | **String** | &#x60;ok&#x60;, &#x60;partial_account_staleness&#x60;, &#x60;no_accounts&#x60;, &#x60;importing&#x60; (an account is still being imported; see &#x60;importNotice&#x60;), or the reason of the stale accounts (&#x60;never_synced&#x60;, &#x60;refreshing&#x60;, &#x60;reconnect_required&#x60;, &#x60;sync_lag_&gt;_24h&#x60;, …). | [optional] |
| **accounts** | [**Array&lt;LedgerFreshnessAccountsInner&gt;**](LedgerFreshnessAccountsInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::LedgerFreshness.new(
  last_synced_at: null,
  stale: null,
  reason: null,
  accounts: null
)
```

