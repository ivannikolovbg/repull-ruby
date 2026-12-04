# Repull::SpendCap

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **monthly_cap_usd** | **Float** | The cap in USD; null &#x3D; no cap. |  |
| **spent_usd** | **Float** | Spent this month (UTC) on requests beyond the plan&#39;s quota, in USD. |  |
| **remaining_usd** | **Float** | Cap minus spend, never below 0; null without a cap. |  |
| **reached** | **Boolean** | Requests past the quota are being refused with &#x60;402 spend_cap_reached&#x60;. |  |
| **resets_at** | **Time** | When the month, and the spend, reset. |  |

## Example

```ruby
require 'repull'

instance = Repull::SpendCap.new(
  monthly_cap_usd: 50,
  spent_usd: 12.4,
  remaining_usd: 37.6,
  reached: false,
  resets_at: 2027-01-01T00:00Z
)
```

