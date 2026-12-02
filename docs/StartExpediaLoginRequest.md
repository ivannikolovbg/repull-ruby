# Repull::StartExpediaLoginRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** |  |  |
| **email** | **String** |  |  |
| **password** | **String** |  |  |
| **label** | **String** | Name for this login in the account list. Defaults to the email. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::StartExpediaLoginRequest.new(
  session_id: null,
  email: null,
  password: null,
  label: null
)
```

