# Repull::ExpediaPropertyListItem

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
| **units** | **Integer** | Units Expedia sells of the property: the sum of its room types&#39; units. &#x60;null&#x60; while any room type&#39;s count is unknown (no count from Partner Central and no listing mapped as its units). |  |
| **room_types** | [**Array&lt;ExpediaPropertyListItemAllOfRoomTypes&gt;**](ExpediaPropertyListItemAllOfRoomTypes.md) | The property&#39;s room types and the units of each, as &#x60;GET /v1/channels/expedia/properties/{propertyId}&#x60; counts them. Empty until the property has been read from Partner Central. |  |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaPropertyListItem.new(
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
  calendar: null,
  units: 3,
  room_types: null
)
```

