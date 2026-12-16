# Repull::UpdateAirbnbCheckoutGuideRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **requests_before_checkout** | **String** |  | [optional] |
| **lock_up** | [**UpdateAirbnbCheckoutGuideRequestLockUp**](UpdateAirbnbCheckoutGuideRequestLockUp.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbCheckoutGuideRequest.new(
  requests_before_checkout: null,
  lock_up: null
)
```

