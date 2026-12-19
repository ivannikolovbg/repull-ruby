# Repull::ChannelRatePlanNight

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **rate_plan_id** | **String** | The id &#x60;PUT /v1/availability/{propertyId}&#x60; and &#x60;/v1/listings/{id}/rate-plans&#x60; take. |  |
| **price** | **Float** | Price for the rate plan&#39;s full occupancy. |  |
| **occupancy_prices** | [**Array&lt;OccupancyPrice&gt;**](OccupancyPrice.md) | Prices Booking.com holds for other guest counts: the single-guest price, when one is set. Prices that come from the rate plan&#39;s occupancy rules are not listed here. |  |
| **closed** | **Boolean** | The rate plan is not sold this night. |  |
| **min_nights** | **Integer** | Minimum stay through this night. Null when none. |  |
| **max_nights** | **Integer** |  |  |
| **min_nights_arrival** | **Integer** | Minimum stay for a stay arriving this night. Null when none. |  |
| **max_nights_arrival** | **Integer** |  |  |
| **closed_to_arrival** | **Boolean** |  |  |
| **closed_to_departure** | **Boolean** |  |  |
| **booked** | **Integer** | Rooms booked on this rate plan this night. |  |

## Example

```ruby
require 'repull'

instance = Repull::ChannelRatePlanNight.new(
  rate_plan_id: booking:69881241,
  price: 203.53,
  occupancy_prices: null,
  closed: null,
  min_nights: null,
  max_nights: null,
  min_nights_arrival: null,
  max_nights_arrival: null,
  closed_to_arrival: null,
  closed_to_departure: null,
  booked: null
)
```

