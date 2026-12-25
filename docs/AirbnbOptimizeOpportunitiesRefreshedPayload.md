# Repull::AirbnbOptimizeOpportunitiesRefreshedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **object** | [**ListingWebhookObject**](ListingWebhookObject.md) |  |  |
| **counts** | [**AirbnbOptimizeOpportunitiesRefreshedPayloadCounts**](AirbnbOptimizeOpportunitiesRefreshedPayloadCounts.md) |  |  |
| **opportunities** | [**Array&lt;AirbnbOptimizeOpportunitiesRefreshedPayloadOpportunitiesInner&gt;**](AirbnbOptimizeOpportunitiesRefreshedPayloadOpportunitiesInner.md) |  |  |
| **removed_opportunity_ids** | **Array&lt;String&gt;** | Opportunities Airbnb withdrew in this refresh. Holds of a withdrawn opportunity are released and its free nights reopen. |  |
| **refreshed_at** | **Time** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbOptimizeOpportunitiesRefreshedPayload.new(
  object: null,
  counts: null,
  opportunities: null,
  removed_opportunity_ids: null,
  refreshed_at: null
)
```

