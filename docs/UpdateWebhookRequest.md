# Repull::UpdateWebhookRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **url** | **String** |  | [optional] |
| **description** | **String** |  | [optional] |
| **workspace_ids** | **Array&lt;String&gt;** | Only receive events from these workspaces (omit to leave unchanged). Ids are the strings &#x60;GET /v1/workspaces&#x60; returns; your own workspace is your own workspace id (the dashboard shows it; an unknown id is answered with every valid one in &#x60;valid_values&#x60;). Send &#x60;null&#x60; to go back to receiving every workspace&#39;s events (your own and every sub-workspace&#39;s). Each id must be your own workspace or one of its sub-workspaces, otherwise &#x60;422 invalid_params&#x60; with &#x60;field: workspaceIds&#x60;; a deactivated sub-workspace is accepted and sends nothing until it is reactivated. Applies to account-level events too. Test events and pings are always sent. Set it with your own workspace&#39;s key, not with &#x60;X-Workspace-Id&#x60;. | [optional] |
| **events** | [**Array&lt;WebhookEventType&gt;**](WebhookEventType.md) |  | [optional] |
| **status** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateWebhookRequest.new(
  url: null,
  description: null,
  workspace_ids: [&quot;2042&quot;],
  events: null,
  status: null
)
```

