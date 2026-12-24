# Repull::GetAirbnbProperty200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  | [optional] |
| **hotel_id** | **String** |  | [optional] |
| **host_id** | **String** |  | [optional] |
| **type** | **String** |  | [optional] |
| **status** | **String** | &#x60;in_progress&#x60; until activated (not visible to guests); &#x60;published&#x60; once a room is published. | [optional] |
| **name** | **String** |  | [optional] |
| **cover_photo_url** | **String** |  | [optional] |
| **unit_limit** | **Integer** | Rooms Airbnb allows: 30, or 5 for a B&amp;B in France. | [optional] |
| **units_used** | **Integer** | Rooms in the property now (Airbnb&#39;s live count). | [optional] |
| **rooms** | [**Array&lt;GetAirbnbProperty200ResponseRoomsInner&gt;**](GetAirbnbProperty200ResponseRoomsInner.md) |  | [optional] |
| **attributes** | [**GetAirbnbProperty200ResponseAttributes**](GetAirbnbProperty200ResponseAttributes.md) |  | [optional] |
| **descriptions** | [**GetAirbnbProperty200ResponseDescriptions**](GetAirbnbProperty200ResponseDescriptions.md) |  | [optional] |
| **spaces** | [**Array&lt;GetAirbnbProperty200ResponseSpacesInner&gt;**](GetAirbnbProperty200ResponseSpacesInner.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbProperty200Response.new(
  property_id: 1516536547027629608,
  hotel_id: airbnb:1516536547027629608,
  host_id: 22756813,
  type: BNB,
  status: null,
  name: null,
  cover_photo_url: null,
  unit_limit: 30,
  units_used: 3,
  rooms: null,
  attributes: null,
  descriptions: null,
  spaces: null,
  import_notice: null
)
```

