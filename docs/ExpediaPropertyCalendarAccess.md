# Repull::ExpediaPropertyCalendarAccess

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **managed_by** | **String** | &#x60;integrated_software&#x60;: Expedia says another channel manager holds this property&#39;s Availability and Rates. &#x60;null&#x60;: Repull may manage them. |  |
| **detected_at** | **Time** | When &#x60;managedBy&#x60; was first seen. &#x60;null&#x60; when not managed. |  |
| **checked_at** | **Time** | When Expedia last answered for this property. &#x60;null&#x60; until the first answer; the property then shows its account&#39;s state. |  |
| **provider** | **String** | The channel manager Expedia named for this property, while &#x60;managedBy&#x60; is set. &#x60;null&#x60; otherwise, or when Expedia named none. |  |
| **docs_url** | **String** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaPropertyCalendarAccess.new(
  managed_by: null,
  detected_at: null,
  checked_at: null,
  provider: null,
  docs_url: https://repull.dev/docs/channels/expedia/calendar-managed-elsewhere
)
```

