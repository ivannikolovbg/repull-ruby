# Repull::AirbnbOnlyAvailabilityWriteResult

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **success** | **Boolean** |  | [optional] |
| **kept_closed** | [**Array&lt;KeptClosedNight&gt;**](KeptClosedNight.md) |  | [optional] |
| **pricing_model_set** | **String** | Present only when Airbnb refused the write because the listing had no pricing model, and Repull set this model (Full access only) and applied the write. | [optional] |
| **warning** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOnlyAvailabilityWriteResult.new(
  success: null,
  kept_closed: null,
  pricing_model_set: null,
  warning: null
)
```

