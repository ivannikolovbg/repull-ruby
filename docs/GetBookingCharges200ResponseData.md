# Repull::GetBookingCharges200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | The Booking.com property id. |  |
| **currency** | **String** | ISO 4217 currency of the property on Booking.com, in which every fixed &#x60;amount.value&#x60; is charged. Null when Booking.com has not reported the property&#39;s currency to Repull yet. |  |
| **property_charges** | [**Array&lt;GetBookingCharges200ResponseDataPropertyChargesInner&gt;**](GetBookingCharges200ResponseDataPropertyChargesInner.md) | Property-level charges. |  |
| **room_charges** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | Room-level charges, each with Booking.com&#39;s room id. Usually empty. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingCharges200ResponseData.new(
  property_id: null,
  currency: EUR,
  property_charges: null,
  room_charges: null
)
```

