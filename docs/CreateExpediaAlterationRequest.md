# Repull::CreateExpediaAlterationRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **confirmation_code** | **String** |  |  |
| **check_in** | **Date** |  |  |
| **check_out** | **Date** |  | [optional] |
| **reason** | **String** |  | [optional] |
| **preview** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CreateExpediaAlterationRequest.new(
  confirmation_code: null,
  check_in: null,
  check_out: null,
  reason: null,
  preview: null
)
```

