# Repull::ListAirbnbListingRooms200ResponseDataInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull&#39;s id for the stored room. |  |
| **listing_airbnb_id** | **String** | Repull&#39;s id for the Airbnb connection of the listing. |  |
| **room_id** | **String** | Airbnb&#39;s room id — the &#x60;?roomId&#x3D;&#x60; of PUT and DELETE. |  |
| **room_type** | **String** | Airbnb&#39;s room type, e.g. &#x60;bedroom&#x60;, &#x60;full_bathroom&#x60;, &#x60;half_bathroom&#x60;, &#x60;exterior&#x60;. |  |
| **room_number** | **Integer** | The room&#39;s position among the listing&#39;s rooms of the same type, from 1, in Airbnb&#39;s order — what Airbnb shows as \&quot;Bedroom 2\&quot;. Airbnb does not return the number a room was created with, so this is worked out from Airbnb&#39;s order on every read. |  |
| **is_private** | **Boolean** |  |  |
| **room_amenities** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | The room&#39;s fixtures as last written through &#x60;POST&#x60;/&#x60;PUT …/rooms&#x60; (&#x60;room_amenities&#x60;). Airbnb accepts them on a write but does not return them when rooms are read, so Repull keeps what it wrote, and a sync does not erase it. &#x60;null&#x60; when no fixtures were written through Repull. |  |
| **created_at** | **Time** |  |  |
| **updated_at** | **Time** |  |  |
| **room_accessibility_features** | **Array&lt;Object&gt;** | The room&#39;s accessibility features, exactly as Airbnb returns them on its rooms read. &#x60;[]&#x60; when the room has none; &#x60;null&#x60; until the listing is next synced after this field shipped (Dec 2026). |  |
| **beds** | [**Array&lt;ListAirbnbListingRooms200ResponseDataInnerBedsInner&gt;**](ListAirbnbListingRooms200ResponseDataInnerBedsInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ListAirbnbListingRooms200ResponseDataInner.new(
  id: null,
  listing_airbnb_id: null,
  room_id: 500123456,
  room_type: full_bathroom,
  room_number: 2,
  is_private: null,
  room_amenities: null,
  created_at: null,
  updated_at: null,
  room_accessibility_features: null,
  beds: null
)
```

