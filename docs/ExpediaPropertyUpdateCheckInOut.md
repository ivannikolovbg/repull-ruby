# Repull::ExpediaPropertyUpdateCheckInOut

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in_from** | **String** |  | [optional] |
| **check_in_until** | **String** | Omit or null for no end time. | [optional] |
| **check_out_by** | **String** |  | [optional] |
| **self_check_in** | **String** |  | [optional] |
| **front_desk** | **Boolean** |  | [optional] |
| **minimum_age** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaPropertyUpdateCheckInOut.new(
  check_in_from: 16:00,
  check_in_until: 23:00,
  check_out_by: 11:00,
  self_check_in: null,
  front_desk: null,
  minimum_age: 25
)
```

