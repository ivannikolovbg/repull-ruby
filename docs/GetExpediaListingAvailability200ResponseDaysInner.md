# Repull::GetExpediaListingAvailability200ResponseDaysInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **date** | **Date** |  | [optional] |
| **available** | **Boolean** | The unit is free (counts toward the room type&#39;s units on Expedia). | [optional] |
| **available_units** | **Integer** |  | [optional] |
| **price** | **Float** | The price Expedia gets for this unit: the listing&#39;s Expedia price when set, else its base price. | [optional] |
| **base_price** | **Float** |  | [optional] |
| **min_nights** | **Integer** |  | [optional] |
| **max_nights** | **Integer** |  | [optional] |
| **closed_to_arrival** | **Boolean** |  | [optional] |
| **closed_to_departure** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaListingAvailability200ResponseDaysInner.new(
  date: null,
  available: null,
  available_units: null,
  price: null,
  base_price: null,
  min_nights: null,
  max_nights: null,
  closed_to_arrival: null,
  closed_to_departure: null
)
```

