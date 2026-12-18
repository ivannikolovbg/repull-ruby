# Repull::BookingSetupRequestAdvanceBooking

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **min_hours** | **Integer** |  | [optional] |
| **max_days** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingSetupRequestAdvanceBooking.new(
  min_hours: 24,
  max_days: 360
)
```

