# Repull::AirbnbOptimizeBulkRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **activated** | **Boolean** | &#x60;true&#x60; to opt every item in, &#x60;false&#x60; to opt every item out. |  |
| **items** | [**Array&lt;AirbnbOptimizeBulkRequestItemsInner&gt;**](AirbnbOptimizeBulkRequestItemsInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeBulkRequest.new(
  activated: null,
  items: null
)
```

