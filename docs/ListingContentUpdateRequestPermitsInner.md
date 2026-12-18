# Repull::ListingContentUpdateRequestPermitsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **number** | **String** |  |  |
| **regulatory_body** | **String** | Who issued it, as Airbnb names the regulatory body. Needed for Airbnb. | [optional] |
| **regulation_type** | **String** | Airbnb&#39;s regulation type, when the body has several. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestPermitsInner.new(
  number: 12345/AL,
  regulatory_body: lisbon,
  regulation_type: registration
)
```

