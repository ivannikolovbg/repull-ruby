# Repull::AirbnbListingDetailsWriteRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_type_group** | **String** | The coarse building family. | [optional] |
| **property_type_category** | **String** | The specific type inside the group, e.g. &#x60;apartment&#x60;, &#x60;condominium&#x60;, &#x60;townhouse&#x60;, &#x60;guesthouse&#x60;. Airbnb validates it against the group, so send both when you are changing the kind of property. | [optional] |
| **room_type_category** | **String** | What the guest gets of the property. | [optional] |
| **quiet_hours** | [**Array&lt;AirbnbListingDetailsWriteRequestQuietHoursInner&gt;**](AirbnbListingDetailsWriteRequestQuietHoursInner.md) | Whole hours on a 24h clock, as strings. | [optional] |
| **check_in_option** | [**AirbnbListingDetailsWriteRequestCheckInOption**](AirbnbListingDetailsWriteRequestCheckInOption.md) |  | [optional] |
| **house_manual** | **String** | The house manual guests see after booking. | [optional] |
| **directions** | **String** | Directions to the property, shown to booked guests. | [optional] |
| **wifi_network** | **String** | Wi-Fi network name. | [optional] |
| **wifi_password** | **String** | Wi-Fi password. | [optional] |
| **person_capacity** | **Integer** | The most guests the place sleeps. Read back as &#x60;personCapacity&#x60;. | [optional] |
| **bedrooms** | **Integer** | Number of bedrooms (0 for a studio). Read back as &#x60;bedrooms&#x60;. | [optional] |
| **beds** | **Integer** | Number of beds. Read back as &#x60;beds&#x60;. | [optional] |
| **bathrooms** | **Float** | Number of bathrooms, in halves (1.5 &#x3D; one full and one half bathroom). Read back as &#x60;bathrooms&#x60; (a string, e.g. &#x60;\&quot;2.5\&quot;&#x60;). | [optional] |
| **listing_nickname** | **String** | The listing&#39;s internal name in Airbnb — shown only to the host (in the listings list, calendar and reservations), never to guests. 1-40 characters; Airbnb refuses longer. Not the guest-facing title, which is &#x60;name&#x60; on &#x60;PUT …/descriptions&#x60;. Read it back as &#x60;listingNickname&#x60; on &#x60;GET …/details&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbListingDetailsWriteRequest.new(
  property_type_group: null,
  property_type_category: null,
  room_type_category: null,
  quiet_hours: null,
  check_in_option: null,
  house_manual: null,
  directions: null,
  wifi_network: null,
  wifi_password: null,
  person_capacity: 8,
  bedrooms: 4,
  beds: 4,
  bathrooms: 2.5,
  listing_nickname: Storgatan 12
)
```

