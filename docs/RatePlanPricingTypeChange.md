# Repull::RatePlanPricingTypeChange

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **from** | **String** |  | [optional] |
| **to** | **String** |  | [optional] |
| **rooms** | [**Array&lt;RatePlanPricingTypeChangeRoomsInner&gt;**](RatePlanPricingTypeChangeRoomsInner.md) |  | [optional] |
| **prices_removed** | **Boolean** |  | [optional] |
| **next_step** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanPricingTypeChange.new(
  from: null,
  to: null,
  rooms: null,
  prices_removed: null,
  next_step: Booking.com removed this rate plan&#39;s prices on the rooms that changed. Send the prices again: PUT /v1/availability/{propertyId} with the nights and prices, or change the calendar so Repull pushes it.
)
```

