# Repull::BookingRoomNamesResponseNamesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **unit_name_id** | **String** | Send as &#x60;unitNameId&#x60; to rename. | [optional] |
| **name** | **String** |  | [optional] |
| **bedrooms** | **Integer** | Bedrooms the name states (0 for a studio); null when it states none. | [optional] |
| **current** | **Boolean** | The room has this name now. | [optional] |
| **in_use** | **Boolean** | Another room of the property has this name; Booking.com would refuse it (&#x60;409 room_name_taken&#x60;). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingRoomNamesResponseNamesInner.new(
  unit_name_id: 865,
  name: One-Bedroom Apartment,
  bedrooms: 1,
  current: null,
  in_use: null
)
```

