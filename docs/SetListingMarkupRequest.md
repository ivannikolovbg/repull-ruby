# Repull::SetListingMarkupRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  |  |
| **markup_percent** | **Float** | 15 &#x3D; +15%; -2 &#x3D; 2% below the listing&#39;s price. Above -100 and below 100. &#x60;null&#x60; removes the markup. Required unless &#x60;fx&#x60; is sent. | [optional] |
| **fx** | [**SetListingMarkupRequestFx**](SetListingMarkupRequestFx.md) |  | [optional] |
| **hotel_id** | **String** | Booking.com property — required when the listing is on more than one. | [optional] |
| **account_id** | **String** | Ignored. The Vrbo markup is per listing, so there is no account to name; accepted so existing calls keep working. | [optional] |
| **property_id** | **String** | The Expedia property whose markup to set (or the property on another channel whose markup belongs to a property, other than Booking.com) — required when the listing is on more than one (refused otherwise with &#x60;409&#x60; listing the candidates). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SetListingMarkupRequest.new(
  channel: null,
  markup_percent: null,
  fx: null,
  hotel_id: null,
  account_id: null,
  property_id: null
)
```

