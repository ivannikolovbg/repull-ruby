# Repull::ListGuestMisconductCategories200ResponseDataInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Send it as &#x60;categoryId&#x60;. |  |
| **title** | **String** |  |  |
| **subcategories** | [**Array&lt;ListGuestMisconductCategories200ResponseDataInnerSubcategoriesInner&gt;**](ListGuestMisconductCategories200ResponseDataInnerSubcategoriesInner.md) |  |  |
| **additional_fields** | [**Array&lt;ListGuestMisconductCategories200ResponseDataInnerAdditionalFieldsInner&gt;**](ListGuestMisconductCategories200ResponseDataInnerAdditionalFieldsInner.md) | Extra fields this category takes, as Booking.com describes them: &#x60;name&#x60;, &#x60;type&#x60;, &#x60;description&#x60; and, for a choice, &#x60;possibleValues&#x60; (&#x60;value&#x60;, &#x60;description&#x60;). |  |

## Example

```ruby
require 'repull'

instance = Repull::ListGuestMisconductCategories200ResponseDataInner.new(
  id: 3,
  title: Property damage,
  subcategories: null,
  additional_fields: null
)
```

