# Repull::RatePlan

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Channel and channel id. The same value as &#x60;financials.ratePlan.id&#x60; on reservations. | [optional] |
| **channel** | **String** |  | [optional] |
| **channel_rate_plan_id** | **String** | The id on the channel (Booking.com: the &#x60;rateId&#x60; of availability writes). | [optional] |
| **name** | **String** |  | [optional] |
| **type** | **String** |  | [optional] |
| **active** | **Boolean** |  | [optional] |
| **scope** | **String** | Booking.com plans belong to the property and are sold on the rooms in &#x60;rooms&#x60;; Expedia plans belong to one room type. | [optional] |
| **property_id** | **String** | Booking.com Hotel ID / Expedia property id. | [optional] |
| **derived** | [**RatePlanDerived**](RatePlanDerived.md) |  | [optional] |
| **also_changed** | **Array&lt;String&gt;** | Expedia, only on the answer to a derived-plan write that changed the discount: the other plans of the same kind on the room type, which Partner Central moved to the same discount. | [optional] |
| **also_created** | **Array&lt;String&gt;** | Expedia, only on the answer to a create of a &#x60;non_refundable&#x60; derived plan: the other plans Partner Central made with it (the non-refundable copy of the room type&#39;s package plan). | [optional] |
| **already_existed** | **Boolean** | Expedia, only on the answer to a derived-plan create that Partner Central already held at that discount (a retried request): the existing plan is returned with &#x60;200&#x60; and nothing was written. | [optional] |
| **cancellation_policy** | [**RatePlanCancellationPolicy**](RatePlanCancellationPolicy.md) |  | [optional] |
| **meal_plan** | **String** |  | [optional] |
| **rooms** | [**Array&lt;RatePlanRoomsInner&gt;**](RatePlanRoomsInner.md) |  | [optional] |
| **pricing_type** | **String** | Booking.com: the pricing type of the plan&#39;s room-rates; &#x60;mixed&#x60; when its rooms differ, null when it is sold on none. Change it with PATCH &#x60;pricingType&#x60;. | [optional] |
| **pricing_model** | **String** | Expedia: how the property prices — &#x60;per_day&#x60; (one rate per night for the guests the plan includes) or &#x60;occupancy_based&#x60; (a rate per guest count: &#x60;occupancyPrices&#x60; on &#x60;PUT /v1/availability/{propertyId}&#x60;). Set per property in Partner Central. Null when Partner Central did not say. | [optional] |
| **occupancy_rules** | [**RatePlanOccupancyRules**](RatePlanOccupancyRules.md) |  | [optional] |
| **pricing_type_change** | [**RatePlanPricingTypeChange**](RatePlanPricingTypeChange.md) |  | [optional] |
| **is_calendar_plan** | **Boolean** | The plan the listing calendar prices. It can&#39;t be deactivated, unlinked or made derived. | [optional] |
| **managed_by** | **String** | &#x60;api&#x60;: created through the API. &#x60;channel&#x60;: made on the channel (Extranet, Partner Central) or the listing&#39;s own plan. | [optional] |
| **warnings** | **Array&lt;String&gt;** |  | [optional] |
| **expedia** | **Hash&lt;String, Object&gt;** | Expedia only: the plan as Partner Central states it. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlan.new(
  id: booking:70596571,
  channel: null,
  channel_rate_plan_id: 70596571,
  name: null,
  type: null,
  active: null,
  scope: null,
  property_id: null,
  derived: null,
  also_changed: null,
  also_created: null,
  already_existed: null,
  cancellation_policy: null,
  meal_plan: null,
  rooms: null,
  pricing_type: null,
  pricing_model: null,
  occupancy_rules: null,
  pricing_type_change: null,
  is_calendar_plan: null,
  managed_by: null,
  warnings: null,
  expedia: null
)
```

