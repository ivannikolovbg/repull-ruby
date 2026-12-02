# Repull::ExpediaCreatePropertyRequestPropertyAllOfTax

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **legal_name** | **String** |  |  |
| **registered** | **Boolean** | Registered for tax (VAT/GST) in the property&#39;s country. |  |
| **tax_id** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaCreatePropertyRequestPropertyAllOfTax.new(
  legal_name: null,
  registered: null,
  tax_id: null
)
```

