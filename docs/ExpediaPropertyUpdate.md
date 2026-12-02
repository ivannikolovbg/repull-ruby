# Repull::ExpediaPropertyUpdate

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in_out** | [**ExpediaPropertyUpdateCheckInOut**](ExpediaPropertyUpdateCheckInOut.md) |  | [optional] |
| **payment_methods** | [**ExpediaPropertyUpdatePaymentMethods**](ExpediaPropertyUpdatePaymentMethods.md) |  | [optional] |
| **parking** | [**ExpediaPropertyUpdateParking**](ExpediaPropertyUpdateParking.md) |  | [optional] |
| **cancellation_policy** | [**ExpediaPropertyUpdateCancellationPolicy**](ExpediaPropertyUpdateCancellationPolicy.md) |  | [optional] |
| **regulatory** | [**Array&lt;ExpediaPropertyUpdateRegulatoryInner&gt;**](ExpediaPropertyUpdateRegulatoryInner.md) | Local registration and licence fields, as Partner Central names them for the property&#39;s jurisdiction (e.g. &#x60;registration_number.VACATION_RENTAL.REGISTRATION_NUMBER.ROOM_ID\#{roomTypeId}&#x60;). &#x60;{roomTypeId}&#x60; is replaced per room type. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaPropertyUpdate.new(
  check_in_out: null,
  payment_methods: null,
  parking: null,
  cancellation_policy: null,
  regulatory: null
)
```

