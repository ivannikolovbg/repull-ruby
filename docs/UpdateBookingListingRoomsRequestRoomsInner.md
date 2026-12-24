# Repull::UpdateBookingListingRoomsRequestRoomsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **room_type** | **String** | &#x60;studio&#x60; is the one room of a single-room unit type (a Studio, a Double Room …): send it alone. Booking.com keeps bathrooms apart (&#x60;bathrooms&#x60; on &#x60;PATCH /v1/channels/booking/properties/{id}/rooms/{roomId}&#x60;). |  |
| **beds** | [**Array&lt;UpdateBookingListingRoomsRequestRoomsInnerBedsInner&gt;**](UpdateBookingListingRoomsRequestRoomsInnerBedsInner.md) | Each bed type once, with its quantity. A bedroom and a studio need at least one bed; a living room may have none. |  |

## Example

```ruby
require 'repull'

instance = Repull::UpdateBookingListingRoomsRequestRoomsInner.new(
  room_type: null,
  beds: null
)
```

