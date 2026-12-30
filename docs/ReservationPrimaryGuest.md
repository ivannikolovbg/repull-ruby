# Repull::ReservationPrimaryGuest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Internal Repull guest ID. Use &#x60;GET /v1/guests/{id}&#x60; for the full profile. | [optional] |
| **first_name** | **String** |  | [optional] |
| **last_name** | **String** |  | [optional] |
| **email** | **String** | Primary email contact (or first non-primary if no primary set). | [optional] |
| **phone** | **String** | Primary phone contact (or first non-primary if no primary set). For an Airbnb stay this may be an Airbnb relay number — check &#x60;phoneType&#x60;. | [optional] |
| **phone_type** | [**GuestPhoneType**](GuestPhoneType.md) | Present whenever &#x60;phone&#x60; is. &#x60;airbnb_relay&#x60; when &#x60;phone&#x60; is a temporary Airbnb relay number (SMS only, expires 48h after checkout, shared across hosts, never a guest identifier); &#x60;guest&#x60; otherwise. | [optional] |
| **phone_expires_at** | **Time** | Only next to an Airbnb relay number: when it stops working (checkout + 48 hours). &#x60;null&#x60; when Airbnb did not give the checkout time with its offset. A cancelled reservation&#39;s relay number stops working at cancellation, whatever this says. | [optional] |
| **language** | **String** | Guest&#39;s preferred language (BCP-47 / ISO 639-1). | [optional] |
| **country** | **String** | The guest&#39;s country of residence, ISO 3166-1 alpha-2. Booking.com reports it for the booker on its reservations; Airbnb and Vrbo do not send it, so it is &#x60;null&#x60; there unless the guest gave an address another way. Always present: &#x60;null&#x60; means no country is known. | [optional] |
| **address** | [**PostalAddress**](PostalAddress.md) | The guest&#39;s postal address, in the same shape listings use. Booking.com often sends the booker&#39;s street, city and postal code with the country; a part it left out is &#x60;null&#x60;. &#x60;null&#x60; when nothing beyond the country is known (Airbnb, Vrbo, or a Booking.com booker who gave only a country). Always present. | [optional] |
| **reputation** | [**GuestReputation**](GuestReputation.md) | Airbnb and Booking.com. **Airbnb:** the guest&#39;s Airbnb reputation as Airbnb last reported it — reviews from hosts, verified, joined. &#x60;null&#x60; when Airbnb has not given it (Airbnb shares guest details only for reservations that end after the host connected). **Booking.com:** on a reservation that came in as a Request to Book (or inquiry), the guest&#39;s trust details Booking.com sent with the request — email and phone verified, completed stays, year joined, no-shows, past misconduct, domestic, stayed with you before (&#x60;channel: \&quot;booking\&quot;&#x60;). Absent on a Booking.com reservation booked directly, and on other channels. | [optional] |
| **reputation_at_booking** | [**GuestReputation**](GuestReputation.md) | The same, as it was when this reservation first came in with it (kept, not refreshed). &#x60;null&#x60; when unknown. On a Booking.com request it equals &#x60;reputation&#x60;: Booking.com gives the details only with the request. Absent where &#x60;reputation&#x60; is. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationPrimaryGuest.new(
  id: null,
  first_name: null,
  last_name: null,
  email: null,
  phone: null,
  phone_type: null,
  phone_expires_at: 2026-11-22T16:00Z,
  language: null,
  country: NL,
  address: null,
  reputation: null,
  reputation_at_booking: null
)
```

