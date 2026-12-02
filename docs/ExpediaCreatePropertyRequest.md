# Repull::ExpediaCreatePropertyRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **connection_id** | **String** | The Expedia connection to create it under. Optional when the workspace has one. | [optional] |
| **property** | [**ExpediaCreatePropertyRequestProperty**](ExpediaCreatePropertyRequestProperty.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaCreatePropertyRequest.new(
  connection_id: expedia:12,
  property: null
)
```

