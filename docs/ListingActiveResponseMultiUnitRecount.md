# Repull::ListingActiveResponseMultiUnitRecount

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **from** | **Date** |  | [optional] |
| **to** | **Date** |  | [optional] |
| **nights** | **Integer** | Nights recounted. | [optional] |
| **changed_nights** | **Integer** | Nights whose units changed. | [optional] |
| **pushed** | **Boolean** | Every channel accepted the push. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingActiveResponseMultiUnitRecount.new(
  from: null,
  to: null,
  nights: null,
  changed_nights: null,
  pushed: null
)
```

