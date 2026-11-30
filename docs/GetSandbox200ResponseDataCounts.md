# Repull::GetSandbox200ResponseDataCounts

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listings** | **Integer** |  | [optional] |
| **reservations** | **Integer** |  | [optional] |
| **conversations** | **Integer** |  | [optional] |
| **reviews** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetSandbox200ResponseDataCounts.new(
  listings: 3,
  reservations: 193,
  conversations: 195,
  reviews: 118
)
```

