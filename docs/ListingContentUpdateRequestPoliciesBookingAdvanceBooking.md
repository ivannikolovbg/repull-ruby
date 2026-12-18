# Repull::ListingContentUpdateRequestPoliciesBookingAdvanceBooking

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **min_hours** | **Integer** |  | [optional] |
| **max_days** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestPoliciesBookingAdvanceBooking.new(
  min_hours: 24,
  max_days: 360
)
```

