# Repull::TransactionDetailsExpedia

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  | [optional] |
| **kind** | **String** | &#x60;payment&#x60;: Expedia paid the property. &#x60;invoice&#x60;: the property owes Expedia (stays it collected itself). | [optional] |
| **payment_method** | **String** |  | [optional] |
| **balance_due** | **Float** | On an invoice: what is still owed. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::TransactionDetailsExpedia.new(
  property_id: null,
  kind: null,
  payment_method: null,
  balance_due: null
)
```

