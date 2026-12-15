# Repull::GetAirbnbProperty200ResponseAttributes

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in** | [**GetAirbnbProperty200ResponseAttributesCheckIn**](GetAirbnbProperty200ResponseAttributesCheckIn.md) |  | [optional] |
| **check_out** | [**GetAirbnbProperty200ResponseAttributesCheckOut**](GetAirbnbProperty200ResponseAttributesCheckOut.md) |  | [optional] |
| **instant_book** | [**GetAirbnbProperty200ResponseAttributesInstantBook**](GetAirbnbProperty200ResponseAttributesInstantBook.md) |  | [optional] |
| **cancellation** | [**GetAirbnbProperty200ResponseAttributesCancellation**](GetAirbnbProperty200ResponseAttributesCancellation.md) |  | [optional] |
| **house_rules** | [**GetAirbnbProperty200ResponseAttributesHouseRules**](GetAirbnbProperty200ResponseAttributesHouseRules.md) |  | [optional] |
| **location** | [**GetAirbnbProperty200ResponseAttributesLocation**](GetAirbnbProperty200ResponseAttributesLocation.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbProperty200ResponseAttributes.new(
  check_in: null,
  check_out: null,
  instant_book: null,
  cancellation: null,
  house_rules: null,
  location: null
)
```

