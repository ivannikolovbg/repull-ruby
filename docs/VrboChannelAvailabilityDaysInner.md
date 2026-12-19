# Repull::VrboChannelAvailabilityDaysInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **date** | **Date** |  | [optional] |
| **available** | **Boolean** | Null when Vrbo did not return the bookings and blocks (&#x60;warning&#x60;). | [optional] |
| **price** | **Float** |  | [optional] |
| **min_nights** | **Integer** |  | [optional] |
| **available_units** | **Integer** |  | [optional] |
| **max_nights** | **Integer** | Always null: Vrbo has no per-night maximum stay. | [optional] |
| **closed_to_arrival** | **Boolean** |  | [optional] |
| **closed_to_departure** | **Boolean** |  | [optional] |
| **availability_type** | **String** |  | [optional] |
| **blocked_by** | **String** | &#x60;reservation&#x60;, &#x60;block&#x60; or &#x60;ical&#x60;, as Vrbo reports it. | [optional] |
| **reservation_ref** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::VrboChannelAvailabilityDaysInner.new(
  date: null,
  available: null,
  price: null,
  min_nights: null,
  available_units: null,
  max_nights: null,
  closed_to_arrival: null,
  closed_to_departure: null,
  availability_type: null,
  blocked_by: null,
  reservation_ref: null
)
```

