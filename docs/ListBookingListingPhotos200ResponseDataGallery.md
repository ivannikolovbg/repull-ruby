# Repull::ListBookingListingPhotos200ResponseDataGallery

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **order** | **Array&lt;String&gt;** | Photo ids in the order guests see them, main photo first. | [optional] |
| **cover_photo_id** | **String** |  | [optional] |
| **smart_ordering** | **Boolean** | Whether Booking.com orders the photos itself. While it is on, a manual order is not shown; &#x60;PUT …/photos/order&#x60; turns it off. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListBookingListingPhotos200ResponseDataGallery.new(
  order: null,
  cover_photo_id: null,
  smart_ordering: null
)
```

