# Repull::GetExpediaListingAvailability200ResponseExpedia

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **Integer** |  | [optional] |
| **property_id** | **String** |  | [optional] |
| **room_type_id** | **String** |  | [optional] |
| **room_type_name** | **String** |  | [optional] |
| **connection_id** | **String** |  | [optional] |
| **currency** | **String** |  | [optional] |
| **sync_enabled** | **Boolean** | Rates &amp; availability sync is on for the property: writes reach Expedia only when true. | [optional] |
| **rate_source_listing_id** | **Integer** | The unit whose price and stay rules the room type uses; null &#x3D; the lowest price among the free units. | [optional] |
| **unit_listing_ids** | **Array&lt;Integer&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaListingAvailability200ResponseExpedia.new(
  listing_id: null,
  property_id: null,
  room_type_id: null,
  room_type_name: null,
  connection_id: null,
  currency: null,
  sync_enabled: null,
  rate_source_listing_id: null,
  unit_listing_ids: null
)
```

