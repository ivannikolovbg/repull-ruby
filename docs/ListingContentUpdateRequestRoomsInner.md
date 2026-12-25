# Repull::ListingContentUpdateRequestRoomsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | A string, like every Repull id (a number is accepted too). Keep this existing room (&#x60;rooms[].id&#x60; from a read) and the photos assigned to it. A room sent without &#x60;id&#x60; keeps the id of an existing room with the same &#x60;roomType&#x60; and &#x60;roomNumber&#x60;; any other room is new. A room left out is deleted and its photos lose their &#x60;roomId&#x60;. An id that is not one of the listing&#39;s rooms is refused with &#x60;422 invalid_params&#x60; naming &#x60;rooms[i].id&#x60;. | [optional] |
| **room_type** | **String** | e.g. &#x60;bedroom&#x60;, &#x60;full_bathroom&#x60;, &#x60;half_bathroom&#x60;, &#x60;living_room&#x60;, &#x60;kitchen&#x60;. Not a closed list — Airbnb validates it at publish and its refusal comes back in the publish result. |  |
| **room_name** | **String** | Your own label, e.g. \&quot;Primary bedroom\&quot;. | [optional] |
| **room_number** | **Integer** | Order among rooms of the same type, from 1. | [optional] |
| **is_private** | **Boolean** | Whether the room is private to the guest. | [optional] |
| **beds** | [**Array&lt;ListingContentUpdateRequestRoomsInnerBedsInner&gt;**](ListingContentUpdateRequestRoomsInnerBedsInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestRoomsInner.new(
  id: 7101,
  room_type: bedroom,
  room_name: null,
  room_number: null,
  is_private: null,
  beds: null
)
```

