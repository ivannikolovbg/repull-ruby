# Repull::GetListingQuality200ResponseChannelsBooking

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** | &#x60;ok&#x60;: the rest of the entry is the channel&#39;s answer. &#x60;pending&#x60;: the channel&#39;s read is still running (&#x60;jobId&#x60;, &#x60;poll&#x60;). &#x60;unavailable&#x60;: the channel could not be read; &#x60;error&#x60; says why. |  |
| **data** | [**GetBookingListingQuality200ResponseData**](GetBookingListingQuality200ResponseData.md) |  | [optional] |
| **booking** | **Hash&lt;String, Object&gt;** | The Booking.com property and room it was read for. | [optional] |
| **http_status** | **Integer** | &#x60;unavailable&#x60; only: the status the channel&#39;s own route answered with. | [optional] |
| **error** | [**GetListingQuality200ResponseChannelsAirbnbError**](GetListingQuality200ResponseChannelsAirbnbError.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingQuality200ResponseChannelsBooking.new(
  status: null,
  data: null,
  booking: null,
  http_status: 422,
  error: null
)
```

