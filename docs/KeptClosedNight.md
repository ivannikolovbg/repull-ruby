# Repull::KeptClosedNight

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** | The listing (property) the night belongs to. |  |
| **date** | **Date** |  |  |
| **reason** | **String** | &#x60;reservation_holds_night&#x60;: a reservation sits on this night (its check-out day is not held). |  |
| **reservation** | [**KeptClosedNightReservation**](KeptClosedNightReservation.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::KeptClosedNight.new(
  listing_id: null,
  date: null,
  reason: null,
  reservation: null
)
```

