# Repull::VrboCalendarJobQueuedData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **job_id** | **String** |  | [optional] |
| **status** | **String** |  | [optional] |
| **nights** | **Integer** | Nights queued for Vrbo. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::VrboCalendarJobQueuedData.new(
  job_id: null,
  status: queued,
  nights: null
)
```

