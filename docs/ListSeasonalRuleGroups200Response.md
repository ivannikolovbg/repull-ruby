# Repull::ListSeasonalRuleGroups200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | **Hash&lt;String, Object&gt;** | Airbnb&#39;s answer as Airbnb returns it, keys camelCased. |  |
| **account** | **String** | The Airbnb account the groups belong to. |  |
| **pricing_model** | **String** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ListSeasonalRuleGroups200Response.new(
  data: null,
  account: airbnb:11122233,
  pricing_model: null
)
```

