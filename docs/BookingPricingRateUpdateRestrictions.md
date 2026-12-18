# Repull::BookingPricingRateUpdateRestrictions

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **min_stay** | **Integer** | Stay-through minimum length of stay — every stay that covers these nights must be at least this long. &#x60;1&#x60;–&#x60;91&#x60;; &#x60;0&#x60; removes the minimum. Booking.com stores a 1-night minimum as no minimum at all, so &#x60;minStay: 1&#x60; reads back as &#x60;0&#x60; and is reported as applied. Above &#x60;91&#x60; returns &#x60;422 restriction_out_of_range&#x60; (Booking.com would store 91). | [optional] |
| **max_stay** | **Integer** | Stay-through maximum length of stay — no stay covering these nights may be longer. &#x60;1&#x60;–&#x60;90&#x60;; &#x60;0&#x60; removes the maximum. Above &#x60;90&#x60; returns &#x60;422 restriction_out_of_range&#x60;: Booking.com acknowledges a larger value and then stores no maximum, so send &#x60;0&#x60; for \&quot;no limit\&quot;. | [optional] |
| **closed_to_arrival** | **Boolean** | Closed-to-arrival — guests may not check in on these nights. &#x60;false&#x60; clears the flag; omit the field to leave it as it is. | [optional] |
| **closed_to_departure** | **Boolean** | Closed-to-departure — guests may not check out on these nights. &#x60;false&#x60; clears the flag; omit the field to leave it as it is. | [optional] |
| **min_stay_arrival** | **Integer** | Arrival-based minimum length of stay — applies to stays that START on these nights, rather than any stay covering them. &#x60;1&#x60;–&#x60;91&#x60;; &#x60;0&#x60; removes it. Above &#x60;91&#x60; returns &#x60;422 restriction_out_of_range&#x60;. | [optional] |
| **max_stay_arrival** | **Integer** | Arrival-based maximum length of stay — the longest stay that may START on these nights. &#x60;1&#x60;–&#x60;90&#x60;; &#x60;0&#x60; removes the maximum. Above &#x60;90&#x60; (for example &#x60;365&#x60;) returns &#x60;422 restriction_out_of_range&#x60;: Booking.com acknowledges it and then stores no maximum (&#x60;0&#x60;), so send &#x60;0&#x60; for \&quot;no limit\&quot;. | [optional] |
| **exact_stay_arrival** | **Integer** | Refused. Repull does not write an exact arrival-based stay length to Booking.com; sending it returns &#x60;422 restriction_not_supported&#x60; naming &#x60;updates[N].restrictions.exactStayArrival&#x60;. Set it on the rate plan in the Booking.com Extranet. | [optional] |
| **min_advance_res** | **String** | Minimum advance booking window — how long before a night (counted to 24:00 on that night, property time) a guest must book it. Booking.com&#39;s format: days and/or hours as &#x60;nD&#x60;, &#x60;nH&#x60; or &#x60;nDnH&#x60; (&#x60;\&quot;2D\&quot;&#x60;, &#x60;\&quot;12H\&quot;&#x60;, &#x60;\&quot;1D6H\&quot;&#x60;), at most &#x60;\&quot;360D\&quot;&#x60;. &#x60;\&quot;0D\&quot;&#x60; removes it. Anything else returns &#x60;422 restriction_out_of_range&#x60;. Booking.com keeps the window per night beside the night&#39;s own open/closed status, so Repull reads each night first and writes it back with that status — a closed night stays closed. Read back after the write like the other restrictions (&#x60;verification.rows&#x60;, where no window reads as &#x60;\&quot;0D\&quot;&#x60;). | [optional] |
| **max_advance_res** | **String** | Maximum advance booking window — how far ahead a guest may book a night. Same format and limits as &#x60;minAdvanceRes&#x60; (&#x60;nD&#x60;, &#x60;nH&#x60; or &#x60;nDnH&#x60;, at most &#x60;\&quot;360D\&quot;&#x60;; &#x60;\&quot;0D\&quot;&#x60; removes it). Send only the one you want to change: the other is left as it is. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingPricingRateUpdateRestrictions.new(
  min_stay: null,
  max_stay: null,
  closed_to_arrival: null,
  closed_to_departure: null,
  min_stay_arrival: null,
  max_stay_arrival: null,
  exact_stay_arrival: null,
  min_advance_res: 2D,
  max_advance_res: 300D
)
```

