# Repull::CreateSandbox200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **workspace_id** | **String** | Send it as &#x60;X-Workspace-Id&#x60; with your own API key to read the sandbox. | [optional] |
| **name** | **String** |  | [optional] |
| **is_demo** | **Boolean** | Always true. Every write to the sandbox is refused with &#x60;403 sandbox_read_only&#x60;. | [optional] |
| **created_at** | **Time** |  | [optional] |
| **counts** | [**GetSandbox200ResponseDataCounts**](GetSandbox200ResponseDataCounts.md) |  | [optional] |
| **usage** | **String** | How to call the sandbox, in one sentence. | [optional] |
| **created** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CreateSandbox200ResponseData.new(
  workspace_id: 87655,
  name: Acme Rentals (demo sandbox),
  is_demo: null,
  created_at: null,
  counts: null,
  usage: null,
  created: null
)
```

