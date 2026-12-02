# Repull::GetExpediaConnection200ResponseDataAccountsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **String** |  | [optional] |
| **account_name** | **String** |  | [optional] |
| **email** | **String** |  | [optional] |
| **status** | **String** |  | [optional] |
| **session_status** | **String** |  | [optional] |
| **error_message** | **String** |  | [optional] |
| **properties** | **Integer** |  | [optional] |
| **syncing_properties** | **Integer** |  | [optional] |
| **linked_units** | **Integer** |  | [optional] |
| **connected_at** | **String** |  | [optional] |
| **last_successful_call_at** | **String** |  | [optional] |
| **last_synced_at** | **String** |  | [optional] |
| **fix_url** | **String** |  | [optional] |
| **code_required** | [**GetExpediaConnection200ResponseDataAccountsInnerCodeRequired**](GetExpediaConnection200ResponseDataAccountsInnerCodeRequired.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaConnection200ResponseDataAccountsInner.new(
  account_id: expedia:1,
  account_name: null,
  email: null,
  status: null,
  session_status: null,
  error_message: null,
  properties: null,
  syncing_properties: null,
  linked_units: null,
  connected_at: null,
  last_successful_call_at: null,
  last_synced_at: null,
  fix_url: null,
  code_required: null
)
```

