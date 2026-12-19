# Repull::VrboOnlyAvailabilityWrite

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channels** | **Array&lt;String&gt;** |  |  |
| **operations** | [**Array&lt;VrboOnlyAvailabilityWriteOperationsInner&gt;**](VrboOnlyAvailabilityWriteOperationsInner.md) |  | [optional] |
| **dates** | **Array&lt;String&gt;** |  | [optional] |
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

instance = Repull::VrboOnlyAvailabilityWrite.new(
  channels: [&quot;vrbo&quot;],
  operations: null,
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

