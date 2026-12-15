# Repull::SetLengthOfStayDiscounts200ResponseDataAllOfResultsInnerPromotionsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **min_nights** | **Integer** |  | [optional] |
| **percent** | **Integer** |  | [optional] |
| **action** | **String** |  | [optional] |
| **promotion_id** | **Integer** | The id in &#x60;GET /v1/listings/{id}/promotions&#x60;. | [optional] |
| **external_id** | **String** | Booking.com&#39;s promotion id. | [optional] |
| **error** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SetLengthOfStayDiscounts200ResponseDataAllOfResultsInnerPromotionsInner.new(
  min_nights: null,
  percent: null,
  action: null,
  promotion_id: null,
  external_id: null,
  error: null
)
```

