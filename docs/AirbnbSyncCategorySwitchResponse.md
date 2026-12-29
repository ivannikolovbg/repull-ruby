# Repull::AirbnbSyncCategorySwitchResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id. |  |
| **action** | **String** |  |  |
| **channel** | **String** |  |  |
| **airbnb_connection_id** | **String** | The connection switched (&#x60;GET /v1/channels/airbnb/listings/{id}&#x60; row &#x60;id&#x60;). |  |
| **airbnb_listing_id** | **String** | Airbnb&#39;s listing id. |  |
| **previous_sync_category** | **String** | The category Repull held for the listing before the call: &#x60;sync_all&#x60;, &#x60;sync_rates_and_availability&#x60;, &#x60;none&#x60;, or null when never recorded. |  |
| **sync_category** | **String** | The category after the switch. |  |
| **verified** | **Boolean** | True when &#x60;syncCategory&#x60; was read back from Airbnb after the write. &#x60;false&#x60; means the read-back could not run — Airbnb accepted the write, but it is unconfirmed. A read-back showing a different category is returned as &#x60;422 airbnb_rejected&#x60;, not as &#x60;verified: false&#x60;. |  |
| **writable** | **Boolean** | Whether Repull sends writes for the listing in this category (always &#x60;true&#x60; for the two categories this action sets). |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbSyncCategorySwitchResponse.new(
  id: null,
  action: null,
  channel: null,
  airbnb_connection_id: null,
  airbnb_listing_id: null,
  previous_sync_category: null,
  sync_category: null,
  verified: null,
  writable: null
)
```

