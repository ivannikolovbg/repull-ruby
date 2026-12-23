# Repull::GetExpediaListingPricing200ResponseDaysInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **date** | **Date** |  | [optional] |
| **price** | **Float** | The price Expedia sells this unit&#39;s night at, as the Expedia push sends it: the listing&#39;s Expedia price when set, else its base price plus the property&#39;s Expedia markup (a 177 base with an 18% markup is 208.86). | [optional] |
| **base_price** | **Float** | The calendar&#39;s nightly base price, before the Expedia markup. | [optional] |
| **min_nights** | **Integer** |  | [optional] |
| **max_nights** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaListingPricing200ResponseDaysInner.new(
  date: null,
  price: null,
  base_price: null,
  min_nights: null,
  max_nights: null
)
```

