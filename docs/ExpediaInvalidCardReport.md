# Repull::ExpediaInvalidCardReport

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reason** | **String** | Why the card is invalid (Partner Central&#39;s reasons). |  |
| **message** | **String** | Optional: a note Expedia passes to the guest with the request for a new card. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaInvalidCardReport.new(
  reason: insufficient_funds,
  message: null
)
```

