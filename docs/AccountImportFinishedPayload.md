# Repull::AccountImportFinishedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **import_id** | **String** |  | [optional] |
| **trigger** | **String** |  | [optional] |
| **status** | **String** |  | [optional] |
| **outcome** | **String** |  | [optional] |
| **started_at** | **Time** |  | [optional] |
| **completed_at** | **Time** |  | [optional] |
| **stages** | [**Array&lt;AccountImportStage&gt;**](AccountImportStage.md) |  | [optional] |
| **counts** | [**AccountImportCounts**](AccountImportCounts.md) |  | [optional] |
| **reason** | **String** | &#x60;account.import.failed&#x60;: why it stopped. &#x60;account.import.completed&#x60; with &#x60;outcome: partial&#x60;: why it is not complete (&#x60;units_failed&#x60;, &#x60;needs_mapping&#x60;, &#x60;unplaced_reservations&#x60;). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AccountImportFinishedPayload.new(
  import_id: null,
  trigger: null,
  status: null,
  outcome: null,
  started_at: null,
  completed_at: null,
  stages: null,
  counts: null,
  reason: null
)
```

