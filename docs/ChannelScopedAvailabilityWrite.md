# Repull::ChannelScopedAvailabilityWrite

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channels** | **Array&lt;String&gt;** |  |  |
| **operations** | [**Array&lt;ChannelScopedAvailabilityChange&gt;**](ChannelScopedAvailabilityChange.md) | Several changes in one write, each with its own dates (at most 731). | [optional] |
| **dates** | **Array&lt;String&gt;** | ISO dates, or inclusive ranges &#x60;YYYY-MM-DD:YYYY-MM-DD&#x60;. | [optional] |
| **start_date** | **Date** |  | [optional] |
| **end_date** | **Date** |  | [optional] |
| **available** | **Boolean** |  | [optional] |
| **price** | **Float** |  | [optional] |
| **min_nights** | **Integer** |  | [optional] |
| **max_nights** | **Integer** |  | [optional] |
| **closed_to_arrival** | **Boolean** |  | [optional] |
| **closed_to_departure** | **Boolean** |  | [optional] |
| **busy_subtype** | **String** |  | [optional] |
| **notes** | **String** |  | [optional] |
| **available_units** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ChannelScopedAvailabilityWrite.new(
  channels: [&quot;airbnb&quot;,&quot;vrbo&quot;],
  operations: null,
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

