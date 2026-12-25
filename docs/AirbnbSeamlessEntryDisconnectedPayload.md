# Repull::AirbnbSeamlessEntryDisconnectedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **object** | [**ListingWebhookObject**](ListingWebhookObject.md) |  |  |
| **status** | **String** | The listing&#39;s Seamless Entry &#x60;status&#x60; now. |  |
| **reason** | **String** | &#x60;removed_on_airbnb&#x60;: the host removed the lock from Seamless Entry in Airbnb. |  |
| **disconnected_at** | **Time** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbSeamlessEntryDisconnectedPayload.new(
  object: null,
  status: null,
  reason: null,
  disconnected_at: null
)
```

