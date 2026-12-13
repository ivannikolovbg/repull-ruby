# Repull::DeclineReservationRequestRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reason** | **String** | Airbnb’s decline reason, verbatim. &#x60;dates_not_available&#x60; — the dates are taken; &#x60;not_comfortable&#x60; — you are not comfortable with the booking; &#x60;listing_not_ready&#x60; — the listing cannot be booked right now; &#x60;different_dates_needed&#x60; — you want different dates; &#x60;spam&#x60; — the request is spam; &#x60;other&#x60; — anything else (explain in &#x60;message&#x60;).  On Booking.com each is sent as Booking’s own rejection reason: &#x60;dates_not_available&#x60; and &#x60;different_dates_needed&#x60; → &#x60;DATES_NOT_AVAILABLE&#x60;; &#x60;listing_not_ready&#x60; → &#x60;POLICY_DONT_FIT_NEEDS&#x60;; &#x60;not_comfortable&#x60; and &#x60;spam&#x60; → &#x60;NOT_COMFORTABLE&#x60;; &#x60;other&#x60; → &#x60;MISSING_INFORMATION&#x60;. |  |
| **message** | **String** | Sent to the guest with the decline (on Booking.com, as a message in the request’s conversation). |  |

## Example

```ruby
require 'repull'

instance = Repull::DeclineReservationRequestRequest.new(
  reason: null,
  message: Sorry, those dates are no longer available.
)
```

