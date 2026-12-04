# Repull::ReplyToReview201Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  | [optional] |
| **platform** | **String** |  | [optional] |
| **pms** | **String** | The PMS the reply went through, when the review came from one. | [optional] |
| **response** | **String** |  | [optional] |
| **job_id** | **String** | Expedia: the Partner Central job posting the reply. | [optional] |
| **status** | **String** | Expedia: &#x60;queued&#x60; — the reply is being posted through Partner Central. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReplyToReview201Response.new(
  id: null,
  platform: null,
  pms: null,
  response: null,
  job_id: null,
  status: null
)
```

