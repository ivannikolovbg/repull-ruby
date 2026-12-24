# Repull::ListBookingListingPhotos200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **photos** | [**Array&lt;ListBookingListingPhotos200ResponseDataPhotosInner&gt;**](ListBookingListingPhotos200ResponseDataPhotosInner.md) |  | [optional] |
| **gallery** | [**ListBookingListingPhotos200ResponseDataGallery**](ListBookingListingPhotos200ResponseDataGallery.md) |  | [optional] |
| **room_gallery** | [**ListBookingListingPhotos200ResponseDataRoomGallery**](ListBookingListingPhotos200ResponseDataRoomGallery.md) |  | [optional] |
| **tags** | [**Array&lt;ListBookingListingPhotos200ResponseDataTagsInner&gt;**](ListBookingListingPhotos200ResponseDataTagsInner.md) | Booking.com&#39;s photo tags — the ids &#x60;tag_ids&#x60; takes. | [optional] |
| **truncated** | **Boolean** | Present only when Repull could not read every page of the photo list; &#x60;truncatedReason&#x60; says why. | [optional] |
| **truncated_reason** | **String** |  | [optional] |
| **unavailable** | [**Array&lt;ListBookingListingPhotos200ResponseDataUnavailableInner&gt;**](ListBookingListingPhotos200ResponseDataUnavailableInner.md) | Present only when Booking.com did not answer for part of the read: that part is null and &#x60;reason&#x60; is Booking.com&#39;s. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListBookingListingPhotos200ResponseData.new(
  photos: null,
  gallery: null,
  room_gallery: null,
  tags: null,
  truncated: null,
  truncated_reason: null,
  unavailable: null
)
```

