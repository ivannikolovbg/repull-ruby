# Repull::BookingContentRulesChildren

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **allowed** | **Boolean** |  | [optional] |
| **min_age** | **Integer** |  | [optional] |
| **cribs** | **Boolean** |  | [optional] |
| **extra_beds** | **Boolean** |  | [optional] |
| **rules** | [**Array&lt;BookingContentRulesChildrenRulesInner&gt;**](BookingContentRulesChildrenRulesInner.md) | Per-age prices for children in existing beds, cribs and extra beds. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingContentRulesChildren.new(
  allowed: null,
  min_age: null,
  cribs: null,
  extra_beds: null,
  rules: null
)
```

