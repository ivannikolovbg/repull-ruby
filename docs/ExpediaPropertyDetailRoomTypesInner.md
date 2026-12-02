# Repull::ExpediaPropertyDetailRoomTypesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **room_type_id** | **String** |  | [optional] |
| **name** | **String** |  | [optional] |
| **units** | **Integer** | How many units this room type sells, when known. | [optional] |
| **max_occupancy** | **Integer** |  | [optional] |
| **rate_plan_id** | **String** | The standalone rate plan rates are pushed to. | [optional] |
| **package_rate_plan_id** | **String** |  | [optional] |
| **listing_ids** | **Array&lt;Integer&gt;** | Listings mapped as this room type&#39;s units. | [optional] |
| **rate_source_listing_id** | **Integer** | The listing whose price the room type sells at; null &#x3D; the lowest-priced free unit each night. | [optional] |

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

