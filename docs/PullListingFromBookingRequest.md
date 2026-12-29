# Repull::PullListingFromBookingRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **hotel_id** | **String** | The Booking.com property to pull from, when the listing is mapped under several. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PullListingFromBookingRequest.new(
  hotel_id: 1234567
)
```

