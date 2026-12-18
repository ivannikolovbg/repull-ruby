# Repull::BookingRoomSettingsResponseOccupancy

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **max_guests** | **Integer** |  | [optional] |
| **max_adults** | **Integer** |  | [optional] |
| **max_children** | **Integer** |  | [optional] |
| **max_infants** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingRoomSettingsResponseOccupancy.new(
  max_guests: 3,
  max_adults: 2,
  max_children: 1,
  max_infants: 1
)
```

