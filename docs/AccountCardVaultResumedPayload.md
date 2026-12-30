# Repull::AccountCardVaultResumedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **tokenized** | **Integer** | Cards that arrived while suspended and were tokenized now. |  |
| **suspended_at** | **Time** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AccountCardVaultResumedPayload.new(
  tokenized: null,
  suspended_at: null
)
```

