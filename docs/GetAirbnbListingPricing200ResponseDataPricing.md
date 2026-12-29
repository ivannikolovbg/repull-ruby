# Repull::GetAirbnbListingPricing200ResponseDataPricing

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  | [optional] |
| **listing_airbnb_id** | **String** | The Airbnb listing id. | [optional] |
| **listing_currency** | **String** |  | [optional] |
| **default_daily_price** | **String** | Decimal string, plain currency units. | [optional] |
| **weekend_price** | **String** | Decimal string, plain currency units. | [optional] |
| **guests_included** | **Integer** |  | [optional] |
| **price_per_extra_person** | **String** | Decimal string, plain currency units. | [optional] |
| **host_fee_percent** | **String** | Airbnb host service fee as a fraction (0.16 &#x3D; 16%). | [optional] |
| **guest_fee_percent** | **String** |  | [optional] |
| **standard_fees** | [**Array&lt;GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner&gt;**](GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner.md) | Same list as &#x60;fees&#x60;. | [optional] |
| **pass_through_taxes** | **Array&lt;Hash&lt;String, Object&gt;&gt;** |  | [optional] |
| **pass_through_taxes_collection_type** | **String** |  | [optional] |
| **default_pass_through_taxes_collection_type** | **String** |  | [optional] |
| **allowed_pass_through_taxes_collection_types** | **Array&lt;String&gt;** |  | [optional] |
| **default_pricing_rules** | [**Array&lt;GetAirbnbListingPricing200ResponseDataPricingDefaultPricingRulesInner&gt;**](GetAirbnbListingPricing200ResponseDataPricingDefaultPricingRulesInner.md) |  | [optional] |
| **airbnb_collected_taxes** | **Array&lt;Hash&lt;String, Object&gt;&gt;** |  | [optional] |
| **created_at** | **Time** |  | [optional] |
| **updated_at** | **Time** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingPricing200ResponseDataPricing.new(
  id: 4321,
  listing_airbnb_id: 1234567890123456789,
  listing_currency: USD,
  default_daily_price: 548.00,
  weekend_price: null,
  guests_included: 1,
  price_per_extra_person: null,
  host_fee_percent: 0.16,
  guest_fee_percent: null,
  standard_fees: null,
  pass_through_taxes: null,
  pass_through_taxes_collection_type: null,
  default_pass_through_taxes_collection_type: null,
  allowed_pass_through_taxes_collection_types: null,
  default_pricing_rules: null,
  airbnb_collected_taxes: null,
  created_at: null,
  updated_at: null
)
```

