# Repull::UpdateBookingListingPhoto200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**ListBookingListingPhotos200ResponseDataPhotosInner**](ListBookingListingPhotos200ResponseDataPhotosInner.md) |  | [optional] |
| **results** | [**UpdateBookingListingPhoto200ResponseResults**](UpdateBookingListingPhoto200ResponseResults.md) |  | [optional] |
| **errors** | **Array&lt;String&gt;** |  | [optional] |
| **booking** | [**GetBookingListingDetails200ResponseBooking**](GetBookingListingDetails200ResponseBooking.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateBookingListingPhoto200Response.new(
  data: null,
  results: null,
  errors: null,
  booking: null
)
```

