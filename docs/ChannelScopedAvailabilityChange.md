# Repull::ChannelScopedAvailabilityChange

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **dates** | **Array&lt;String&gt;** | ISO dates, or inclusive ranges &#x60;YYYY-MM-DD:YYYY-MM-DD&#x60;. | [optional] |
| **start_date** | **Date** |  | [optional] |
| **end_date** | **Date** | Inclusive. | [optional] |
| **available** | **Boolean** |  | [optional] |
| **price** | **Float** |  | [optional] |
| **min_nights** | **Integer** | 1-1125; -1 (the listing default) with &#x60;channels: [\&quot;airbnb\&quot;]&#x60; only. | [optional] |
| **max_nights** | **Integer** | 1-1125; -1 (the listing default) with &#x60;channels: [\&quot;airbnb\&quot;]&#x60; only. | [optional] |
| **closed_to_arrival** | **Boolean** |  | [optional] |
| **closed_to_departure** | **Boolean** |  | [optional] |
| **busy_subtype** | **String** | Airbnb: why a blocked night is blocked. | [optional] |
| **notes** | **String** | Airbnb: the night&#39;s note. | [optional] |
| **available_units** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ChannelScopedAvailabilityChange.new(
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

