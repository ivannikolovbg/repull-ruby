# Repull::AirbnbOptimizeWorkspaceResponseDataInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **listing_name** | **String** |  |  |
| **airbnb_listing_id** | **String** |  |  |
| **opportunities** | [**Array&lt;AirbnbOptimizeOpportunity&gt;**](AirbnbOptimizeOpportunity.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeWorkspaceResponseDataInner.new(
  listing_id: 12345,
  listing_name: null,
  airbnb_listing_id: null,
  opportunities: null
)
```

