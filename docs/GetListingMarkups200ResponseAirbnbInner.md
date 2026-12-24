# Repull::GetListingMarkups200ResponseAirbnbInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb_id** | **String** | Airbnb listing id. | [optional] |
| **markup_percent** | **Float** | Percent added to the listing&#39;s price on Airbnb. 35 &#x3D; +35%; negative &#x3D; below the listing&#39;s price. &#x60;null&#x60; &#x3D; none. | [optional] |
| **channel_currency** | **String** | The channel&#39;s currency — every price is read in it. &#x60;null&#x60; when not known (e.g. Vrbo). | [optional] |
| **fx** | [**GetListingMarkups200ResponseAirbnbInnerFx**](GetListingMarkups200ResponseAirbnbInnerFx.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingMarkups200ResponseAirbnbInner.new(
  airbnb_id: null,
  markup_percent: 35,
  channel_currency: EUR,
  fx: null
)
```

