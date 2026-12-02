# Repull::ExpediaPropertyUpdateParking

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **available** | **Boolean** |  | [optional] |
| **price** | **Float** | Omit for free parking. | [optional] |
| **per** | **String** |  | [optional][default to &#39;day&#39;] |
| **covered** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaPropertyUpdateParking.new(
  available: null,
  price: null,
  per: null,
  covered: null
)
```

