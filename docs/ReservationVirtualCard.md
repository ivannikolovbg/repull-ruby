# Repull::ReservationVirtualCard

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **last4** | **String** | Last 4 digits of the card number. |  |
| **brand** | **String** | Card brand as the channel reports it. |  |
| **activates_on** | **Date** | First day the card can be charged (YYYY-MM-DD). |  |
| **expires_on** | **Date** | Last day the card can be charged (YYYY-MM-DD). |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationVirtualCard.new(
  last4: 4444,
  brand: Mastercard,
  activates_on: Fri Feb 12 00:00:00 UTC 2027,
  expires_on: Sun Feb 28 00:00:00 UTC 2027
)
```

