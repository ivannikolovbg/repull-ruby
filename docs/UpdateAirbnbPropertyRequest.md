# Repull::UpdateAirbnbPropertyRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** |  | [optional] |
| **check_in** | [**GetAirbnbProperty200ResponseAttributesCheckIn**](GetAirbnbProperty200ResponseAttributesCheckIn.md) |  | [optional] |
| **check_out** | [**UpdateAirbnbPropertyRequestCheckOut**](UpdateAirbnbPropertyRequestCheckOut.md) |  | [optional] |
| **instant_book** | [**UpdateAirbnbPropertyRequestInstantBook**](UpdateAirbnbPropertyRequestInstantBook.md) |  | [optional] |
| **cancellation** | [**UpdateAirbnbPropertyRequestCancellation**](UpdateAirbnbPropertyRequestCancellation.md) |  | [optional] |
| **house_rules** | [**UpdateAirbnbPropertyRequestHouseRules**](UpdateAirbnbPropertyRequestHouseRules.md) |  | [optional] |
| **location** | [**UpdateAirbnbPropertyRequestLocation**](UpdateAirbnbPropertyRequestLocation.md) |  | [optional] |
| **descriptions** | [**UpdateAirbnbPropertyRequestDescriptions**](UpdateAirbnbPropertyRequestDescriptions.md) |  | [optional] |
| **spaces** | [**Array&lt;UpdateAirbnbPropertyRequestSpacesInner&gt;**](UpdateAirbnbPropertyRequestSpacesInner.md) | The whole list of shared spaces as it should be afterwards. Keep a space by sending its &#x60;spaceId&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbPropertyRequest.new(
  name: null,
  check_in: null,
  check_out: null,
  instant_book: null,
  cancellation: null,
  house_rules: null,
  location: null,
  descriptions: null,
  spaces: null
)
```

