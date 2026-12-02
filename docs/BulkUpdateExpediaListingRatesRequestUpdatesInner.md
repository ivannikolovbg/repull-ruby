# Repull::BulkUpdateExpediaListingRatesRequestUpdatesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **start** | **Date** |  |  |
| **_end** | **Date** |  |  |
| **days** | **Array&lt;String&gt;** |  | [optional] |
| **rate** | **Float** |  | [optional] |
| **min_stay** | **Integer** |  | [optional] |
| **max_stay** | **Integer** |  | [optional] |
| **closed** | **Boolean** |  | [optional] |
| **closed_to_arrival** | **Boolean** |  | [optional] |
| **closed_to_departure** | **Boolean** |  | [optional] |
| **rate_plan_ids** | **Array&lt;String&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BulkUpdateExpediaListingRatesRequestUpdatesInner.new(
  start: null,
  _end: null,
  days: null,
  rate: null,
  min_stay: null,
  max_stay: null,
  closed: null,
  closed_to_arrival: null,
  closed_to_departure: null,
  rate_plan_ids: null
)
```

