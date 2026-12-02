# Repull::ExpediaCreatePropertyRequestPropertyAllOfAddress

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **line1** | **String** |  |  |
| **city** | **String** |  |  |
| **province** | **String** | State or province code, e.g. &#x60;BC&#x60;. | [optional] |
| **postal_code** | **String** |  | [optional] |
| **country** | **String** | ISO 3166-1 alpha-2, e.g. &#x60;CA&#x60;. |  |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaCreatePropertyRequestPropertyAllOfAddress.new(
  line1: null,
  city: null,
  province: null,
  postal_code: null,
  country: null
)
```

