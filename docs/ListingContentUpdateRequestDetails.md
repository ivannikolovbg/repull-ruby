# Repull::ListingContentUpdateRequestDetails

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_type** | **String** | Free-form property type; mapped to Airbnb&#39;s property-type group at publish time. | [optional] |
| **property_type_category** | **String** | Airbnb&#39;s &#x60;property_type_category&#x60;, e.g. &#x60;apartment&#x60;, &#x60;condominium&#x60;, &#x60;townhouse&#x60;. | [optional] |
| **room_type_category** | **String** | What the guest gets of the property. | [optional] |
| **wifi_network** | **String** | WiFi network name, sent to Airbnb with the listing details. | [optional] |
| **wifi_password** | **String** | WiFi password, sent to Airbnb with the listing details. | [optional] |
| **house_manual** | **String** | House manual guests see after booking. | [optional] |
| **directions** | **String** | Directions to the property guests see after booking. | [optional] |
| **property_size** | [**ListingContentUpdateRequestDetailsPropertySize**](ListingContentUpdateRequestDetailsPropertySize.md) |  | [optional] |
| **year_built** | **Integer** | Year the building was built. | [optional] |
| **number_of_floors** | **Integer** | Floors in the building. | [optional] |
| **listing_floor** | **Integer** | Floor the listing is on (0 &#x3D; ground floor). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestDetails.new(
  property_type: apartment,
  property_type_category: null,
  room_type_category: null,
  wifi_network: Casa-Guest,
  wifi_password: sunny-loft-24,
  house_manual: The boiler switch is in the hall cupboard.,
  directions: Enter through the blue gate on Rua Nova.,
  property_size: null,
  year_built: 1998,
  number_of_floors: 4,
  listing_floor: 2
)
```

