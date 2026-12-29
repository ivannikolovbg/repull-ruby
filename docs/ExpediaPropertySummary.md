# Repull::ExpediaPropertySummary

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  | [optional] |
| **connection_id** | **String** |  | [optional] |
| **name** | **String** |  | [optional] |
| **city** | **String** |  | [optional] |
| **country** | **String** |  | [optional] |
| **currency** | **String** |  | [optional] |
| **business_model** | **String** | Partner Central&#39;s payment model, e.g. &#x60;ExpediaCollect&#x60; or &#x60;HotelCollect&#x60;. | [optional] |
| **status** | **String** | &#x60;in_review&#x60; until Expedia approves a new property, then &#x60;active&#x60;. | [optional] |
| **sync_enabled** | **Boolean** |  | [optional] |
| **last_synced_at** | **Time** |  | [optional] |
| **calendar** | [**ExpediaPropertyCalendarAccess**](ExpediaPropertyCalendarAccess.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaPropertySummary.new(
  property_id: 139346196,
  connection_id: expedia:12,
  name: null,
  city: null,
  country: null,
  currency: null,
  business_model: null,
  status: null,
  sync_enabled: null,
  last_synced_at: null,
  calendar: null
)
```

