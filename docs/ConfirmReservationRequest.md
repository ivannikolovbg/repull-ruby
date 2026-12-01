# Repull::ConfirmReservationRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reason** | **String** | Why it was confirmed again; recorded on the reservation&#39;s timeline. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ConfirmReservationRequest.new(
  reason: null
)
```

