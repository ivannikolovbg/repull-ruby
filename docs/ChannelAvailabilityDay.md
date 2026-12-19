# Repull::ChannelAvailabilityDay

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **date** | **Date** |  |  |
| **available** | **Boolean** | The room is open, has rooms to sell, and at least one rate plan is open. |  |
| **price** | **Float** | The lead rate plan&#39;s price. Null when Booking.com reports none. |  |
| **min_nights** | **Integer** |  |  |
| **available_units** | **Integer** | Rooms left to sell when &#x60;available&#x60;, else 0. |  |
| **max_nights** | **Integer** |  |  |
| **closed_to_arrival** | **Boolean** |  |  |
| **closed_to_departure** | **Boolean** |  |  |
| **rooms_to_sell** | **Integer** | Rooms Booking.com has left to sell. On a per-rate read (&#x60;room_level&#x3D;false&#x60;) Booking.com&#39;s own figure is less reliable. |  |
| **booked** | **Integer** | Rooms booked this night, across rate plans. |  |
| **rates** | [**Array&lt;ChannelRatePlanNight&gt;**](ChannelRatePlanNight.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ChannelAvailabilityDay.new(
  date: null,
  available: null,
  price: null,
  min_nights: null,
  available_units: null,
  max_nights: null,
  closed_to_arrival: null,
  closed_to_departure: null,
  rooms_to_sell: null,
  booked: null,
  rates: null
)
```

