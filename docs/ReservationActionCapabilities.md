# Repull::ReservationActionCapabilities

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **can_accept** | **Boolean** | &#x60;POST /v1/reservations/{id}/accept&#x60; would accept it: a pending booking request (&#x60;pendingReason: host_approval&#x60;) that has not lapsed, on Airbnb, Vrbo, Booking.com (official connection) or a PMS that answers requests. |  |
| **can_decline** | **Boolean** | &#x60;POST /v1/reservations/{id}/decline&#x60; would decline it (the same requests as &#x60;canAccept&#x60;). |  |
| **can_cancel** | **Boolean** | &#x60;POST /v1/reservations/{id}/cancel&#x60; cancels it where it lives: a direct, website or owner booking, or one made in a PMS whose API cancels, that has not checked out. A channel booking reads &#x60;false&#x60; — cancel it on the channel, or in Repull only with &#x60;scope: \&quot;repull\&quot;&#x60;. |  |
| **can_report_no_show** | **Boolean** | &#x60;POST /v1/reservations/{id}/no-show&#x60; would report a no-show now: a confirmed Booking.com (official connection) or Expedia booking inside &#x60;windows.canReportNoShow&#x60;, not already reported. |  |
| **can_report_invalid_card** | **Boolean** | &#x60;POST /v1/reservations/{id}/invalid-card&#x60; would report the card invalid now: a confirmed Booking.com booking (official connection) inside &#x60;windows.canReportInvalidCard&#x60;, not already reported. Cancelling for the invalid card (&#x60;cancel: true&#x60;) is decided by Booking.com, usually after the guest did not give a new card. |  |
| **can_change_stay** | **Boolean** | &#x60;PATCH /v1/reservations/{id}&#x60; with &#x60;checkOut&#x60; and/or &#x60;total&#x60; would change the stay on Booking.com now: a confirmed Booking.com booking (official connection) from its check-in date. Booking.com refuses it for properties on Booking.com payments, which Repull cannot see — that refusal comes back as &#x60;422 channel_rejected&#x60;. |  |
| **can_report_misconduct** | **Boolean** | &#x60;POST /v1/reservations/{id}/guest-misconduct&#x60; would report misconduct now: a Booking.com booking (official connection) inside &#x60;windows.canReportMisconduct&#x60;, not already reported. |  |
| **windows** | [**ReservationActionCapabilitiesWindows**](ReservationActionCapabilitiesWindows.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationActionCapabilities.new(
  can_accept: null,
  can_decline: null,
  can_cancel: null,
  can_report_no_show: null,
  can_report_invalid_card: null,
  can_change_stay: null,
  can_report_misconduct: null,
  windows: null
)
```

