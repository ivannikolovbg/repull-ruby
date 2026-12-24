# Repull::DeleteBookingListingPhotos200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**DeleteBookingListingPhotos200ResponseData**](DeleteBookingListingPhotos200ResponseData.md) |  | [optional] |
| **deleted** | **Boolean** | &#x60;true&#x60; when every photo named was deleted. | [optional] |
| **errors** | **Array&lt;String&gt;** |  | [optional] |
| **booking** | [**GetBookingListingDetails200ResponseBooking**](GetBookingListingDetails200ResponseBooking.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::DeleteBookingListingPhotos200Response.new(
  data: null,
  deleted: null,
  errors: null,
  booking: null
)
```

