# Repull::GetAirbnbListingQuality200ResponseHost

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb_host_id** | **String** | The Airbnb host (user) id. |  |
| **source** | **String** | &#x60;airbnb&#x60;: Airbnb&#39;s own host-account numbers. &#x60;listings_aggregate&#x60;: summed by Repull from the host&#39;s listings in your workspace (counts summed, rates &#x60;null&#x60;). |  |
| **monthly** | [**Array&lt;GetAirbnbListingQuality200ResponseHostMonthlyInner&gt;**](GetAirbnbListingQuality200ResponseHostMonthlyInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingQuality200ResponseHost.new(
  airbnb_host_id: 1234567890123456789,
  source: listings_aggregate,
  monthly: null
)
```

