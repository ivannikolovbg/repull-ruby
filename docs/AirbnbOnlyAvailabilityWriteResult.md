# Repull::AirbnbOnlyAvailabilityWriteResult

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **success** | **Boolean** |  | [optional] |
| **kept_closed** | [**Array&lt;KeptClosedNight&gt;**](KeptClosedNight.md) |  | [optional] |
| **warning** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOnlyAvailabilityWriteResult.new(
  success: null,
  kept_closed: null,
  warning: null
)
```

