# Repull::ReportGuestMisconductRequestDamage

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type_id** | **Integer** | The damage type, a value from the category&#39;s &#x60;additionalFields&#x60;. |  |
| **cost** | **Float** | The cost of the damage, in the property&#39;s currency. |  |
| **unavailable** | **Boolean** | &#x60;true&#x60; when the damage made the property unavailable to the next guests. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReportGuestMisconductRequestDamage.new(
  type_id: 2,
  cost: 120.5,
  unavailable: null
)
```

