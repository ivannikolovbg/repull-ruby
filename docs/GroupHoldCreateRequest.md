# Repull::GroupHoldCreateRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** |  |  |
| **status** | **String** |  | [optional][default to &#39;tentative&#39;] |
| **start_date** | **Date** | First held night. |  |
| **end_date** | **Date** | The day after the last held night. |  |
| **units** | [**Array&lt;GroupHoldCreateRequestUnitsInner&gt;**](GroupHoldCreateRequestUnitsInner.md) |  |  |
| **group_code** | **String** | An existing group in the PMS to attach the hold to. Cloudbeds requires a group; omitted, one is created where the account allows it. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GroupHoldCreateRequest.new(
  name: Feather offsite,
  status: null,
  start_date: Wed Mar 10 00:00:00 UTC 2027,
  end_date: Fri Mar 12 00:00:00 UTC 2027,
  units: null,
  group_code: null
)
```

