# Repull::ListingContentUpdateRequestPoliciesBooking

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **allows_pets** | **Boolean** | &#x60;false&#x60; keeps pets — and the pet fee — off Booking.com while &#x60;allowsPets&#x60; stays true for Airbnb and the other channels. The next Booking.com publish sets the property to \&quot;pets not allowed\&quot; and removes any pet fee (&#x60;PETFEE&#x60;) from it. &#x60;true&#x60; allows pets on Booking.com only. &#x60;null&#x60; clears the override, so Booking.com follows &#x60;allowsPets&#x60; again. | [optional] |
| **advance_booking** | [**ListingContentUpdateRequestPoliciesBookingAdvanceBooking**](ListingContentUpdateRequestPoliciesBookingAdvanceBooking.md) |  | [optional] |
| **copy_fees** | **Boolean** | &#x60;false&#x60; stops copying the listing&#39;s fees (cleaning fee, pet fee) to the Booking.com property, for a property whose charges you manage elsewhere. &#x60;true&#x60; or &#x60;null&#x60; copies them again on the next Booking.com publish. Same setting as &#x60;copy_fees&#x60; when the property was created. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestPoliciesBooking.new(
  allows_pets: false,
  advance_booking: null,
  copy_fees: false
)
```

