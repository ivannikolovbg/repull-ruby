# Repull::BookingBulkVerifyHotelsResponseCounts

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **claimed** | **Integer** |  |  |
| **awaiting_designation** | **Integer** |  |  |
| **property_already_connected** | **Integer** |  |  |
| **not_found** | **Integer** |  |  |
| **invalid_format** | **Integer** |  |  |
| **error** | **Integer** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::BookingBulkVerifyHotelsResponseCounts.new(
  claimed: 2,
  awaiting_designation: 1,
  property_already_connected: 1,
  not_found: 0,
  invalid_format: 0,
  error: 0
)
```

