# Repull::UpdateAirbnbListingFeesRequestFeesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **fee_type** | **String** |  |  |
| **amount** | **Float** | Airbnb&#39;s units, unchanged by Repull: with &#x60;amountType&#x60; / &#x60;amount_type&#x60; &#x60;flat&#x60; the amount is in **micro-units of the listing currency** (amount × 1,000,000, so &#x60;180000000&#x60; is 180.00 in &#x60;listingCurrency&#x60;); with &#x60;percent&#x60; it is a whole percent (&#x60;10&#x60; &#x3D; 10%). &#x60;null&#x60; removes the fee. |  |
| **amount_type** | **String** | Kept from the stored fee when left out; &#x60;flat&#x60; for a new one. | [optional] |
| **charge_type** | **String** |  | [optional] |
| **charge_period** | **String** |  | [optional] |
| **offline** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbListingFeesRequestFeesInner.new(
  fee_type: PASS_THROUGH_CLEANING_FEE,
  amount: 90000000,
  amount_type: null,
  charge_type: null,
  charge_period: null,
  offline: null
)
```

