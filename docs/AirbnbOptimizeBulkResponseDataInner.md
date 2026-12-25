# Repull::AirbnbOptimizeBulkResponseDataInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **opportunity_id** | **String** |  |  |
| **ok** | **Boolean** |  |  |
| **status** | **Integer** | The status the single route would answer: &#x60;200&#x60;, &#x60;202&#x60; (Airbnb has the opt-in, the nights are still being closed elsewhere), or the error status. |  |
| **error** | [**AirbnbOptimizeBulkResponseDataInnerError**](AirbnbOptimizeBulkResponseDataInnerError.md) |  |  |
| **held_nights** | [**Array&lt;AirbnbOptimizePeriod&gt;**](AirbnbOptimizePeriod.md) |  |  |
| **declined_nights** | [**Array&lt;AirbnbOptimizeDeclinedNight&gt;**](AirbnbOptimizeDeclinedNight.md) |  |  |
| **airbnb_status** | **String** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeBulkResponseDataInner.new(
  listing_id: null,
  opportunity_id: null,
  ok: null,
  status: null,
  error: null,
  held_nights: null,
  declined_nights: null,
  airbnb_status: null
)
```

