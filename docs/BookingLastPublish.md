# Repull::BookingLastPublish

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **published** | **Boolean** | True only when EVERY attempted section reached Booking.com. |  |
| **sections** | **Array&lt;String&gt;** | Sections that landed on Booking.com. |  |
| **errors** | [**Array&lt;BookingPublishSectionError&gt;**](BookingPublishSectionError.md) | Per-section failures. Empty when &#x60;published&#x60; is true. |  |
| **reason** | **String** | Set when the publish never started at all — most often because the listing is not mapped to any Booking.com property yet. Finish the Connect flow (&#x60;POST /v1/connect/booking/map-rooms&#x60;) and publish again. | [optional] |
| **hotel_id** | **String** | The Booking.com property this publish wrote into — resolved from the listing&#39;s mapping, or the one you named. Always read it back: a listing can be mapped to several properties, and this states which one actually received the content. Null when the listing is mapped to no property, in which case nothing was pushed. | [optional] |
| **warnings** | **Array&lt;String&gt;** | Steps that did not fail the publish but need your attention — e.g. photos Booking.com is still processing: their position and the main photo follow on the next publish. | [optional] |
| **photos** | [**PublishPhotoSync**](PublishPhotoSync.md) |  | [optional] |
| **skipped** | [**Array&lt;BookingPublishResultSkippedInner&gt;**](BookingPublishResultSkippedInner.md) | Sections the publish deliberately left as Booking.com has them, with the reason — neither landed nor failed. E.g. a property description the host set in the Extranet, kept because the listing&#39;s description was not changed since the last publish; the facilities Booking.com holds, kept because the listing&#39;s amenities were not changed; a derived rate plan&#39;s cancellation policy. Change the content through &#x60;PUT /v1/listings/{id}/content&#x60; and publish again to send it. Empty when nothing was left alone. | [optional] |
| **publish_id** | **String** | The publish this result belongs to — the &#x60;publishId&#x60; the publish call returned. | [optional] |
| **started_at** | **Time** |  | [optional] |
| **finished_at** | **Time** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingLastPublish.new(
  published: null,
  sections: [details, description, photos],
  errors: null,
  reason: null,
  hotel_id: null,
  warnings: null,
  photos: null,
  skipped: null,
  publish_id: null,
  started_at: null,
  finished_at: null
)
```

