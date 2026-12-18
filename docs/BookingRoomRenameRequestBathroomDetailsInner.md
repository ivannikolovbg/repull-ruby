# Repull::BookingRoomRenameRequestBathroomDetailsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** |  |  |
| **location** | **String** | Optional. A shared bathroom cannot be &#x60;ensuite&#x60;. Booking.com allows some locations only for some room types and says so when it refuses one. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingRoomRenameRequestBathroomDetailsInner.new(
  type: null,
  location: null
)
```

