# Repull::UpdateAirbnbPropertyRequestLocation

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **address** | [**UpdateAirbnbPropertyRequestLocationAddress**](UpdateAirbnbPropertyRequestLocationAddress.md) |  | [optional] |
| **lat** | **Float** |  | [optional] |
| **lng** | **Float** |  | [optional] |
| **show_exact_location** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbPropertyRequestLocation.new(
  address: null,
  lat: null,
  lng: null,
  show_exact_location: null
)
```

