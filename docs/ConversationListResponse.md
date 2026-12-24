# Repull::ConversationListResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;Conversation&gt;**](Conversation.md) |  | [optional] |
| **pagination** | [**Pagination**](Pagination.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ConversationListResponse.new(
  data: null,
  pagination: null,
  import_notice: null
)
```

