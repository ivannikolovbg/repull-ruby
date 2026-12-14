# Repull::GetAirbnbLocation200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **address** | [**GetAirbnbLocation200ResponseDataAddress**](GetAirbnbLocation200ResponseDataAddress.md) |  | [optional] |
| **address_editable** | **Boolean** |  | [optional] |
| **lat** | **Float** |  | [optional] |
| **lng** | **Float** |  | [optional] |
| **show_exact_location** | **Boolean** |  | [optional] |
| **directions** | **String** |  | [optional] |
| **airbnb_property_id** | **String** | The Airbnb property this listing is grouped into (B&amp;B and serviced-apartment listings sharing a host and an address), else &#x60;null&#x60;. | [optional] |
| **property_fields** | **Array&lt;String&gt;** | The fields read live from the Airbnb property (grouped listings only). Empty when the listing is not grouped, or when the property could not be read and the stored copy is shown. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbLocation200ResponseData.new(
  address: null,
  address_editable: null,
  lat: null,
  lng: null,
  show_exact_location: null,
  directions: null,
  airbnb_property_id: 900001,
  property_fields: null
)
```

