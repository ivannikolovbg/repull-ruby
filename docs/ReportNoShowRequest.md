# Repull::ReportNoShowRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **waive_fees** | **Boolean** | Booking.com: waive the no-show fee for the guest. | [optional][default to false] |
| **rooms** | **Array&lt;String&gt;** | Booking.com: report only these rooms of a multi-room booking (Booking.com room reservation ids). Leave it out for the whole reservation. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReportNoShowRequest.new(
  waive_fees: null,
  rooms: [&quot;4312338472001&quot;]
)
```

