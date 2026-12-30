# Repull::AccountCardVaultSuspendedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reason** | **String** |  |  |
| **pay_url** | **String** | Where to pay the unpaid invoice. | [optional] |
| **docs_url** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AccountCardVaultSuspendedPayload.new(
  reason: null,
  pay_url: null,
  docs_url: null
)
```

