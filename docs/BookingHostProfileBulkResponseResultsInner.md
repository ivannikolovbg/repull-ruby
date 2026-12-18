# Repull::BookingHostProfileBulkResponseResultsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **hotel_id** | **String** | Booking.com hotel id; null only for a named listing that maps to no property. | [optional] |
| **listing_id** | **String** | Only for a named listing that could not be resolved. | [optional] |
| **status** | **String** |  | [optional] |
| **changed** | **Array&lt;String&gt;** | What was written to this property (empty when it already matched). | [optional] |
| **errors** | [**Array&lt;BookingHostProfileBulkResponseResultsInnerErrorsInner&gt;**](BookingHostProfileBulkResponseResultsInnerErrorsInner.md) | When &#x60;failed&#x60;: each part Booking.com (or Repull) refused. | [optional] |
| **reason** | [**BookingHostProfileBulkResponseResultsInnerReason**](BookingHostProfileBulkResponseResultsInnerReason.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingHostProfileBulkResponseResultsInner.new(
  hotel_id: null,
  listing_id: null,
  status: null,
  changed: null,
  errors: null,
  reason: null
)
```

