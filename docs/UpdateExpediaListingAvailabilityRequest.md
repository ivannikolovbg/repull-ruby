# Repull::UpdateExpediaListingAvailabilityRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **dates** | **Array&lt;Date&gt;** |  |  |
| **price** | **Float** | Nightly base price. Expedia is sent it plus the property&#39;s Expedia markup. | [optional] |
| **min_nights** | **Integer** |  | [optional] |
| **max_nights** | **Integer** |  | [optional] |
| **available** | **Boolean** | Open (true) or close (false) the nights: a closed unit is not counted in the room type&#39;s units. | [optional] |
| **closed_to_arrival** | **Boolean** |  | [optional] |
| **closed_to_departure** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingAvailabilityRequest.new(
  dates: null,
  price: null,
  min_nights: null,
  max_nights: null,
  available: null,
  closed_to_arrival: null,
  closed_to_departure: null
)
```

