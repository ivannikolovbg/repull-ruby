# Repull::ReservationVirtualCard

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **last4** | **String** | Last 4 digits of the card number. |  |
| **brand** | **String** | Card brand as the channel reports it. |  |
| **activates_on** | **Date** | First day the card can be charged (YYYY-MM-DD). |  |
| **expires_on** | **Date** | Last day the card can be charged (YYYY-MM-DD). |  |
| **details_available** | **Boolean** | &#x60;true&#x60; when the full card (number, expiry, security code) can be read with &#x60;GET /v1/reservations/{id}/virtual-card&#x60;. |  |
| **details_url** | **String** | The path that returns the full card, when &#x60;detailsAvailable&#x60;. &#x60;null&#x60; otherwise. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationVirtualCard.new(
  last4: 4444,
  brand: Mastercard,
  activates_on: Fri Feb 12 00:00:00 UTC 2027,
  expires_on: Sun Feb 28 00:00:00 UTC 2027,
  details_available: true,
  details_url: /v1/reservations/700501/virtual-card
)
```

