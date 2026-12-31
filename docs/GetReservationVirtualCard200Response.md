# Repull::GetReservationVirtualCard200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reservation_id** | **String** | The Repull reservation id. |  |
| **channel** | **String** | The channel that issued the card (e.g. &#x60;expedia&#x60;). |  |
| **card_number** | **String** | The full card number, digits only. |  |
| **expiry** | **String** | Expiry as &#x60;MM/YYYY&#x60;. |  |
| **cvc** | **String** | The security code. &#x60;null&#x60; when the channel did not give one. |  |
| **holder** | **String** | Name on the card, as the channel gives it. |  |
| **brand** | **String** | Card brand (e.g. &#x60;mastercard&#x60;, &#x60;visa&#x60;). |  |
| **last4** | **String** | Last 4 digits of the card number. |  |
| **activates_on** | **Date** | First day the card can be charged (YYYY-MM-DD). For Expedia, usually the check-in day. |  |
| **expires_on** | **Date** | Last day of the card&#39;s expiry month (YYYY-MM-DD). |  |
| **amount** | **Float** | What the card can be charged for, when known: the balance the channel states, else the booking&#39;s payout. |  |
| **currency** | **String** | ISO 4217 currency of &#x60;amount&#x60;. |  |
| **source** | **String** | Where Repull got the card: &#x60;email&#x60; (Expedia&#39;s booking email), &#x60;partner_central&#x60; (Expedia Partner Central), &#x60;channel&#x60; (the channel&#39;s booking data). |  |

## Example

```ruby
require 'repull'

instance = Repull::GetReservationVirtualCard200Response.new(
  reservation_id: 987610,
  channel: expedia,
  card_number: 5555555555554444,
  expiry: 03/2027,
  cvc: 737,
  holder: Expedia VirtualCard,
  brand: mastercard,
  last4: 4444,
  activates_on: Sun Jan 10 00:00:00 UTC 2027,
  expires_on: Wed Mar 31 00:00:00 UTC 2027,
  amount: 812.4,
  currency: USD,
  source: email
)
```

