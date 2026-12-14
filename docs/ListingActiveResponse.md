# Repull::ListingActiveResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The listing id (id fields are serialized as strings to preserve precision). | [optional] |
| **active** | **Boolean** | The resulting active state after the toggle. | [optional] |
| **unit_count** | **Integer** | Only with &#x60;unitCount&#x60; in the request: the units the listing now sells. | [optional] |
| **kind** | **String** | Only with &#x60;unitCount&#x60;: the listing is now a multi-unit listing. | [optional] |
| **multi_unit** | [**ListingActiveResponseMultiUnit**](ListingActiveResponseMultiUnit.md) |  | [optional] |
| **booking_properties** | [**Array&lt;BookingPropertyOpenResult&gt;**](BookingPropertyOpenResult.md) | Only when activating: what happened to the Booking.com properties this listing is mapped to. Activating a listing opens its Booking.com property if Booking.com still has it in a build stage. Empty when the listing has no Booking.com property. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingActiveResponse.new(
  id: null,
  active: null,
  unit_count: null,
  kind: null,
  multi_unit: null,
  booking_properties: null
)
```

