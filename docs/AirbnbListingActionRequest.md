# Repull::AirbnbListingActionRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **action** | **String** | &#x60;delete&#x60; deactivates the REPULL RECORD — billing and API visibility — and never calls Airbnb. &#x60;push&#x60;/&#x60;publish&#x60; push content to Airbnb. &#x60;unlist&#x60; takes the LIVE AIRBNB LISTING down so it stops taking bookings; &#x60;relist&#x60; puts it back up. Deactivating and unlisting are different operations with different blast radii and are deliberately different action names. &#x60;set_sync_category&#x60; switches what Airbnb lets Repull manage on the listing (&#x60;syncCategory&#x60;). |  |
| **sync_category** | **String** | REQUIRED for &#x60;set_sync_category&#x60;. &#x60;sync_all&#x60;: Repull manages content, rates and availability. &#x60;sync_rates_and_availability&#x60;: Repull would manage rates and availability only, with the host editing content on Airbnb. **Airbnb may refuse it**: on a tested listing Airbnb answered &#x60;synchronization_category must be one of [sync_all, none]&#x60;, returned as &#x60;422 airbnb_rejected&#x60;, and the listing kept its category. &#x60;sync_all&#x60; is the switch that works. &#x60;none&#x60; is not offered: it would stop API management of the listing (Airbnb then refuses every API write). | [optional] |
| **airbnb_connection_id** | **String** | For &#x60;push&#x60;/&#x60;publish&#x60;: the Airbnb connection to update (from &#x60;GET /v1/channels/airbnb/listings/{id}&#x60;). Pass this OR &#x60;hostId&#x60;. REQUIRED for &#x60;unlist&#x60;/&#x60;relist&#x60;: a listing can be connected to more than one Airbnb listing and the wrong one cannot be un-taken-down through this API. Optional for &#x60;set_sync_category&#x60;: defaults to the listing&#39;s primary connection. | [optional] |
| **host_id** | **String** | For &#x60;push&#x60;/&#x60;publish&#x60;: create + publish a new Airbnb listing under this host. Pass this OR &#x60;airbnbConnectionId&#x60;. | [optional] |
| **force** | **Boolean** | For &#x60;push&#x60;/&#x60;publish&#x60;: re-push every field, ignoring dirty-field tracking. | [optional][default to false] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbListingActionRequest.new(
  action: null,
  sync_category: null,
  airbnb_connection_id: null,
  host_id: null,
  force: null
)
```

