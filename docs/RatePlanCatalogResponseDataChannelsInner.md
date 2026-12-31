# Repull::RatePlanCatalogResponseDataChannelsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  | [optional] |
| **property_id** | **String** |  | [optional] |
| **capabilities** | **Hash&lt;String, Boolean&gt;** |  | [optional] |
| **meal_plans** | [**Array&lt;RatePlanCatalogResponseDataChannelsInnerMealPlansInner&gt;**](RatePlanCatalogResponseDataChannelsInnerMealPlansInner.md) |  | [optional] |
| **cancellation_policies** | [**Array&lt;RatePlanCatalogResponseDataChannelsInnerCancellationPoliciesInner&gt;**](RatePlanCatalogResponseDataChannelsInnerCancellationPoliciesInner.md) |  | [optional] |
| **limits** | [**RatePlanCatalogResponseDataChannelsInnerLimits**](RatePlanCatalogResponseDataChannelsInnerLimits.md) |  | [optional] |
| **calendar_plan_id** | **String** |  | [optional] |
| **fields** | **Array&lt;String&gt;** | Expedia: the plan fields a create / update takes. | [optional] |
| **derived** | [**RatePlanCatalogResponseDataChannelsInnerDerived**](RatePlanCatalogResponseDataChannelsInnerDerived.md) |  | [optional] |
| **note** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanCatalogResponseDataChannelsInner.new(
  channel: null,
  property_id: null,
  capabilities: null,
  meal_plans: null,
  cancellation_policies: null,
  limits: null,
  calendar_plan_id: null,
  fields: null,
  derived: null,
  note: null
)
```

