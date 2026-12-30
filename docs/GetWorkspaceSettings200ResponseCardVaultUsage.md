# Repull::GetWorkspaceSettings200ResponseCardVaultUsage

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **period_start** | **Time** |  | [optional] |
| **tokenized_this_period** | **Integer** |  | [optional] |
| **tokenized_all_time** | **Integer** |  | [optional] |
| **reveals_last30_days** | **Integer** |  | [optional] |
| **last_reveal_at** | **Time** |  | [optional] |
| **cost_this_period_usd** | **Float** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetWorkspaceSettings200ResponseCardVaultUsage.new(
  period_start: null,
  tokenized_this_period: null,
  tokenized_all_time: null,
  reveals_last30_days: null,
  last_reveal_at: null,
  cost_this_period_usd: null
)
```

