# Repull::VrboCalendarJobQueued

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**VrboCalendarJobQueuedData**](VrboCalendarJobQueuedData.md) |  | [optional] |
| **vrbo_listing_number** | **String** |  | [optional] |
| **warning** | **String** | Present when some nights were not written, e.g. nights after the end of the calendar (today + 1,095 days) — the same &#x60;warning&#x60; the other answers of this write carry. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::VrboCalendarJobQueued.new(
  data: null,
  vrbo_listing_number: null,
  warning: null
)
```

