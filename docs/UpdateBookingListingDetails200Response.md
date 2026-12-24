# Repull::UpdateBookingListingDetails200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**GetBookingListingDetails200ResponseData**](GetBookingListingDetails200ResponseData.md) |  | [optional] |
| **changed** | **Array&lt;String&gt;** |  | [optional] |
| **errors** | **Hash&lt;String, String&gt;** |  | [optional] |
| **previous** | [**GetBookingListingDetails200ResponseData**](GetBookingListingDetails200ResponseData.md) |  | [optional] |
| **stored_on_listing_id** | **String** |  | [optional] |
| **booking** | [**GetBookingListingDetails200ResponseBooking**](GetBookingListingDetails200ResponseBooking.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateBookingListingDetails200Response.new(
  data: null,
  changed: null,
  errors: null,
  previous: null,
  stored_on_listing_id: null,
  booking: null
)
```

