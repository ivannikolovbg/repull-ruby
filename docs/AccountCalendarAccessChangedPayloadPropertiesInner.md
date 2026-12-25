# Repull::AccountCalendarAccessChangedPayloadPropertiesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | The Expedia property ID (&#x60;propertyId&#x60; on &#x60;GET /v1/channels/expedia/properties&#x60;). |  |
| **calendar** | [**ExpediaPropertyCalendarAccess**](ExpediaPropertyCalendarAccess.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AccountCalendarAccessChangedPayloadPropertiesInner.new(
  property_id: null,
  calendar: null
)
```

