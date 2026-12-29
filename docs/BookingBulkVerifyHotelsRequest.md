# Repull::BookingBulkVerifyHotelsRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **hotel_ids** | **Array&lt;String&gt;** | Booking.com Hotel IDs (6 or more digits), up to 25 per call. Duplicates are claimed once. |  |

## Example

```ruby
require 'repull'

instance = Repull::BookingBulkVerifyHotelsRequest.new(
  hotel_ids: [&quot;1234567&quot;,&quot;7654321&quot;]
)
```

