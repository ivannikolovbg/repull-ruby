# Repull::DeclineReservationRequestRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reason** | **String** | Why you decline. Airbnb’s own reasons: &#x60;dates_not_available&#x60; — the dates are taken; &#x60;not_a_good_fit&#x60; — the booking is not a good fit; &#x60;waiting_for_better_reservation&#x60; — you are holding the dates for a better booking; &#x60;not_comfortable&#x60; — you are not comfortable with the booking.  Older values, still accepted: on Airbnb each is sent as the nearest of Airbnb’s reasons — &#x60;listing_not_ready&#x60; and &#x60;different_dates_needed&#x60; → &#x60;dates_not_available&#x60;; &#x60;spam&#x60; → &#x60;not_comfortable&#x60;; &#x60;other&#x60; → &#x60;not_a_good_fit&#x60;.  On Booking.com each is sent as Booking’s own rejection reason: &#x60;dates_not_available&#x60; and &#x60;different_dates_needed&#x60; → &#x60;DATES_NOT_AVAILABLE&#x60;; &#x60;not_a_good_fit&#x60;, &#x60;waiting_for_better_reservation&#x60; and &#x60;listing_not_ready&#x60; → &#x60;POLICY_DONT_FIT_NEEDS&#x60;; &#x60;not_comfortable&#x60; and &#x60;spam&#x60; → &#x60;NOT_COMFORTABLE&#x60;; &#x60;other&#x60; → &#x60;MISSING_INFORMATION&#x60;.  On Vrbo only &#x60;dates_not_available&#x60; has a counterpart (Vrbo’s “dates unavailable”). |  |
| **message** | **String** | Sent to the guest with the decline (on Booking.com, as a message in the request’s conversation). |  |
| **message_to_airbnb** | **String** | Airbnb only, optional: a private note to Airbnb with the decline (Airbnb’s &#x60;decline_message_to_airbnb&#x60;). The guest never sees it. Refused with &#x60;422 invalid_params&#x60; on other channels. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::DeclineReservationRequestRequest.new(
  reason: null,
  message: Sorry, those dates are no longer available.,
  message_to_airbnb: The guest asked to bring 12 people for a party.
)
```

