# Repull::RatePlanCatalogResponseDataChannelsInnerDerived

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **kinds** | **Array&lt;String&gt;** |  | [optional] |
| **adjust_percent** | [**RatePlanCatalogResponseDataChannelsInnerDerivedAdjustPercent**](RatePlanCatalogResponseDataChannelsInnerDerivedAdjustPercent.md) |  | [optional] |
| **adjust_amount** | **Boolean** | false: no fixed-amount derived plan. | [optional] |
| **follows_restrictions** | **Boolean** |  | [optional] |
| **follows_closed** | **Boolean** |  | [optional] |
| **shared_discount** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanCatalogResponseDataChannelsInnerDerived.new(
  kinds: null,
  adjust_percent: null,
  adjust_amount: null,
  follows_restrictions: null,
  follows_closed: null,
  shared_discount: null
)
```

