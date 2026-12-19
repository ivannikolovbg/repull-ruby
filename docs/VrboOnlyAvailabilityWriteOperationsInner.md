# Repull::VrboOnlyAvailabilityWriteOperationsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **dates** | **Array&lt;String&gt;** | ISO dates, or inclusive ranges &#x60;YYYY-MM-DD:YYYY-MM-DD&#x60;. | [optional] |
| **start_date** | **Date** |  | [optional] |
| **end_date** | **Date** |  | [optional] |
| **available** | **Boolean** |  | [optional] |
| **price** | **Float** |  | [optional] |
| **min_nights** | **Integer** |  | [optional] |
| **closed_to_arrival** | **Boolean** |  | [optional] |
| **closed_to_departure** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::VrboOnlyAvailabilityWriteOperationsInner.new(
  dates: null,
  start_date: null,
  end_date: null,
  available: null,
  price: null,
  min_nights: null,
  closed_to_arrival: null,
  closed_to_departure: null
)
```

