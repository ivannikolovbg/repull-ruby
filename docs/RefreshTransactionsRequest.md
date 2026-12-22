# Repull::RefreshTransactionsRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **platform** | **String** | Only this channel. Omit for every connected channel. | [optional] |
| **account** | **String** | Only this account, &#x60;provider:externalAccountId&#x60; (as &#x60;account&#x60; on a transaction). | [optional] |
| **account_id** | **String** | The same as &#x60;account&#x60;; a bare id needs &#x60;platform&#x60;. | [optional] |
| **start_date** | **Date** | Inclusive lower bound of what is read (YYYY-MM-DD). | [optional] |
| **end_date** | **Date** | Inclusive upper bound (YYYY-MM-DD). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RefreshTransactionsRequest.new(
  platform: null,
  account: airbnb:10000001,
  account_id: 10000001,
  start_date: null,
  end_date: null
)
```

