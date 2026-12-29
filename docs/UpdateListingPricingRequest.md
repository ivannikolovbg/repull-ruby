# Repull::UpdateListingPricingRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** |  |  |
| **assignments** | [**Array&lt;UpdateListingPricingRequestAssignmentsInner&gt;**](UpdateListingPricingRequestAssignmentsInner.md) |  | [optional] |
| **removals** | [**Array&lt;UpdateListingPricingRequestRemovalsInner&gt;**](UpdateListingPricingRequestRemovalsInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingPricingRequest.new(
  type: null,
  assignments: null,
  removals: null
)
```

