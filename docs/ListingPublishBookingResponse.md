# Repull::ListingPublishBookingResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **channel** | **String** |  | [optional] |
| **publish_id** | **String** | This publish&#39;s id — the same id &#x60;GET /v1/listings/{id}/publish-status&#x60; shows on the booking channel&#39;s &#x60;lastPublish&#x60;. | [optional] |
| **result** | [**BookingPublishResult**](BookingPublishResult.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingPublishBookingResponse.new(
  listing_id: null,
  channel: null,
  publish_id: bp_3f2a9c0e1b7d4a6f8e5c2b1a0d9f8e7c,
  result: null
)
```

