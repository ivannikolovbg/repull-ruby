# Repull::SetLengthOfStayDiscounts200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **Integer** |  | [optional] |
| **discounts** | [**Array&lt;GetLengthOfStayDiscounts200ResponseDataDiscountsInner&gt;**](GetLengthOfStayDiscounts200ResponseDataDiscountsInner.md) |  | [optional] |
| **managed** | **Boolean** | False while the listing never set tiers: its weekly and monthly discounts are shown as the 7- and 28-night tiers. | [optional] |
| **channels** | [**Array&lt;GetLengthOfStayDiscounts200ResponseDataChannelsInner&gt;**](GetLengthOfStayDiscounts200ResponseDataChannelsInner.md) |  | [optional] |
| **results** | [**Array&lt;SetLengthOfStayDiscounts200ResponseDataAllOfResultsInner&gt;**](SetLengthOfStayDiscounts200ResponseDataAllOfResultsInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SetLengthOfStayDiscounts200ResponseData.new(
  listing_id: 30084,
  discounts: null,
  managed: null,
  channels: null,
  results: null
)
```

