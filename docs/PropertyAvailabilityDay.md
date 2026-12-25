# Repull::PropertyAvailabilityDay

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **date** | **Date** | The calendar date, ISO &#x60;YYYY-MM-DD&#x60;. |  |
| **available** | **Boolean** | Whether the property is bookable on this date. &#x60;false&#x60; when the calendar marks the date booked or blocked. Only dates we actually hold a calendar row for appear in &#x60;days&#x60;, so this is never a guess — a date with no data is listed in &#x60;coverage.missingDates&#x60; instead. |  |
| **price** | **Float** | Nightly price for this date in the property currency. Falls back to the property&#39;s default nightly price when the calendar row itself carries no price. |  |
| **min_nights** | **Integer** | Minimum-stay requirement for a stay starting on this date. Falls back to the listing-level default min-nights when the calendar row carries none. |  |
| **available_units** | **Integer** | Units still sellable that night. 1 or 0 for a single home. For a listing with units (a Mews or Cloudbeds room type, a Guesty multi-unit listing, a Booking.com or Airbnb multi-unit listing) the units left, e.g. 3 of 5 — see &#x60;GET /v1/listings/{id}/units&#x60;. &#x60;available&#x60; is false whenever this is 0. |  |
| **max_nights** | **Integer** | Longest stay allowed starting on this date; null when none is set. | [optional] |
| **closed_to_arrival** | **Boolean** | No arrival on this date. | [optional] |
| **closed_to_departure** | **Boolean** | No departure on this date. | [optional] |
| **availability_type** | **String** | Why the night is or isn&#39;t bookable: &#x60;available&#x60;, &#x60;booked&#x60; (a reservation holds it) or &#x60;blocked&#x60; (closed by the host or a rule). Null when not stored. | [optional] |
| **notes** | **String** | The host&#39;s note on the night (Airbnb calendar notes). Null when none. | [optional] |
| **full_stay_required** | **Boolean** | The calendar&#39;s full-stay-required flag on this night, as stored (the Airbnb channel read returned it inside &#x60;restrictions&#x60;). &#x60;false&#x60; when not set. | [optional] |
| **units** | [**Array&lt;PropertyAvailabilityUnit&gt;**](PropertyAvailabilityUnit.md) | Only on a listing with units (a Mews or Cloudbeds room type, a Guesty multi-unit listing): each active unit and whether it is free that night. A unit is taken when a stay is on it, a room block covers it, or (for a unit that is a listing of its own) its own calendar is closed. Ids are the listing&#39;s &#x60;units[].id&#x60; and a reservation&#39;s &#x60;unit.id&#x60;. | [optional] |
| **channel_closures** | [**Array&lt;ChannelClosure&gt;**](ChannelClosure.md) | Only on nights closed on some channels while staying open on others: one entry per channel the night is closed on. Today: the night is held for Airbnb by Optimize for Airbnb (&#x60;reason: airbnb_exclusive&#x60;) — it sells on Airbnb only, and is closed on every other connected channel until &#x60;until&#x60;, the last day of the booking period. After that the night reopens there if it is still free. Absent on every other night. See https://repull.dev/docs/channels/airbnb-optimize. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PropertyAvailabilityDay.new(
  date: Tue Sep 01 00:00:00 UTC 2026,
  available: null,
  price: 245,
  min_nights: 2,
  available_units: 1,
  max_nights: 30,
  closed_to_arrival: false,
  closed_to_departure: false,
  availability_type: booked,
  notes: null,
  full_stay_required: false,
  units: [{&quot;id&quot;:&quot;unit_a&quot;,&quot;available&quot;:true},{&quot;id&quot;:&quot;unit_b&quot;,&quot;available&quot;:false}],
  channel_closures: [{&quot;channel&quot;:&quot;booking&quot;,&quot;reason&quot;:&quot;airbnb_exclusive&quot;,&quot;until&quot;:&quot;2026-09-30&quot;}]
)
```

