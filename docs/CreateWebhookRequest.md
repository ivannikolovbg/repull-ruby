# Repull::CreateWebhookRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **url** | **String** |  |  |
| **events** | [**Array&lt;WebhookEventType&gt;**](WebhookEventType.md) |  |  |
| **description** | **String** |  | [optional] |
| **workspace_scope** | **String** | Which workspaces&#39; events this endpoint receives. &#x60;all&#x60; (the default): every workspace — your own and every sub-workspace&#39;s. &#x60;attached&#x60;: only the workspaces in &#x60;workspaceIds&#x60;; an empty list (or no list) is allowed and the endpoint then receives nothing until you attach one — e.g. a production endpoint that must never get staging&#39;s events. Omit it and it is implied: a &#x60;workspaceIds&#x60; list means &#x60;attached&#x60;, &#x60;null&#x60; or no list means &#x60;all&#x60;. &#x60;all&#x60; together with a &#x60;workspaceIds&#x60; list (or &#x60;attached&#x60; with &#x60;null&#x60;) is refused with &#x60;422 workspace_scope_conflict&#x60;. | [optional] |
| **workspace_ids** | **Array&lt;String&gt;** | The workspaces this endpoint receives events from when &#x60;workspaceScope&#x60; is &#x60;attached&#x60;. Ids are the strings &#x60;GET /v1/workspaces&#x60; returns; your own workspace is your own workspace id (the dashboard shows it; an unknown id is answered with every valid one in &#x60;valid_values&#x60;). A list without &#x60;workspaceScope&#x60; means &#x60;attached&#x60;; omit it or send &#x60;null&#x60; to receive every workspace&#39;s events. An empty list is accepted only with &#x60;\&quot;workspaceScope\&quot;: \&quot;attached\&quot;&#x60; (the endpoint receives nothing until you attach a workspace). Each id must be your own workspace or one of its sub-workspaces, otherwise &#x60;422 invalid_params&#x60; with &#x60;field: workspaceIds&#x60;; a deactivated sub-workspace is accepted and sends nothing until it is reactivated. Applies to account-level events, test events and replays too; pings are always sent. Set it with your own workspace&#39;s key, not with &#x60;X-Workspace-Id&#x60;. | [optional] |
| **api_version** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CreateWebhookRequest.new(
  url: null,
  events: null,
  description: null,
  workspace_scope: attached,
  workspace_ids: [&quot;2042&quot;],
  api_version: 2026-04
)
```

