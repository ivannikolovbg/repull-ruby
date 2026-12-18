# Repull::BookingRoomRenameRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **max_guests** | **Integer** | Max guests in the room. | [optional] |
| **max_adults** | **Integer** | Max adults, at most max guests. Booking.com prices an RLO rate for up to this many adults. | [optional] |
| **max_children** | **Integer** | Max children (ages 3-17), at most max guests. Infants are left as they are. | [optional] |
| **bathrooms** | **Integer** | How many bathrooms the room has. Booking.com&#39;s existing bathrooms (and where they are) are kept; private ones are added or the last ones removed to reach the count. Send this or &#x60;bathroomDetails&#x60;. | [optional] |
| **bathroom_details** | [**Array&lt;BookingRoomRenameRequestBathroomDetailsInner&gt;**](BookingRoomRenameRequestBathroomDetailsInner.md) | The room&#39;s bathrooms, exactly: replaces what Booking.com has. &#x60;[]&#x60; removes them all. Send this or &#x60;bathrooms&#x60;. | [optional] |
| **unit_name_id** | **Integer** | Booking.com unit name id, from &#x60;GET …/rooms/{roomId}/names&#x60;. | [optional] |
| **name** | **String** | The exact text of a Booking.com unit name (case-insensitive), resolved to its id. | [optional] |
| **unit_type_id** | **Integer** | Change the room&#39;s unit type too (one of &#x60;unitTypes[].unitTypeId&#x60; from &#x60;GET …/rooms/{roomId}/names&#x60;). Needs a name of that type. The room&#39;s beds and sub-rooms stay as they are. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingRoomRenameRequest.new(
  max_guests: 6,
  max_adults: 4,
  max_children: 2,
  bathrooms: 2,
  bathroom_details: [{&quot;type&quot;:&quot;private&quot;,&quot;location&quot;:&quot;ensuite&quot;},{&quot;type&quot;:&quot;private&quot;,&quot;location&quot;:&quot;inside_the_unit&quot;}],
  unit_name_id: 865,
  name: One-Bedroom Apartment,
  unit_type_id: 29
)
```

