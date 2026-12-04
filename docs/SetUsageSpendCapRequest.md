# Repull::SetUsageSpendCapRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **monthly_cap_usd** | **Float** | The cap in USD (rounded to cents). &#x60;null&#x60; removes the cap. |  |

## Example

```ruby
require 'repull'

instance = Repull::SetUsageSpendCapRequest.new(
  monthly_cap_usd: 50
)
```

