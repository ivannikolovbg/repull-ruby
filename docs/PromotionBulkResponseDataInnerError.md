# Repull::PromotionBulkResponseDataInnerError

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **message** | **String** |  | [optional] |
| **code** | **String** | E.g. &#x60;not_found&#x60; (no running promotion of that type), &#x60;shared_promotion&#x60; (send &#x60;confirmShared: true&#x60;), &#x60;ambiguous_promotion&#x60; (several of that type — name one with &#x60;promotion.name&#x60;), or the channel’s refusal. | [optional] |
| **field** | **String** |  | [optional] |
| **promotion_ids** | **Array&lt;String&gt;** | &#x60;ambiguous_promotion&#x60;: the promotions it could be. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::PromotionBulkResponseDataInnerError.new(
  message: null,
  code: null,
  field: null,
  promotion_ids: null
)
```

