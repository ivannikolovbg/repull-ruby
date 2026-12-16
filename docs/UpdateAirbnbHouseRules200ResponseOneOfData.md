# Repull::UpdateAirbnbHouseRules200ResponseOneOfData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **requests_during_stay** | **String** |  | [optional] |
| **local_rules** | [**GetAirbnbHouseRules200ResponseDataLocalRules**](GetAirbnbHouseRules200ResponseDataLocalRules.md) |  | [optional] |
| **quiet_hours** | [**GetAirbnbHouseRules200ResponseDataQuietHours**](GetAirbnbHouseRules200ResponseDataQuietHours.md) |  | [optional] |
| **requests_source** | **String** | Where the request fields come from: &#x60;airbnb&#x60; &#x3D; Repull&#39;s copy of Airbnb&#39;s current read (see &#x60;requestsSyncedAt&#x60;); &#x60;legacy_sync&#x60; &#x3D; the listing has not been read on Airbnb&#39;s newer API yet, so the values come from the older sync (it has no local rules or quiet hours); &#x60;none&#x60; &#x3D; no data yet. &#x60;?source&#x3D;live&#x60; reads Airbnb now. | [optional] |
| **requests_synced_at** | **Time** | When Repull last read these fields from Airbnb. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbHouseRules200ResponseOneOfData.new(
  requests_during_stay: null,
  local_rules: null,
  quiet_hours: null,
  requests_source: null,
  requests_synced_at: null
)
```

