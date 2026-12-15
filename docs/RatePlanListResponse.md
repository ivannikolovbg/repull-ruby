# Repull::RatePlanListResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;RatePlan&gt;**](RatePlan.md) |  | [optional] |
| **sync_error** | **String** | A channel that could not be read (the others are listed); null when every channel answered. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanListResponse.new(
  data: null,
  sync_error: null
)
```

