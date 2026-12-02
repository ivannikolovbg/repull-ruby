# Repull::AccountCreatedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **String** |  | [optional] |
| **provider** | **String** | PMS or channel provider id (e.g. airbnb, booking, hostaway). | [optional] |
| **access_type** | **String** |  | [optional] |
| **created_at** | **Time** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AccountCreatedPayload.new(
  account_id: acc_01HX5XPQ2K,
  provider: airbnb,
  access_type: full_access,
  created_at: 2026-05-01T12:00Z
)
```

