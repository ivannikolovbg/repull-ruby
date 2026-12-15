# Repull::ListingPublishAirbnbResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **channel** | **String** |  | [optional] |
| **result** | [**AirbnbPublishResult**](AirbnbPublishResult.md) |  | [optional] |
| **airbnb_property_id** | **String** | Only when the request sent &#x60;airbnbPropertyId&#x60;: the Airbnb multi-unit property the new room was created in. | [optional] |
| **pricing_ready_after** | **Time** | Only for a room created in a property: from when Airbnb takes prices for it (24 hours after creation). Prices it refused before then are sent again automatically; &#x60;result.warnings&#x60; carries &#x60;pricing_deferred&#x60; when that happened. | [optional] |
| **property_owned_left_out** | **Array&lt;String&gt;** | Only for a room created in a property: settings the listing had that belong to the property (e.g. &#x60;checkIn&#x60;, &#x60;cancellation&#x60;, &#x60;houseManual&#x60;) and were not pushed. Set them with &#x60;PUT /v1/channels/airbnb/properties/{id}&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingPublishAirbnbResponse.new(
  listing_id: null,
  channel: null,
  result: null,
  airbnb_property_id: null,
  pricing_ready_after: null,
  property_owned_left_out: null
)
```

