# Repull::GetBookingListingRooms200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;GetBookingListingRooms200ResponseDataInner&gt;**](GetBookingListingRooms200ResponseDataInner.md) |  | [optional] |
| **booking** | [**GetBookingListingDetails200ResponseBooking**](GetBookingListingDetails200ResponseBooking.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingRooms200Response.new(
  data: null,
  booking: null,
  import_notice: null
)
```

