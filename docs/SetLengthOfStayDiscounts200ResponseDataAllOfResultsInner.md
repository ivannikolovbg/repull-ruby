# Repull::SetLengthOfStayDiscounts200ResponseDataAllOfResultsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  | [optional] |
| **status** | **String** | &#x60;accepted&#x60;: the channel has the tiers (Airbnb is read back to confirm). &#x60;failed&#x60;: see &#x60;error&#x60;; the other channels are not undone. | [optional] |
| **discounts** | [**Array&lt;GetLengthOfStayDiscounts200ResponseDataDiscountsInner&gt;**](GetLengthOfStayDiscounts200ResponseDataDiscountsInner.md) | The tiers this channel has after the write. | [optional] |
| **promotions** | [**Array&lt;SetLengthOfStayDiscounts200ResponseDataAllOfResultsInnerPromotionsInner&gt;**](SetLengthOfStayDiscounts200ResponseDataAllOfResultsInnerPromotionsInner.md) | Booking.com: one promotion per tier on the listing&#39;s room. They appear in &#x60;GET /v1/listings/{id}/promotions&#x60; with a &#x60;managedKey&#x60; and can only be changed here. | [optional] |
| **channel_listing_ids** | **Array&lt;String&gt;** |  | [optional] |
| **error** | [**SetLengthOfStayDiscounts200ResponseDataAllOfResultsInnerError**](SetLengthOfStayDiscounts200ResponseDataAllOfResultsInnerError.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SetLengthOfStayDiscounts200ResponseDataAllOfResultsInner.new(
  channel: null,
  status: null,
  discounts: null,
  promotions: null,
  channel_listing_ids: null,
  error: null
)
```

