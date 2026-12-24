# Repull::AddBookingListingPhotosRequestPhotosInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **url** | **String** | A hosted http(s) JPEG or PNG Booking.com can download. |  |
| **tag_ids** | **Array&lt;Integer&gt;** | Booking.com tag ids (&#x60;tags&#x60; of &#x60;GET …/photos&#x60;). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AddBookingListingPhotosRequestPhotosInner.new(
  url: null,
  tag_ids: null
)
```

