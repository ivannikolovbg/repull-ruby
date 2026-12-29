# Repull::UpdateAirbnbListingCancellation200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **applied** | **Array&lt;String&gt;** |  | [optional] |
| **applied_to** | [**UpdateAirbnbListingCancellation200ResponseDataAppliedTo**](UpdateAirbnbListingCancellation200ResponseDataAppliedTo.md) |  | [optional] |
| **airbnb_property_id** | **String** | The Airbnb property this listing is grouped into (B&amp;B and serviced-apartment listings sharing a host and an address), else &#x60;null&#x60;. | [optional] |
| **cancellation** | [**GetAirbnbBookingSettings200ResponseDataCancellation**](GetAirbnbBookingSettings200ResponseDataCancellation.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbListingCancellation200ResponseData.new(
  applied: null,
  applied_to: null,
  airbnb_property_id: 900001,
  cancellation: null
)
```

