# Repull::AirbnbSeamlessEntryLock

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **brand** | **String** | The lock brand (&#x60;Other&#x60; when unknown). |  |
| **model** | **String** |  |  |
| **name** | **String** |  |  |
| **unlock_instruction** | **String** | How the guest unlocks it with their code. |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbSeamlessEntryLock.new(
  brand: Schlage,
  model: Schlage Encode Smart WiFi Deadbolt,
  name: Front door,
  unlock_instruction: Press the Schlage button, then enter your code.
)
```

