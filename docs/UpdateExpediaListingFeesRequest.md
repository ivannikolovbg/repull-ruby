# Repull::UpdateExpediaListingFeesRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **module_id** | **String** |  | [optional] |
| **amenities** | [**Array&lt;UpdateExpediaListingAmenitiesRequestAmenitiesInner&gt;**](UpdateExpediaListingAmenitiesRequestAmenitiesInner.md) |  | [optional] |
| **guest_fee** | **Hash&lt;String, Object&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingFeesRequest.new(
  module_id: null,
  amenities: null,
  guest_fee: null
)
```

