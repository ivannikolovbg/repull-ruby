# Repull::GetBookingCharges200ResponseDataPropertyChargesInnerChargeKey

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** | Booking.com&#39;s charge type, e.g. &#x60;CLEANINGFEE&#x60;, &#x60;VAT&#x60;, &#x60;CITYTAX&#x60;, &#x60;PETFEE&#x60;, &#x60;RESORTFEE&#x60;. |  |
| **guest_origin** | **String** |  | [optional] |
| **travel_purpose** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingCharges200ResponseDataPropertyChargesInnerChargeKey.new(
  type: CLEANINGFEE,
  guest_origin: ANY,
  travel_purpose: ANY
)
```

