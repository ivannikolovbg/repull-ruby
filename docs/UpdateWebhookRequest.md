# Repull::UpdateWebhookRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **url** | **String** |  | [optional] |
| **description** | **String** |  | [optional] |
| **workspace_scope** | **String** | Which workspaces&#39; events this endpoint receives (omit to leave unchanged). &#x60;all&#x60;: every workspace — your own and every sub-workspace&#39;s; clears &#x60;workspaceIds&#x60;. &#x60;attached&#x60;: only the workspaces in &#x60;workspaceIds&#x60; (sent alone, it keeps the current list, or starts with none when the endpoint was &#x60;all&#x60;). An &#x60;attached&#x60; endpoint with no workspaces receives nothing; detaching the last one keeps it &#x60;attached&#x60;. Omit it and it is implied from &#x60;workspaceIds&#x60;: a list means &#x60;attached&#x60;, &#x60;null&#x60; means &#x60;all&#x60;. &#x60;all&#x60; with a &#x60;workspaceIds&#x60; list (or &#x60;attached&#x60; with &#x60;null&#x60;) is refused with &#x60;422 workspace_scope_conflict&#x60;. | [optional] |
| **workspace_ids** | **Array&lt;String&gt;** | The workspaces this endpoint receives events from when &#x60;workspaceScope&#x60; is &#x60;attached&#x60; (omit to leave unchanged). Ids are the strings &#x60;GET /v1/workspaces&#x60; returns; your own workspace is your own workspace id (the dashboard shows it; an unknown id is answered with every valid one in &#x60;valid_values&#x60;). A list without &#x60;workspaceScope&#x60; makes the endpoint &#x60;attached&#x60;; &#x60;null&#x60; makes it &#x60;all&#x60; (every workspace&#39;s events). &#x60;[]&#x60; on an &#x60;attached&#x60; endpoint detaches every workspace: it stays &#x60;attached&#x60; and receives nothing; on an &#x60;all&#x60; endpoint &#x60;[]&#x60; is refused. Each id must be your own workspace or one of its sub-workspaces, otherwise &#x60;422 invalid_params&#x60; with &#x60;field: workspaceIds&#x60;; a deactivated sub-workspace is accepted and sends nothing until it is reactivated. Applies to account-level events, test events and replays too; pings are always sent. Set it with your own workspace&#39;s key, not with &#x60;X-Workspace-Id&#x60;. | [optional] |
| **events** | [**Array&lt;WebhookEventType&gt;**](WebhookEventType.md) |  | [optional] |
| **status** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateWebhookRequest.new(
  url: null,
  description: null,
  workspace_scope: attached,
  workspace_ids: [&quot;2042&quot;],
  events: null,
  status: null
)
```

