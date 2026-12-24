# Repull::ListBookingListingPhotos200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**ListBookingListingPhotos200ResponseData**](ListBookingListingPhotos200ResponseData.md) |  | [optional] |
| **booking** | [**GetBookingListingDetails200ResponseBooking**](GetBookingListingDetails200ResponseBooking.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListBookingListingPhotos200Response.new(
  data: null,
  booking: null,
  import_notice: null
)
```

