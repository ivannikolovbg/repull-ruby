# Repull::GetAirbnbHouseRules200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in_time** | **String** | Earliest check-in, &#x60;HH:00&#x60; or &#x60;FLEXIBLE&#x60;. | [optional] |
| **check_in_time_end** | **String** | Latest check-in (Airbnb only). | [optional] |
| **check_out_time** | **String** |  | [optional] |
| **max_guests** | **Integer** |  | [optional] |
| **children** | [**GetAirbnbHouseRules200ResponseDataChildren**](GetAirbnbHouseRules200ResponseDataChildren.md) |  | [optional] |
| **infants** | [**GetAirbnbHouseRules200ResponseDataChildren**](GetAirbnbHouseRules200ResponseDataChildren.md) |  | [optional] |
| **pets** | [**GetAirbnbHouseRules200ResponseDataChildren**](GetAirbnbHouseRules200ResponseDataChildren.md) |  | [optional] |
| **smoking** | [**GetAirbnbHouseRules200ResponseDataChildren**](GetAirbnbHouseRules200ResponseDataChildren.md) |  | [optional] |
| **events** | [**GetAirbnbHouseRules200ResponseDataChildren**](GetAirbnbHouseRules200ResponseDataChildren.md) |  | [optional] |
| **expectations** | **Array&lt;Hash&lt;String, Object&gt;&gt;** |  | [optional] |
| **house_rules** | [**Array&lt;GetAirbnbHouseRules200ResponseDataHouseRulesInner&gt;**](GetAirbnbHouseRules200ResponseDataHouseRulesInner.md) |  | [optional] |
| **requests_during_stay** | **String** | The requests during the stay: the house rules as one text, as Airbnb shows them on the listing. &#x60;null&#x60; when empty. | [optional] |
| **local_rules** | [**GetAirbnbHouseRules200ResponseDataLocalRules**](GetAirbnbHouseRules200ResponseDataLocalRules.md) |  | [optional] |
| **quiet_hours** | [**GetAirbnbHouseRules200ResponseDataQuietHours**](GetAirbnbHouseRules200ResponseDataQuietHours.md) |  | [optional] |
| **requests_source** | **String** | Where the request fields come from: &#x60;airbnb&#x60; &#x3D; Repull&#39;s copy of Airbnb&#39;s current read (see &#x60;requestsSyncedAt&#x60;); &#x60;legacy_sync&#x60; &#x3D; the listing has not been read on Airbnb&#39;s newer API yet, so the values come from the older sync (it has no local rules or quiet hours); &#x60;none&#x60; &#x3D; no data yet. &#x60;?source&#x3D;live&#x60; reads Airbnb now. | [optional] |
| **requests_synced_at** | **Time** | When Repull last read these fields from Airbnb. | [optional] |
| **airbnb_property_id** | **String** | The Airbnb property this listing is grouped into (B&amp;B and serviced-apartment listings sharing a host and an address), else &#x60;null&#x60;. | [optional] |
| **property_fields** | **Array&lt;String&gt;** | The fields read live from the Airbnb property (grouped listings only). Empty when the listing is not grouped, or when the property could not be read and the stored copy is shown. | [optional] |
| **content_review** | [**GetAirbnbCheckoutGuide200ResponseContentReview**](GetAirbnbCheckoutGuide200ResponseContentReview.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbHouseRules200ResponseData.new(
  check_in_time: 16:00,
  check_in_time_end: 22:00,
  check_out_time: 11:00,
  max_guests: null,
  children: null,
  infants: null,
  pets: null,
  smoking: null,
  events: null,
  expectations: null,
  house_rules: null,
  requests_during_stay: Please remove your shoes inside.,
  local_rules: null,
  quiet_hours: null,
  requests_source: null,
  requests_synced_at: null,
  airbnb_property_id: 900001,
  property_fields: null,
  content_review: null
)
```

