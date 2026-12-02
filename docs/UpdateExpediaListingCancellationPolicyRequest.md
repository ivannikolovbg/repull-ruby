# Repull::UpdateExpediaListingCancellationPolicyRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **policy_id** | **String** |  | [optional] |
| **name** | **String** |  | [optional] |
| **window** | [**UpdateExpediaListingCancellationPolicyRequestWindow**](UpdateExpediaListingCancellationPolicyRequestWindow.md) |  |  |
| **penalty** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingCancellationPolicyRequest.new(
  policy_id: null,
  name: null,
  window: null,
  penalty: null
)
```

