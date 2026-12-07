# Repull::BookingContentRulesChildrenRulesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **bed** | **String** | &#x60;existing_bed&#x60;, &#x60;crib&#x60; or &#x60;extra_bed&#x60;. | [optional] |
| **from_age** | **Integer** |  | [optional] |
| **to_age** | **Integer** |  | [optional] |
| **price** | **String** |  | [optional] |
| **price_type** | **String** | e.g. &#x60;free&#x60;. | [optional] |
| **price_mode** | **String** | e.g. &#x60;per_night&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingContentRulesChildrenRulesInner.new(
  bed: null,
  from_age: null,
  to_age: null,
  price: null,
  price_type: null,
  price_mode: null
)
```

