# Repull::UpdateExpediaListingConnectivityRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **rate_auto_renewal** | **Boolean** | &#x60;false&#x60;: Expedia stops extending the rates and availability by itself. &#x60;true&#x60;: it extends them again. |  |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingConnectivityRequest.new(
  rate_auto_renewal: null
)
```

