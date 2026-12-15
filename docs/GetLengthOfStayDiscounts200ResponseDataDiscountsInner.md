# Repull::GetLengthOfStayDiscounts200ResponseDataDiscountsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **min_nights** | **Integer** | Stays of this many nights or more get the discount. |  |
| **percent** | **Integer** | Percent off the nightly price. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetLengthOfStayDiscounts200ResponseDataDiscountsInner.new(
  min_nights: 7,
  percent: 10
)
```

