# Repull::GetAirbnbListingPricing200ResponseDataTaxesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** |  | [optional] |
| **tax_type** | **String** |  | [optional] |
| **amount** | **Float** | A percent (&#x60;amountType&#x60; &#x60;percent_*&#x60;) or a flat amount in plain currency units (&#x60;flat_*&#x60;) — unlike fees, not micro-units. |  |
| **amount_type** | **String** | Airbnb&#39;s tax amount type, e.g. &#x60;percent_per_reservation&#x60;, &#x60;flat_per_night&#x60;, &#x60;flat_per_guest_per_night&#x60;. | [optional] |
| **taxable_base** | **Array&lt;String&gt;** | Present on pass-through taxes Airbnb returns it for. | [optional] |
| **source** | **String** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingPricing200ResponseDataTaxesInner.new(
  name: City lodging tax,
  tax_type: airbnb_collected_tax,
  amount: 13,
  amount_type: percent_per_reservation,
  taxable_base: null,
  source: null
)
```

