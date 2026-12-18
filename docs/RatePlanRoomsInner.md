# Repull::RatePlanRoomsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **room_id** | **String** |  | [optional] |
| **sellable** | **Boolean** | The channel sells this plan on this room now. | [optional] |
| **pricing_type** | **String** | Booking.com: how this room-rate is priced — &#x60;standard&#x60; (one price), &#x60;rlo&#x60; (one price with occupancy offsets), &#x60;obp&#x60; (a price per occupancy), &#x60;los&#x60; (a price per length of stay). Null when the plan is not sold on the room. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanRoomsInner.new(
  listing_id: null,
  room_id: null,
  sellable: null,
  pricing_type: null
)
```

