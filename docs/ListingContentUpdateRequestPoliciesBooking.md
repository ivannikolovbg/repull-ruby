# Repull::ListingContentUpdateRequestPoliciesBooking

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **allows_pets** | **Boolean** | &#x60;false&#x60; keeps pets — and the pet fee — off Booking.com while &#x60;allowsPets&#x60; stays true for Airbnb and the other channels. The next Booking.com publish sets the property to \&quot;pets not allowed\&quot; and removes any pet fee (&#x60;PETFEE&#x60;) from it. &#x60;true&#x60; allows pets on Booking.com only. &#x60;null&#x60; clears the override, so Booking.com follows &#x60;allowsPets&#x60; again. | [optional] |
| **advance_booking** | [**ListingContentUpdateRequestPoliciesBookingAdvanceBooking**](ListingContentUpdateRequestPoliciesBookingAdvanceBooking.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestPoliciesBooking.new(
  allows_pets: false,
  advance_booking: null
)
```

