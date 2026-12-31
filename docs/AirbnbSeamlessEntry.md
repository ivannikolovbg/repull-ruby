# Repull::AirbnbSeamlessEntry

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **airbnb_listing_id** | **String** |  |  |
| **enabled** | **Boolean** | Whether Seamless Entry is turned on for the listing. |  |
| **status** | **String** | &#x60;synced&#x60;: Airbnb has the lock setup and each stay&#39;s access window is sent to Airbnb. &#x60;disconnected&#x60;: the host removed the lock from Seamless Entry on Airbnb (&#x60;airbnb.seamless_entry.disconnected&#x60;); turn it on again to reconnect. &#x60;not_enabled&#x60;: Airbnb has not enabled Seamless Entry for this Airbnb account. &#x60;error&#x60;: the last setup failed; &#x60;lastError&#x60; says why. &#x60;disabled&#x60;: turned off. |  |
| **lock_preview** | [**AirbnbSeamlessEntryLock**](AirbnbSeamlessEntryLock.md) | The lock Repull sends (or would send) to Airbnb. &#x60;null&#x60; when no smart lock is connected to the listing. |  |
| **backup_entry_instruction** | **String** | How the guest gets in when the smart lock does not work. Airbnb requires it and shows it to the guest only then. |  |
| **blockers** | [**Array&lt;AirbnbSeamlessEntryBlocker&gt;**](AirbnbSeamlessEntryBlocker.md) | What stops it from being turned on right now. Empty when nothing does. |  |
| **last_error** | **String** | Why the last setup failed, or why it was disconnected. |  |
| **synced_at** | **Time** | When Airbnb last accepted the lock setup. |  |
| **disabled_at** | **Time** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbSeamlessEntry.new(
  listing_id: 12345,
  airbnb_listing_id: 1234567890123456789,
  enabled: null,
  status: null,
  lock_preview: null,
  backup_entry_instruction: null,
  blockers: null,
  last_error: null,
  synced_at: null,
  disabled_at: null
)
```

