# Repull::AirbnbListingDetailsResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_airbnb_id** | **String** |  | [optional] |
| **name** | **String** |  | [optional] |
| **property_type_group** | **String** |  | [optional] |
| **property_type_category** | **String** |  | [optional] |
| **room_type_category** | **String** |  | [optional] |
| **person_capacity** | **Integer** |  | [optional] |
| **bedrooms** | **Integer** |  | [optional] |
| **beds** | **Integer** |  | [optional] |
| **bathrooms** | **String** |  | [optional] |
| **has_availability** | **Boolean** | Whether the Airbnb listing is live. &#x60;false&#x60; means unlisted on Airbnb — unrelated to the Repull record being active. | [optional] |
| **check_in_option** | **Hash&lt;String, Object&gt;** | &#x60;{ category, instruction }&#x60; — how the guest gets in. | [optional] |
| **listing_nickname** | **String** | The listing&#39;s internal name in Airbnb — host-only, never shown to guests. Set it with &#x60;PUT …/details&#x60; and &#x60;listing_nickname&#x60;. | [optional] |
| **wifi_network** | **String** | The Wi-Fi network name guests see. Set it with &#x60;PUT …/details&#x60; and &#x60;wifi_network&#x60;. | [optional] |
| **wifi_password** | **String** | The Wi-Fi password guests see. Set it with &#x60;PUT …/details&#x60; and &#x60;wifi_password&#x60;. | [optional] |
| **house_manual** | **String** | The house manual guests get after booking. Set it with &#x60;PUT …/details&#x60; and &#x60;house_manual&#x60;. | [optional] |
| **locked_fields** | **Array&lt;String&gt;** | Attributes Airbnb has locked from API updates on this listing, because the host edited them on Airbnb. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973. | [optional] |
| **updated_at** | **Time** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbListingDetailsResponse.new(
  listing_airbnb_id: null,
  name: null,
  property_type_group: null,
  property_type_category: null,
  room_type_category: null,
  person_capacity: null,
  bedrooms: null,
  beds: null,
  bathrooms: null,
  has_availability: null,
  check_in_option: null,
  listing_nickname: null,
  wifi_network: Seaside-Guest,
  wifi_password: null,
  house_manual: null,
  locked_fields: null,
  updated_at: null
)
```

