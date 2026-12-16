# Repull::UpdateAirbnbHouseRules200ResponseOneOf1

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **airbnb_listing_id** | **String** |  | [optional] |
| **locale** | **String** |  | [optional] |
| **written** | **Array&lt;String&gt;** |  | [optional] |
| **blocked_fields** | **Array&lt;String&gt;** |  | [optional] |
| **applied_to** | [**UpdateAirbnbListingCancellation200ResponseDataAppliedTo**](UpdateAirbnbListingCancellation200ResponseDataAppliedTo.md) |  | [optional] |
| **airbnb_property_id** | **String** | The Airbnb property this listing is grouped into (B&amp;B and serviced-apartment listings sharing a host and an address), else &#x60;null&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbHouseRules200ResponseOneOf1.new(
  listing_id: null,
  airbnb_listing_id: null,
  locale: null,
  written: null,
  blocked_fields: null,
  applied_to: null,
  airbnb_property_id: 900001
)
```

