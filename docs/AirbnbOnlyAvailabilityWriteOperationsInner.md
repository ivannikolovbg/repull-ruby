# Repull::AirbnbOnlyAvailabilityWriteOperationsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **dates** | **Array&lt;String&gt;** | ISO dates, or inclusive ranges &#x60;YYYY-MM-DD:YYYY-MM-DD&#x60;. | [optional] |
| **start_date** | **Date** |  | [optional] |
| **end_date** | **Date** | Inclusive. | [optional] |
| **available** | **Boolean** |  | [optional] |
| **price** | **Float** | Nightly price in the listing currency. | [optional] |
| **min_nights** | **Integer** | 1-1125, or -1 to use the listing default. | [optional] |
| **max_nights** | **Integer** | 1-1125, or -1 to use the listing default. | [optional] |
| **closed_to_arrival** | **Boolean** |  | [optional] |
| **closed_to_departure** | **Boolean** |  | [optional] |
| **busy_subtype** | **String** | Why a blocked night is blocked. Defaults to &#x60;BLOCKED_BY_HOST&#x60;. | [optional] |
| **notes** | **String** |  | [optional] |
| **available_units** | **Integer** | Airbnb multi-unit listings only: units left to sell. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOnlyAvailabilityWriteOperationsInner.new(
  dates: null,
  start_date: null,
  end_date: null,
  available: null,
  price: null,
  min_nights: null,
  max_nights: null,
  closed_to_arrival: null,
  closed_to_departure: null,
  busy_subtype: null,
  notes: null,
  available_units: null
)
```

