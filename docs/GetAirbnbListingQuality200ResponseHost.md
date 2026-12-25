# Repull::GetAirbnbListingQuality200ResponseHost

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb_host_id** | **String** | The Airbnb host (user) id. |  |
| **monthly** | [**Array&lt;GetAirbnbListingQuality200ResponseHostMonthlyInner&gt;**](GetAirbnbListingQuality200ResponseHostMonthlyInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingQuality200ResponseHost.new(
  airbnb_host_id: 1234567890123456789,
  monthly: null
)
```

