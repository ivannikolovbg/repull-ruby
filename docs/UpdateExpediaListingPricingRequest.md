# Repull::UpdateExpediaListingPricingRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **dates** | **Array&lt;Date&gt;** |  |  |
| **price** | **Float** | Nightly base price. | [optional] |
| **min_nights** | **Integer** |  | [optional] |
| **max_nights** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingPricingRequest.new(
  dates: null,
  price: null,
  min_nights: null,
  max_nights: null
)
```

