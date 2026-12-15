# Repull::LengthOfStayCapabilities

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **discounts** | [**LengthOfStayCapabilitiesDiscounts**](LengthOfStayCapabilitiesDiscounts.md) |  | [optional] |
| **discount_min_nights** | [**LengthOfStayCapabilitiesDiscountMinNights**](LengthOfStayCapabilitiesDiscountMinNights.md) |  | [optional] |
| **prices** | [**LengthOfStayCapabilitiesPrices**](LengthOfStayCapabilitiesPrices.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::LengthOfStayCapabilities.new(
  discounts: null,
  discount_min_nights: null,
  prices: null
)
```

