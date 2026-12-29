# Repull::GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **fee_type** | **String** | Airbnb&#39;s fee type. |  |
| **amount** | **Float** | Airbnb&#39;s units, unchanged by Repull: with &#x60;amountType&#x60; / &#x60;amount_type&#x60; &#x60;flat&#x60; the amount is in **micro-units of the listing currency** (amount × 1,000,000, so &#x60;180000000&#x60; is 180.00 in &#x60;listingCurrency&#x60;); with &#x60;percent&#x60; it is a whole percent (&#x60;10&#x60; &#x3D; 10%). |  |
| **amount_type** | **String** |  |  |
| **charge_type** | **String** | Per stay group, per guest, or per pet. |  |
| **charge_period** | **String** | Once per booking, or per night. |  |
| **offline** | **Boolean** | Collected by the host outside Airbnb (e.g. a security deposit). |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingPricing200ResponseDataPricingStandardFeesInner.new(
  fee_type: PASS_THROUGH_CLEANING_FEE,
  amount: 180000000,
  amount_type: null,
  charge_type: null,
  charge_period: null,
  offline: null
)
```

