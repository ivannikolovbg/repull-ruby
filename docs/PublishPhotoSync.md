# Repull::PublishPhotoSync

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **uploaded** | **Integer** | Listing photos uploaded in this publish. |  |
| **updated** | **Integer** | Photos already on the channel whose room (Airbnb), tags (Booking.com) or caption (Airbnb) were changed in place to follow the listing — not uploaded again. A photo&#39;s room or tags a channel cannot take are listed in the publish result&#39;s &#x60;warnings&#x60;. | [optional] |
| **deleted** | **Array&lt;String&gt;** | Channel photo ids deleted because the listing no longer has them. |  |
| **reordered** | **Boolean** | True when the channel&#39;s photo order was changed to follow the listing&#39;s. |  |
| **cover_photo_id** | **String** | The channel photo that is now the cover (Airbnb: the first photo; Booking.com: the property&#39;s main photo), when it was set or already right. |  |
| **pending** | **Integer** | Booking.com only: uploaded photos Booking.com is still processing. They get their position and, for the cover, the main-photo slot on the next publish. |  |
| **kept_channel_photos** | **Integer** | Photos on the channel that match no listing photo (the host added them there). Left alone. |  |
| **failures** | **Array&lt;String&gt;** | Every photo step that did not land, in words. Non-empty means &#x60;errors&#x60; has a &#x60;photos&#x60; entry and &#x60;published&#x60; is false. |  |
| **skipped** | **Array&lt;String&gt;** | Photo steps deliberately not taken, and why — e.g. a Booking.com property shared with other listings keeps its own main photo and gallery order. |  |

## Example

```ruby
require 'repull'

instance = Repull::PublishPhotoSync.new(
  uploaded: null,
  updated: null,
  deleted: null,
  reordered: null,
  cover_photo_id: null,
  pending: null,
  kept_channel_photos: null,
  failures: null,
  skipped: null
)
```

