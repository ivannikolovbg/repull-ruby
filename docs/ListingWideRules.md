# Repull::ListingWideRules

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **requests_during_stay** | **String** |  | [optional] |
| **local_rules** | [**ListingWideRulesLocalRules**](ListingWideRulesLocalRules.md) |  | [optional] |
| **quiet_hours** | [**ListingWideRulesQuietHours**](ListingWideRulesQuietHours.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingWideRules.new(
  requests_during_stay: null,
  local_rules: null,
  quiet_hours: null
)
```

