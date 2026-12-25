# Repull::KeptClosedNight

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** | The listing (property) the night belongs to. |  |
| **date** | **Date** |  |  |
| **reason** | **String** | &#x60;reservation_holds_night&#x60;: a reservation sits on this night (its check-out day is not held). &#x60;airbnb_exclusive&#x60;: held for Airbnb by Optimize for Airbnb, so closed on &#x60;channel&#x60;. &#x60;channel_close_out&#x60;: closed on &#x60;channel&#x60; by a close-out for that channel. |  |
| **channel** | **String** | On &#x60;airbnb_exclusive&#x60; and &#x60;channel_close_out&#x60;: the channel the night was sent closed to. Absent on &#x60;reservation_holds_night&#x60; (closed everywhere). | [optional] |
| **reservation** | [**KeptClosedNightReservation**](KeptClosedNightReservation.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::KeptClosedNight.new(
  listing_id: null,
  date: null,
  reason: null,
  channel: booking,
  reservation: null
)
```

