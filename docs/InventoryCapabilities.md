# Repull::InventoryCapabilities

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **provider** | **String** |  | [optional] |
| **unit_blocks** | **Boolean** | &#x60;POST /v1/unit-blocks&#x60; with &#x60;type&#x60; &#x60;blocked&#x60; or &#x60;out_of_service&#x60;, and &#x60;DELETE /v1/unit-blocks/{id}&#x60;. | [optional] |
| **unit_block_holds** | **Boolean** | &#x60;type: \&quot;hold\&quot;&#x60; — units kept for a named guest for &#x60;holdHours&#x60;. | [optional] |
| **group_holds** | **Boolean** | &#x60;POST /v1/group-holds&#x60;, &#x60;DELETE /v1/group-holds/{id}&#x60;. | [optional] |
| **notes** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::InventoryCapabilities.new(
  provider: cloudbeds,
  unit_blocks: null,
  unit_block_holds: null,
  group_holds: null,
  notes: null
)
```

