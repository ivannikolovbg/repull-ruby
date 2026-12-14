# Repull::ListGuestMisconductCategories200ResponseDataInnerAdditionalFieldsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** |  | [optional] |
| **type** | **String** |  | [optional] |
| **description** | **String** |  | [optional] |
| **possible_values** | [**Array&lt;GuestMisconductFieldPossibleValue&gt;**](GuestMisconductFieldPossibleValue.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListGuestMisconductCategories200ResponseDataInnerAdditionalFieldsInner.new(
  name: damage_type,
  type: enum,
  description: null,
  possible_values: null
)
```

