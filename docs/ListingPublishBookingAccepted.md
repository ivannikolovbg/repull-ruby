# Repull::ListingPublishBookingAccepted

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **channel** | **String** |  |  |
| **publish_id** | **String** |  |  |
| **status** | **String** |  |  |
| **already_running** | **Boolean** | True when a publish of this listing was already running: this is its id, and no second publish was started. | [optional] |
| **started_at** | **Time** |  | [optional] |
| **hotel_id** | **String** | The Booking.com property being published into. | [optional] |
| **status_url** | **String** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ListingPublishBookingAccepted.new(
  listing_id: null,
  channel: null,
  publish_id: bp_3f2a9c0e1b7d4a6f8e5c2b1a0d9f8e7c,
  status: null,
  already_running: null,
  started_at: null,
  hotel_id: null,
  status_url: /v1/listings/43939/publish-status
)
```

