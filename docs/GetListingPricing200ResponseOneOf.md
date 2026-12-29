# Repull::GetListingPricing200ResponseOneOf

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **type** | **String** |  |  |
| **pricing_model** | **String** | From the listing&#39;s Airbnb pricing model: &#x60;STANDARD&#x60; → standard, &#x60;LOS_RECORD&#x60; → los. |  |
| **account** | **String** |  |  |
| **applied** | **Integer** | PUT only: how many timeline entries were sent to Airbnb. | [optional] |
| **verified** | **Boolean** | PUT only: whether the timeline in &#x60;data&#x60; was read back from Airbnb after the write. | [optional] |
| **data** | **Hash&lt;String, Object&gt;** | Airbnb&#39;s timeline of the listing, as Airbnb returns it (keys camelCased). &#x60;null&#x60; on a PUT whose read-back failed. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetListingPricing200ResponseOneOf.new(
  listing_id: 98765,
  type: null,
  pricing_model: null,
  account: airbnb:11122233,
  applied: null,
  verified: null,
  data: null
)
```

