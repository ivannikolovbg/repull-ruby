# Repull::PromotionBulkRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_ids** | **Array&lt;Integer&gt;** | Repull listing ids. The ids as reads return them (strings such as &#x60;\&quot;12345\&quot;&#x60;) are accepted too. |  |
| **action** | **String** | &#x60;update&#x60;: change each listing’s running promotion of that channel and type — with &#x60;changes&#x60; (the fields of &#x60;PATCH /v1/listings/{id}/promotions/{promotionId}&#x60;, e.g. a Booking.com deal’s &#x60;discountPercent&#x60; or &#x60;rules&#x60;), or with &#x60;blackoutDates&#x60; (Airbnb top-rated guests or mobile-only). Expedia: &#x60;add&#x60; creates the promotion once per Expedia property (it belongs to the property) and answers it for each of that property’s listings; &#x60;remove&#x60; pauses the property’s running promotions of that type and audience. |  |
| **promotion** | [**PromotionInput**](PromotionInput.md) |  |  |
| **changes** | [**PromotionUpdateRequest**](PromotionUpdateRequest.md) | &#x60;update&#x60; only: the same fields as updating one promotion, applied to each listing’s promotion of &#x60;promotion.channel&#x60; and &#x60;promotion.type&#x60; (narrowed by &#x60;promotion.name&#x60; when the listing has several). &#x60;rules&#x60;, when sent, replace the old rules whole. A Booking.com promotion that also covers other listings’ rooms needs &#x60;confirmShared: true&#x60;, and is changed once even when several of those listings are in &#x60;listingIds&#x60;. | [optional] |
| **blackout_dates** | [**PromotionBlackoutDatesChange**](PromotionBlackoutDatesChange.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PromotionBulkRequest.new(
  listing_ids: null,
  action: null,
  promotion: null,
  changes: null,
  blackout_dates: null
)
```

