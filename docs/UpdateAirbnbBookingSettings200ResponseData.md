# Repull::UpdateAirbnbBookingSettings200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **applied** | **Array&lt;String&gt;** | Which upstream groups this request wrote. &#x60;propertyAttributes&#x60; is the Airbnb property of a grouped listing. |  |
| **applied_to** | [**UpdateAirbnbBookingSettings200ResponseDataAppliedTo**](UpdateAirbnbBookingSettings200ResponseDataAppliedTo.md) |  | [optional] |
| **airbnb_property_id** | **String** | The Airbnb property this listing is grouped into (B&amp;B and serviced-apartment listings sharing a host and an address), else &#x60;null&#x60;. For a grouped listing the property owns check-in/out, Instant Book and the cancellation policy, and they are the same for every room. | [optional] |
| **settings** | [**UpdateAirbnbBookingSettings200ResponseDataSettings**](UpdateAirbnbBookingSettings200ResponseDataSettings.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbBookingSettings200ResponseData.new(
  applied: null,
  applied_to: null,
  airbnb_property_id: 900001,
  settings: null
)
```

