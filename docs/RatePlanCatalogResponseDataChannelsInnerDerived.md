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
| **available** | **Boolean** | Whether Partner Central offers linked (derived) plans on this listing&#39;s room type right now; false on properties where it answers its sheet with an error (create is &#x60;422 derived_not_available&#x60;), null when it could not be checked. | [optional] |
| **reason** | **String** | Set when &#x60;available&#x60; is false or null. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanCatalogResponseDataChannelsInnerDerived.new(
  kinds: null,
  adjust_percent: null,
  adjust_amount: null,
  follows_restrictions: null,
  follows_closed: null,
  shared_discount: null,
  available: null,
  reason: null
)
```

