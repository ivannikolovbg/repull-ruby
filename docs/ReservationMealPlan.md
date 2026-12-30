# Repull::ReservationMealPlan

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** | What is included. &#x60;none&#x60; &#x3D; no meals (room only, or meals offered at extra cost). &#x60;half_board&#x60; &#x3D; breakfast and dinner; &#x60;full_board&#x60; &#x3D; breakfast, lunch and dinner. &#x60;other&#x60; &#x3D; the channel stated a meal plan in words Repull can&#39;t map — read &#x60;label&#x60;. The same codes as &#x60;mealPlan&#x60; on listing rate plans, plus &#x60;other&#x60;. |  |
| **label** | **String** | The channel&#39;s own words, in the language the channel used (Booking.com writes it in the property contact&#39;s language). &#x60;null&#x60; when the channel gave none. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationMealPlan.new(
  code: breakfast,
  label: Breakfast is included in the room rate.
)
```

