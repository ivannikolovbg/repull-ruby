# Repull::AirbnbCalendarWriteResult

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **success** | **Boolean** |  | [optional] |
| **kept_closed** | [**Array&lt;KeptClosedNight&gt;**](KeptClosedNight.md) | Nights an &#x60;availability: \&quot;available\&quot;&#x60; operation asked to open that a reservation (from any channel) holds. Airbnb took the open, but Repull&#39;s calendar keeps these nights closed, so the next calendar push from Repull closes them on Airbnb again. The rest of the operation (price, stay rules) was applied. Empty when nothing was kept closed. | [optional] |
| **warning** | **String** | Present only when a night was kept closed. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbCalendarWriteResult.new(
  success: null,
  kept_closed: null,
  warning: null
)
```

