# Repull::SetLengthOfStayDiscountsRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **discounts** | [**Array&lt;GetLengthOfStayDiscounts200ResponseDataDiscountsInner&gt;**](GetLengthOfStayDiscounts200ResponseDataDiscountsInner.md) | At most 10 tiers, each &#x60;minNights&#x60; once. A longer stay can&#39;t get a smaller percent. |  |
| **channels** | **Array&lt;String&gt;** | Default: every channel the listing is connected to. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SetLengthOfStayDiscountsRequest.new(
  discounts: null,
  channels: null
)
```

