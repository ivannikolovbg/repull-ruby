# Repull::UpdateBookingListingRooms200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;GetBookingListingRooms200ResponseDataInner&gt;**](GetBookingListingRooms200ResponseDataInner.md) |  | [optional] |
| **changed** | **Boolean** |  | [optional] |
| **previous** | [**Array&lt;GetBookingListingRooms200ResponseDataInner&gt;**](GetBookingListingRooms200ResponseDataInner.md) |  | [optional] |
| **stored_on_listing_id** | **String** |  | [optional] |
| **booking** | [**GetBookingListingDetails200ResponseBooking**](GetBookingListingDetails200ResponseBooking.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateBookingListingRooms200Response.new(
  data: null,
  changed: null,
  previous: null,
  stored_on_listing_id: null,
  booking: null
)
```

