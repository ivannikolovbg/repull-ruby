# Repull::ConnectionAction

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **required** | **Boolean** | Whether a host action is pending. |  |
| **reason** | **String** | Machine-readable reason, stable for programmatic handling: &#x60;needs_permissions&#x60;, &#x60;needs_mapping&#x60;, &#x60;reauth_required&#x60;, &#x60;reconnecting&#x60;, &#x60;reconnect_required&#x60;, &#x60;sign_in_required&#x60;, &#x60;import_incomplete&#x60;. | [optional] |
| **message** | **String** | Host-facing one-liner describing what to do. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ConnectionAction.new(
  required: null,
  reason: needs_permissions,
  message: null
)
```

