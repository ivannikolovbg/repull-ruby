# Repull::PromotionBulkResponseDataInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **ok** | **Boolean** |  | [optional] |
| **promotion** | [**Promotion**](Promotion.md) |  | [optional] |
| **promotions** | [**Array&lt;Promotion&gt;**](Promotion.md) | Expedia &#x60;remove&#x60;: every promotion paused on the listing’s property, when it was more than one (&#x60;promotion&#x60; is the first). | [optional] |
| **error** | [**PromotionBulkResponseDataInnerError**](PromotionBulkResponseDataInnerError.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PromotionBulkResponseDataInner.new(
  listing_id: null,
  ok: null,
  promotion: null,
  promotions: null,
  error: null
)
```

