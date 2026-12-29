# Repull::UpdateExpediaListingAvailability200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_ids** | **Array&lt;String&gt;** |  | [optional] |
| **dates** | **Integer** | How many dates were written. | [optional] |
| **operations** | **Integer** | How many operations were applied: the length of &#x60;operations[]&#x60;, or 1 for a write with one value set. | [optional] |
| **synced** | [**AvailabilityWriteResultSynced**](AvailabilityWriteResultSynced.md) |  | [optional] |
| **kept_closed** | [**Array&lt;KeptClosedNight&gt;**](KeptClosedNight.md) | Nights this write asked to open but did not apply, because a reservation holds them. Nothing in the write changed those nights; every night not listed was applied as asked. Empty when every night was applied. | [optional] |
| **warning** | **String** | Present only when something did not go as asked: a night was not applied (see &#x60;keptClosed&#x60;) or a channel push failed (see &#x60;synced.channels&#x60;). | [optional] |
| **expedia** | [**GetExpediaListingAvailability200ResponseExpedia**](GetExpediaListingAvailability200ResponseExpedia.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingAvailability200Response.new(
  listing_ids: null,
  dates: null,
  operations: 365,
  synced: null,
  kept_closed: null,
  warning: null,
  expedia: null
)
```

