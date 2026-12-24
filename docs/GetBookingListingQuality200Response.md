# Repull::GetBookingListingQuality200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**GetBookingListingQuality200ResponseData**](GetBookingListingQuality200ResponseData.md) |  | [optional] |
| **booking** | [**GetBookingListingDetails200ResponseBooking**](GetBookingListingDetails200ResponseBooking.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingQuality200Response.new(
  data: null,
  booking: null,
  import_notice: null
)
```

