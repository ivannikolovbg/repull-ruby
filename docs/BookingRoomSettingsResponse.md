# Repull::BookingRoomSettingsResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **hotel_id** | **String** |  | [optional] |
| **listing_id** | **String** |  | [optional] |
| **room_id** | **String** |  | [optional] |
| **occupancy** | [**BookingRoomSettingsResponseOccupancy**](BookingRoomSettingsResponseOccupancy.md) |  | [optional] |
| **bathrooms** | [**Array&lt;BookingRoomSettingsResponseBathroomsInner&gt;**](BookingRoomSettingsResponseBathroomsInner.md) |  | [optional] |
| **changed** | **Array&lt;String&gt;** | PATCH only: what reached Booking.com. Empty when the room already had these values. | [optional] |
| **errors** | **Hash&lt;String, String&gt;** | PATCH only: a part Booking.com refused while another part landed, with Booking.com&#39;s reason. | [optional] |
| **stored_on_listing_id** | **String** | PATCH only: the listing that owns this room now stores the same values, so &#x60;POST /v1/listings/{id}/publish/booking&#x60; keeps them. Null when no listing in this workspace owns the room. | [optional] |
| **previous** | **Object** | PATCH only: the occupancy and bathrooms before the change. | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingRoomSettingsResponse.new(
  hotel_id: 17319836,
  listing_id: 30084,
  room_id: 1731983601,
  occupancy: null,
  bathrooms: null,
  changed: null,
  errors: null,
  stored_on_listing_id: null,
  previous: null,
  import_notice: null
)
```

