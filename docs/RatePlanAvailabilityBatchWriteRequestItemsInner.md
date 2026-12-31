# Repull::RatePlanAvailabilityBatchWriteRequestItemsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **dates** | **Array&lt;Date&gt;** |  |  |
| **rate_plan_id** | **String** | &#x60;booking:&lt;id&gt;&#x60; (or the bare Booking.com id) or &#x60;expedia:&lt;id&gt;&#x60;: a &#x60;ratePlanId&#x60; from &#x60;rates[]&#x60; on &#x60;GET /v1/availability/{propertyId}?source&#x3D;channel&#x60;, or an &#x60;id&#x60; from &#x60;GET /v1/listings/{id}/rate-plans&#x60;. |  |
| **channels** | **Array&lt;String&gt;** | Optional. A rate-plan write reaches the plan&#39;s channel only. | [optional] |
| **price** | **Float** | Nightly price. The guest count is the rate plan&#39;s own (read from Booking.com). Expedia: only on a property with &#x60;pricingModel: per_day&#x60;. | [optional] |
| **occupancy_prices** | [**Array&lt;OccupancyPrice&gt;**](OccupancyPrice.md) | Instead of &#x60;price&#x60;. Booking.com: the price for the rate plan&#39;s full occupancy (the entry with the most guests) and, optionally, a single-guest price (&#x60;guests: 1&#x60;); prices for other guest counts come from occupancy rules (&#x60;PATCH /v1/listings/{id}/rate-plans/{ratePlanId}&#x60; with &#x60;occupancyRules&#x60;). Expedia: a rate for each guest count you send (1 up to the room type&#39;s maximum), on a property with &#x60;pricingModel: occupancy_based&#x60; only — on a &#x60;per_day&#x60; property it is &#x60;422 pricing_model_not_supported&#x60;, naming the model and how to switch. | [optional] |
| **currency** | **String** | ISO currency of the prices. Defaults to the listing&#39;s currency. | [optional] |
| **min_nights** | **Integer** | Minimum stay through these nights. &#x60;0&#x60; clears it. | [optional] |
| **max_nights** | **Integer** |  | [optional] |
| **min_nights_arrival** | **Integer** | Minimum stay for a stay arriving on these nights. | [optional] |
| **max_nights_arrival** | **Integer** |  | [optional] |
| **min_advance_res** | **String** | Advance booking window, minimum: how far ahead of arrival a booking must be made, as Booking.com takes it — days and/or hours as &#x60;nD&#x60;, &#x60;nH&#x60; or &#x60;nDnH&#x60; (&#x60;2D&#x60;, &#x60;12H&#x60;, &#x60;1D6H&#x60;), at most &#x60;360D&#x60;; &#x60;0D&#x60; removes it. Each night keeps its own open/closed status. | [optional] |
| **max_advance_res** | **String** | Advance booking window, maximum: how far ahead of arrival a booking may be made. Same format as &#x60;minAdvanceRes&#x60;. | [optional] |
| **closed_to_arrival** | **Boolean** |  | [optional] |
| **closed_to_departure** | **Boolean** |  | [optional] |
| **available** | **Boolean** | &#x60;false&#x60; stops sale of the room on Booking.com on these dates (same as &#x60;closed: true&#x60;). | [optional] |
| **closed** | **Boolean** | Booking.com stop-sell for the room on these dates. | [optional] |
| **available_units** | **Integer** | Rooms to sell. | [optional] |
| **verify** | **Boolean** | Read prices and restrictions back off Booking.com after the write, so &#x60;applied&#x60; says what Booking.com holds. | [optional][default to true] |
| **property_id** | **Integer** | The listing (Booking.com room) to write. |  |
| **hotel_id** | **String** | The Booking.com property, when the listing is published under several. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanAvailabilityBatchWriteRequestItemsInner.new(
  dates: null,
  rate_plan_id: booking:69881241,
  channels: null,
  price: null,
  occupancy_prices: null,
  currency: EUR,
  min_nights: null,
  max_nights: null,
  min_nights_arrival: null,
  max_nights_arrival: null,
  min_advance_res: 2D,
  max_advance_res: 300D,
  closed_to_arrival: null,
  closed_to_departure: null,
  available: null,
  closed: null,
  available_units: null,
  verify: null,
  property_id: null,
  hotel_id: null
)
```

