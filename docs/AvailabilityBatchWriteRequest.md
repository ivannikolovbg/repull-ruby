# Repull::AvailabilityBatchWriteRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **available** | **Boolean** | Block or unblock the dates. | [optional] |
| **price** | **Float** | Nightly base price. | [optional] |
| **min_nights** | **Integer** |  | [optional] |
| **max_nights** | **Integer** | Maximum stay for an arrival on these dates. Sent to Airbnb and Booking.com. Vrbo has no per-date maximum stay, so it is not sent there. | [optional] |
| **closed_to_arrival** | **Boolean** | No check-in on these dates (&#x60;true&#x60;), or check-in allowed again (&#x60;false&#x60;). Sent to Airbnb, Booking.com and Vrbo. Leaving it out keeps the current value. | [optional] |
| **closed_to_departure** | **Boolean** | No check-out on these dates (&#x60;true&#x60;), or check-out allowed again (&#x60;false&#x60;). Sent to Airbnb, Booking.com and Vrbo. Leaving it out keeps the current value. | [optional] |
| **available_units** | **Integer** | Rooms to sell on these dates, for a listing that sells several identical rooms (&#x60;unitCount&#x60; &gt; 1, e.g. a Booking.com room type or an Airbnb multi-unit listing). Up to the listing&#39;s &#x60;unitCount&#x60;. Refused with &#x60;409 managed_by_pms&#x60; on a hotel PMS room type (Cloudbeds, Mews) — its PMS owns the room count — and with &#x60;409 invalid_state&#x60; above 1 on a listing whose units only Airbnb counts until multi-unit is turned on (&#x60;PATCH /v1/listings/{id}&#x60; &#x60;unitCount&#x60;). &#x60;capabilities.inventory.unitsToSell&#x60; on &#x60;GET /v1/listings/{id}&#x60; says whether it is writable. | [optional] |
| **dates** | **Array&lt;Date&gt;** | ISO dates. Capped at 731 — Airbnb refuses calendar writes spanning more. |  |
| **property_ids** | **Array&lt;Integer&gt;** |  |  |
| **channels** | **Array&lt;String&gt;** | Send the change to these channels only; the calendars are written either way. A &#x60;price&#x60; with &#x60;channels&#x60; is the price those channels show. | [optional] |
| **operations** | [**Array&lt;ChannelScopedAvailabilityChange&gt;**](ChannelScopedAvailabilityChange.md) | Several changes in one write, each with its own nights, applied to every property. Instead of &#x60;dates&#x60; + values. | [optional] |
| **start_date** | **Date** | With &#x60;endDate&#x60;, instead of &#x60;dates&#x60; (inclusive). | [optional] |
| **end_date** | **Date** |  | [optional] |
| **busy_subtype** | **String** | Airbnb: why blocked nights are blocked. | [optional] |
| **notes** | **String** | Airbnb: the nights&#39; note. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AvailabilityBatchWriteRequest.new(
  available: null,
  price: null,
  min_nights: null,
  max_nights: null,
  closed_to_arrival: null,
  closed_to_departure: null,
  available_units: null,
  dates: null,
  property_ids: null,
  channels: null,
  operations: null,
  start_date: null,
  end_date: null,
  busy_subtype: null,
  notes: null
)
```

