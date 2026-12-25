# Repull::AirbnbOptimizeDeclinedNight

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **night** | **Date** |  |  |
| **status** | **String** | &#x60;ALREADY_BOOKED&#x60;: a reservation holds it. &#x60;NOT_AVAILABLE&#x60;: it is blocked. &#x60;NOT_ALLOWED&#x60;: it cannot be held on this listing (for example a multi-unit listing, or a listing whose calendar a PMS publishes). |  |
| **reason** | **String** |  |  |
| **message** | **String** | A sentence you can show the host. |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeDeclinedNight.new(
  night: null,
  status: null,
  reason: reservation,
  message: null
)
```

