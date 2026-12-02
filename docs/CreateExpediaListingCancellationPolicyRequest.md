# Repull::CreateExpediaListingCancellationPolicyRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** |  |  |
| **window** | [**UpdateExpediaListingCancellationPolicyRequestWindow**](UpdateExpediaListingCancellationPolicyRequestWindow.md) |  |  |
| **penalty** | **String** |  | [optional] |
| **rate_plan_ids** | **Array&lt;String&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CreateExpediaListingCancellationPolicyRequest.new(
  name: null,
  window: null,
  penalty: null,
  rate_plan_ids: null
)
```

