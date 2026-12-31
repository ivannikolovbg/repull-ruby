# Repull::GetListingCalendarSync200ResponseChannelsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  |  |
| **platform_id** | **String** | The listing&#39;s id on the channel. |  |
| **sync_enabled** | **Boolean** | Calendar pushes to this channel are on. |  |
| **status** | **String** | &#x60;in_sync&#x60; — no future night has a problem; &#x60;problems&#x60; — see &#x60;problems&#x60;; &#x60;off&#x60; — calendar sync is off for this channel; &#x60;never_synced&#x60; — Airbnb only: this listing&#39;s calendar was never imported from Airbnb (for example, it was connected while unlisted on Airbnb), so Repull holds only the nights written since and &#x60;lastSyncAt&#x60; is null. Activating the listing, or &#x60;POST /v1/connections/{id}/imports&#x60; with &#x60;scope: \&quot;listings\&quot;&#x60;, imports the missing nights. |  |
| **off_reason** | **String** | Why the channel is &#x60;off&#x60; when the host did not switch it off. &#x60;calendar_managed_elsewhere&#x60; (Vrbo): Vrbo says another tool (such as a PMS) manages the account&#39;s calendar. For a connected PMS (Guesty, Hostaway, …), Repull sends it no calendar changes: &#x60;pms_write_policy_off&#x60; — every calendar switch of the connection&#39;s write policy is off (turn them on with &#x60;PATCH /v1/connect/{provider}/write-policy&#x60;); &#x60;pms_calendar_write_unsupported&#x60; — the PMS&#39;s API takes no calendar changes; &#x60;pms_link_inactive&#x60; — the listing is inactive (archived or unlisted) in the PMS. Absent when the host turned sync off. | [optional] |
| **docs_url** | **String** | Explains &#x60;offReason&#x60; and how to turn calendar sync back on. | [optional] |
| **last_sync_at** | **Time** | When a push last wrote to this listing&#39;s calendar. |  |
| **nights_with_problems** | **Integer** |  |  |
| **problems** | [**Array&lt;GetListingCalendarSync200ResponseChannelsInnerProblemsInner&gt;**](GetListingCalendarSync200ResponseChannelsInnerProblemsInner.md) |  |  |
| **queue** | [**GetListingCalendarSync200ResponseChannelsInnerQueue**](GetListingCalendarSync200ResponseChannelsInnerQueue.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingCalendarSync200ResponseChannelsInner.new(
  channel: vrbo,
  platform_id: 3210001,
  sync_enabled: null,
  status: null,
  off_reason: null,
  docs_url: null,
  last_sync_at: null,
  nights_with_problems: 0,
  problems: null,
  queue: null
)
```

