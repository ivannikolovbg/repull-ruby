# Repull::AddBookingListingPhotos201ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **queued** | **Integer** |  | [optional] |
| **booking** | **Hash&lt;String, Object&gt;** | Booking.com&#39;s answer to the upload (pending photo ids). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AddBookingListingPhotos201ResponseData.new(
  queued: null,
  booking: null
)
```

