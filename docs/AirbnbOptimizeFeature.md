# Repull::AirbnbOptimizeFeature

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **state** | **String** | &#x60;enabled&#x60;: Airbnb sends opportunities for this account. &#x60;not_enabled&#x60;: Airbnb has not switched it on yet (checked again daily). &#x60;unknown&#x60;: not checked yet. |  |
| **checked_at** | **Time** | When Repull last asked Airbnb. |  |
| **enabled_accounts** | **Integer** | Workspace list only: connected Airbnb accounts Airbnb has enabled. | [optional] |
| **not_enabled_accounts** | **Integer** | Workspace list only: connected Airbnb accounts Airbnb has not enabled yet. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeFeature.new(
  state: null,
  checked_at: null,
  enabled_accounts: null,
  not_enabled_accounts: null
)
```

