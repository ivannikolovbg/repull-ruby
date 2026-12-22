# Repull::LedgerRefreshAccount

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **platform** | **String** |  |  |
| **account_id** | **String** | Airbnb host id, &#x60;vrbo:…&#x60; / &#x60;booking_extranet:…&#x60; handle, or Expedia property id. | [optional] |
| **account_name** | **String** |  | [optional] |
| **status** | **String** |  |  |
| **reason** | **String** | Why it was skipped: &#x60;updated_by_booking&#x60;, &#x60;reconnect_required&#x60;, &#x60;listing_inactive&#x60;, &#x60;no_mapped_hotels&#x60;, &#x60;time_budget&#x60;. | [optional] |
| **count** | **Integer** | Lines written (refreshed accounts). | [optional] |
| **job_id** | **String** | The background read (queued accounts, when the channel gives one). | [optional] |
| **error** | [**SyncVrboTransactions200ResponseAccountsInnerError**](SyncVrboTransactions200ResponseAccountsInnerError.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::LedgerRefreshAccount.new(
  platform: null,
  account_id: null,
  account_name: null,
  status: null,
  reason: null,
  count: null,
  job_id: null,
  error: null
)
```

