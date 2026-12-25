# Repull::AirbnbSeamlessEntryUpdateRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **enabled** | **Boolean** | &#x60;true&#x60;: send the lock setup to Airbnb (and read it back). &#x60;false&#x60;: remove it on Airbnb. | [optional] |
| **backup_entry_instruction** | **String** | How the guest gets in when the smart lock does not work. An empty string or &#x60;null&#x60; clears the listing&#39;s own instruction (the workspace default, if any, is used). When Seamless Entry is on, the new instruction is sent to Airbnb right after. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbSeamlessEntryUpdateRequest.new(
  enabled: null,
  backup_entry_instruction: null
)
```

