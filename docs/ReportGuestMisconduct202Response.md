# Repull::ReportGuestMisconduct202Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** |  | [optional] |
| **job_id** | **String** |  | [optional] |
| **poll** | **String** |  | [optional] |
| **message** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReportGuestMisconduct202Response.new(
  status: null,
  job_id: null,
  poll: /v1/channels/expedia/jobs/9c2f…,
  message: null
)
```

