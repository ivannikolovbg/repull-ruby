# Repull::UpdateExpediaListingAmenitiesRequestAmenitiesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **amenity_id** | **String** |  |  |
| **value** | [**UpdateVrboListingPermitsRequestSettingsInnerValue**](UpdateVrboListingPermitsRequestSettingsInnerValue.md) |  | [optional] |
| **exist** | **Boolean** | &#x60;false&#x60; &#x3D; Partner Central&#39;s \&quot;no\&quot; for this amenity. | [optional] |
| **negative_state** | [**UpdateExpediaListingAmenitiesRequestAmenitiesInnerNegativeState**](UpdateExpediaListingAmenitiesRequestAmenitiesInnerNegativeState.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingAmenitiesRequestAmenitiesInner.new(
  amenity_id: null,
  value: null,
  exist: null,
  negative_state: null
)
```

