# Repull::GetListingMarkups200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id. | [optional] |
| **currency** | **String** | The listing&#39;s currency — what its calendar prices are in. | [optional] |
| **airbnb** | [**Array&lt;GetListingMarkups200ResponseAirbnbInner&gt;**](GetListingMarkups200ResponseAirbnbInner.md) |  | [optional] |
| **booking** | [**Array&lt;GetListingMarkups200ResponseBookingInner&gt;**](GetListingMarkups200ResponseBookingInner.md) |  | [optional] |
| **vrbo** | [**Array&lt;GetListingMarkups200ResponseVrboInner&gt;**](GetListingMarkups200ResponseVrboInner.md) |  | [optional] |
| **expedia** | [**Array&lt;GetListingMarkups200ResponseExpediaInner&gt;**](GetListingMarkups200ResponseExpediaInner.md) | Expedia markups (Beta) — one per Expedia property, shared by every listing priced through it (like Booking.com). | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingMarkups200Response.new(
  id: null,
  currency: USD,
  airbnb: null,
  booking: null,
  vrbo: null,
  expedia: null,
  import_notice: null
)
```

