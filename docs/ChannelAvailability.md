# Repull::ChannelAvailability

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  |  |
| **currency** | **String** | The listing&#39;s currency. Booking.com prices are in the Booking.com property&#39;s currency. |  |
| **source** | **String** |  |  |
| **channel** | **String** |  |  |
| **hotel_id** | **String** | The Booking.com property id. |  |
| **room_id** | **String** | The Booking.com room id this listing is mapped to. |  |
| **days** | [**Array&lt;ChannelAvailabilityDay&gt;**](ChannelAvailabilityDay.md) |  |  |
| **coverage** | [**PropertyAvailabilityCoverage**](PropertyAvailabilityCoverage.md) |  |  |
| **channel_data** | **Hash&lt;String, Object&gt;** | Only with &#x60;include&#x3D;channel_data&#x60;: Booking.com&#39;s answer as it came (&#x60;booking&#x60;), field names unchanged. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ChannelAvailability.new(
  property_id: 12345,
  currency: EUR,
  source: null,
  channel: null,
  hotel_id: 12340002,
  room_id: 1234000201,
  days: null,
  coverage: null,
  channel_data: null
)
```

