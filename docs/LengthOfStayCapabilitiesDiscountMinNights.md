# Repull::LengthOfStayCapabilitiesDiscountMinNights

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb** | **String** |  | [optional] |
| **booking** | [**LengthOfStayCapabilitiesDiscountMinNightsBooking**](LengthOfStayCapabilitiesDiscountMinNightsBooking.md) |  | [optional] |
| **vrbo** | **Array&lt;Integer&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::LengthOfStayCapabilitiesDiscountMinNights.new(
  airbnb: null,
  booking: null,
  vrbo: [7,28]
)
```

