# Repull::BookingContentFacility

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **facility_id** | **String** | Booking.com facility id, e.g. &#x60;109&#x60; (Air conditioning). Property facilities only. | [optional] |
| **room_facility_id** | **String** | Booking.com room facility id. Room facilities only (&#x60;room_id&#x60; sent). | [optional] |
| **state** | **String** | &#x60;PRESENT&#x60; when the property has it. Extranet-connected properties list only facilities that are present. | [optional] |
| **name** | **String** | English name, as Booking.com shows it. Extranet-connected properties only. | [optional] |
| **category** | **String** | Booking.com facility group, e.g. &#x60;Safety &amp; security&#x60;. Extranet-connected properties only. | [optional] |
| **instances** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | Booking.com&#39;s per-instance details, when it sends them. Official connection only. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingContentFacility.new(
  facility_id: null,
  room_facility_id: null,
  state: null,
  name: null,
  category: null,
  instances: null
)
```

