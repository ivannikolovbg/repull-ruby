# Repull::BookingHostPhotoResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **hotel_id** | **String** |  | [optional] |
| **changed** | **Array&lt;String&gt;** |  | [optional] |
| **photo_url** | **String** | Booking.com&#39;s copy of the photo; null after a removal. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingHostPhotoResponse.new(
  listing_id: null,
  hotel_id: null,
  changed: [&quot;photo&quot;],
  photo_url: null
)
```

