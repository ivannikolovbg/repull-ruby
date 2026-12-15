# Repull::CreateWebhookRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **url** | **String** |  |  |
| **events** | [**Array&lt;WebhookEventType&gt;**](WebhookEventType.md) |  |  |
| **description** | **String** |  | [optional] |
| **workspace_ids** | **Array&lt;String&gt;** | Only receive events from these workspaces. Ids are the strings &#x60;GET /v1/workspaces&#x60; returns; your own workspace is your own workspace id (the dashboard shows it; an unknown id is answered with every valid one in &#x60;valid_values&#x60;). Omit it or send &#x60;null&#x60; to receive every workspace&#39;s events (your own and every sub-workspace&#39;s). Each id must be your own workspace or one of its sub-workspaces, otherwise &#x60;422 invalid_params&#x60; with &#x60;field: workspaceIds&#x60;; a deactivated sub-workspace is accepted and sends nothing until it is reactivated. Applies to account-level events too. Test events and pings are always sent. Set it with your own workspace&#39;s key, not with &#x60;X-Workspace-Id&#x60;. | [optional] |
| **api_version** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CreateWebhookRequest.new(
  url: null,
  events: null,
  description: null,
  workspace_ids: [&quot;2042&quot;],
  api_version: 2026-04
)
```

