# Repull::PromotionBulkRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_ids** | **Array&lt;Integer&gt;** |  |  |
| **action** | **String** | &#x60;update&#x60;: set &#x60;blackoutDates&#x60; on each listing’s running promotion of that channel and type (Airbnb top-rated guests or mobile-only). |  |
| **promotion** | [**PromotionInput**](PromotionInput.md) |  |  |
| **blackout_dates** | [**PromotionBlackoutDatesChange**](PromotionBlackoutDatesChange.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PromotionBulkRequest.new(
  listing_ids: null,
  action: null,
  promotion: null,
  blackout_dates: null
)
```

