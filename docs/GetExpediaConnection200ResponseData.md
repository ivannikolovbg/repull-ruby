# Repull::GetExpediaConnection200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** |  | [optional] |
| **account_count** | **Integer** |  | [optional] |
| **accounts** | [**Array&lt;GetExpediaConnection200ResponseDataAccountsInner&gt;**](GetExpediaConnection200ResponseDataAccountsInner.md) |  | [optional] |
| **fix_url** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaConnection200ResponseData.new(
  status: null,
  account_count: null,
  accounts: null,
  fix_url: null
)
```

