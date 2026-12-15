# Repull::ListingPublishAirbnbRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb_connection_id** | **String** | Existing Airbnb connection row id | [optional] |
| **host_id** | **String** | Airbnb host id (required for first-time creates) | [optional] |
| **force** | **Boolean** | Re-push every section, ignoring dirty-fields tracking | [optional][default to false] |
| **airbnb_property_id** | **String** | Create the listing as a ROOM inside this Airbnb multi-unit property (a string: property ids are 19 digits). The property&#39;s account is used, so &#x60;hostId&#x60; may be left out. The room takes the property&#39;s address, check-in/out, house rules, Instant Book and cancellation: they are not pushed, and &#x60;propertyOwnedLeftOut&#x60; names any the listing had. A new room can refuse prices for up to 24 hours (&#x60;pricingReadyAfter&#x60;); Repull sends them again after that. Cannot be combined with &#x60;airbnbConnectionId&#x60;. Errors: &#x60;409 airbnb_property_full&#x60;, &#x60;422 airbnb_host_mismatch&#x60;. See https://repull.dev/docs/channels/airbnb/properties | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingPublishAirbnbRequest.new(
  airbnb_connection_id: null,
  host_id: null,
  force: null,
  airbnb_property_id: 1516536547027629608
)
```

