# Repull::LedgerFreshnessAccountsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **platform** | **String** |  | [optional] |
| **account_id** | **String** | Airbnb host id, &#x60;vrbo:…&#x60; handle, or Expedia property id. Null for Booking.com, whose payouts arrive for the workspace as a whole. | [optional] |
| **account_name** | **String** |  | [optional] |
| **last_synced_at** | **Time** |  | [optional] |
| **stale** | **Boolean** |  | [optional] |
| **reason** | **String** |  | [optional] |
| **fix_url** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::LedgerFreshnessAccountsInner.new(
  platform: null,
  account_id: null,
  account_name: null,
  last_synced_at: null,
  stale: null,
  reason: null,
  fix_url: null
)
```

