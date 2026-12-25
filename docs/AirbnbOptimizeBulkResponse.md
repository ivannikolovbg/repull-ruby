# Repull::AirbnbOptimizeBulkResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;AirbnbOptimizeBulkResponseDataInner&gt;**](AirbnbOptimizeBulkResponseDataInner.md) |  | [optional] |
| **deferred** | [**Array&lt;AirbnbOptimizeBulkResponseDeferredInner&gt;**](AirbnbOptimizeBulkResponseDeferredInner.md) | Items not reached within the call (or skipped after Airbnb refused the feature for the whole app). Send them again. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeBulkResponse.new(
  data: null,
  deferred: null
)
```

