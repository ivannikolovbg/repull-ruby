# Repull::UpdateExpediaListingPricingRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **dates** | **Array&lt;Date&gt;** |  |  |
| **price** | **Float** | Nightly base price. Expedia is sent it plus the property&#39;s Expedia markup. | [optional] |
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

