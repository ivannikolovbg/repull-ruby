# Repull::CreateAirbnbListingRoomRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **room_number** | **Integer** | The room&#39;s position among the listing&#39;s rooms. Airbnb keys rooms of the same type by this number, so two bedrooms are 1 and 2. |  |
| **room_type** | **String** | Airbnb room type. Every type Airbnb returns on synced listings is accepted, e.g. &#x60;full_bathroom&#x60;, &#x60;half_bathroom&#x60;, &#x60;exterior&#x60;, &#x60;kitchenette&#x60;, &#x60;pool&#x60;. |  |
| **beds** | [**Array&lt;UpdateAirbnbListingRoomRequestBedsInner&gt;**](UpdateAirbnbListingRoomRequestBedsInner.md) | The room&#39;s whole sleeping arrangement. Replaces what is there — send every bed, not just the changed one. | [optional] |
| **room_amenities** | [**Array&lt;UpdateAirbnbListingRoomRequestRoomAmenitiesInner&gt;**](UpdateAirbnbListingRoomRequestRoomAmenitiesInner.md) | Amenities attached to this room, not to the listing. Once Airbnb accepts them they are kept in Repull&#39;s copy and returned as &#x60;roomAmenities&#x60; on &#x60;GET …/rooms&#x60;. | [optional] |
| **is_private** | **Boolean** |  | [optional] |
| **metadata** | **Hash&lt;String, Object&gt;** |  | [optional] |
| **listing_id** | [**UploadAirbnbListingPhotosRequestPhotosInnerListingId**](UploadAirbnbListingPhotosRequestPhotosInnerListingId.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CreateAirbnbListingRoomRequest.new(
  room_number: null,
  room_type: null,
  beds: null,
  room_amenities: null,
  is_private: null,
  metadata: null,
  listing_id: null
)
```

