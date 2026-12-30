# Repull::ReservationBookingRatePlan

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The rate plan id from the source the booking was read from: the channel&#39;s own rate plan id for a booking read from the channel (Booking.com, Expedia), or the PMS&#39;s rate id for a booking that came through a PMS (Cloudbeds) — see the reservation&#39;s &#x60;pmsReservationId&#x60; to tell them apart. |  |
| **name** | **String** | Rate plan name as that source shows it (for a booking through Cloudbeds, the rate plan&#39;s public name in Cloudbeds). |  |
| **benefits** | **Array&lt;String&gt;** | What the rate includes, as the channel names it (e.g. &#x60;Breakfast&#x60;, &#x60;Free WiFi&#x60;). &#x60;[]&#x60; when the channel lists none. |  |
| **meal_plan** | [**ReservationMealPlan**](ReservationMealPlan.md) | The meals the booking includes. &#x60;null&#x60; when the channel did not state them. Booking.com: the booked room&#39;s meal plan. Expedia: the booked rate plan&#39;s meal value-adds (a plan with none is &#x60;none&#x60;). Bookings through Cloudbeds: the reservation&#39;s meal plans. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationBookingRatePlan.new(
  id: 9589912,
  name: Breakfast,
  benefits: [&quot;Breakfast&quot;,&quot;Free WiFi&quot;],
  meal_plan: null
)
```

