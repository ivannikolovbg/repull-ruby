# Repull::ListBookingListingPhotos200ResponseDataPhotosInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Booking.com photo id — what every photo write takes. | [optional] |
| **url** | **String** |  | [optional] |
| **width** | **Integer** |  | [optional] |
| **height** | **Integer** |  | [optional] |
| **quality** | **String** |  | [optional] |
| **tag_ids** | **Array&lt;String&gt;** | Booking.com tag ids on the photo (names in &#x60;tags&#x60;). | [optional] |
| **cover** | **Boolean** | The property&#39;s main photo. | [optional] |
| **rank** | **Integer** | Position in the property gallery, 1 &#x3D; first. Null when the photo is not in the gallery. | [optional] |
| **in_room_gallery** | **Boolean** | In the gallery of the Booking.com room this listing is mapped to. | [optional] |
| **room_ids** | **Array&lt;String&gt;** | Every room of the property whose gallery has the photo. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListBookingListingPhotos200ResponseDataPhotosInner.new(
  id: Wm8dY1cJt0s,
  url: null,
  width: null,
  height: null,
  quality: high,
  tag_ids: null,
  cover: null,
  rank: null,
  in_room_gallery: null,
  room_ids: null
)
```

