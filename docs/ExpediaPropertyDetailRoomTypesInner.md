# Repull::ExpediaPropertyDetailRoomTypesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **room_type_id** | **String** |  | [optional] |
| **name** | **String** |  | [optional] |
| **units** | **Integer** | How many units this room type sells: Partner Central&#39;s count for it, or, when Partner Central gives none (a room type made in the onboarding wizard shows 0 of its own), the listings mapped as its units — what every rates &amp; availability push sells it with. &#x60;null&#x60; only when neither is known. | [optional] |
| **max_occupancy** | **Integer** |  | [optional] |
| **rate_plan_id** | **String** | The standalone rate plan rates are pushed to. | [optional] |
| **package_rate_plan_id** | **String** |  | [optional] |
| **listing_ids** | **Array&lt;String&gt;** | Listings mapped as this room type&#39;s units. | [optional] |
| **rate_source_listing_id** | **String** | The listing whose price the room type sells at; null &#x3D; the lowest-priced free unit each night. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaPropertyDetailRoomTypesInner.new(
  room_type_id: null,
  name: null,
  units: null,
  max_occupancy: null,
  rate_plan_id: null,
  package_rate_plan_id: null,
  listing_ids: null,
  rate_source_listing_id: null
)
```

