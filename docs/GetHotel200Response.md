# Repull::GetHotel200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | A Repull hotel id, &#x60;booking:&lt;hotelId&gt;&#x60; for a Booking.com property, or &#x60;airbnb:&lt;propertyId&gt;&#x60; for an Airbnb property. | [optional] |
| **name** | **String** |  | [optional] |
| **source** | **String** | &#x60;pms&#x60;: a hotel PMS (Cloudbeds, Mews) owns rooms and room counts. &#x60;booking&#x60;: a Booking.com property; room counts are the room count on Booking.com. &#x60;airbnb&#x60;: listings Airbnb grouped into one property (B&amp;B and serviced apartments sharing a host and an address); the property&#39;s shared settings (check-in/out, house rules, Instant Book, cancellation, location) are the same for every room. | [optional] |
| **provider** | **String** |  | [optional] |
| **city** | **String** |  | [optional] |
| **room_type_count** | **Integer** |  | [optional] |
| **unit_count** | **Integer** | Rooms across all room types. | [optional] |
| **status** | **String** | Airbnb properties: &#x60;in_progress&#x60;, &#x60;activated&#x60; or &#x60;published&#x60;. Null for PMS and Booking.com hotels. | [optional] |
| **host_id** | **String** | Airbnb properties: the Airbnb account that owns it. Null otherwise. Full detail (rooms, limit, shared settings): &#x60;GET /v1/channels/airbnb/properties/{id}&#x60;. | [optional] |
| **room_types** | [**Array&lt;GetHotel200ResponseRoomTypesInner&gt;**](GetHotel200ResponseRoomTypesInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetHotel200Response.new(
  id: 30910,
  name: null,
  source: null,
  provider: cloudbeds,
  city: null,
  room_type_count: null,
  unit_count: null,
  status: in_progress,
  host_id: null,
  room_types: null
)
```

