# Repull::ImportNoticeImportsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **import_id** | **String** | The import&#39;s id on &#x60;GET /v1/connections/{id}/imports&#x60; and in the &#x60;account.import.*&#x60; webhooks. |  |
| **connection** | **String** | The &#x60;{id}&#x60; of &#x60;GET /v1/connections/{id}/imports&#x60;: &#x60;{provider}:{accountId}&#x60;. |  |
| **provider** | **String** |  |  |
| **channel** | **String** | Display name of the channel or PMS. |  |
| **account_id** | **String** |  |  |
| **trigger** | **String** |  |  |
| **started_at** | **Time** |  |  |
| **last_activity_at** | **Time** |  |  |
| **still_importing** | **Array&lt;String&gt;** | Stages not finished yet, e.g. &#x60;listings&#x60;, &#x60;reservations&#x60;, &#x60;conversations&#x60;, &#x60;reviews&#x60;, &#x60;payouts&#x60;. |  |
| **stages** | [**Array&lt;ImportNoticeImportsInnerStagesInner&gt;**](ImportNoticeImportsInnerStagesInner.md) |  |  |
| **percent** | **Integer** | Units done across all stages, 0–99. &#x60;null&#x60; while a stage does not know its size yet. |  |

## Example

```ruby
require 'repull'

instance = Repull::ImportNoticeImportsInner.new(
  import_id: null,
  connection: airbnb:477790856,
  provider: airbnb,
  channel: Airbnb,
  account_id: 477790856,
  trigger: null,
  started_at: null,
  last_activity_at: null,
  still_importing: [&quot;reservations&quot;,&quot;conversations&quot;],
  stages: null,
  percent: 52
)
```

