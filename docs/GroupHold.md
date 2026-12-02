# Repull::GroupHold

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The code bookings reference (&#x60;groupHoldId&#x60; on &#x60;POST /v1/reservations&#x60;). | [optional] |
| **name** | **String** |  | [optional] |
| **status** | **String** |  | [optional] |
| **group_code** | **String** | The PMS group the hold belongs to. | [optional] |
| **start_date** | **Date** | First held night. | [optional] |
| **end_date** | **Date** | The day after the last held night. | [optional] |
| **release_date** | **Date** | When unbooked units return to sale, if the PMS has one set. | [optional] |
| **units** | [**Array&lt;GroupHoldUnitsInner&gt;**](GroupHoldUnitsInner.md) | Per listing (room type) and night. | [optional] |
| **provider** | **String** |  | [optional] |
| **created_at** | **Time** |  | [optional] |
| **updated_at** | **Time** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GroupHold.new(
  id: AB12CD,
  name: Feather offsite,
  status: null,
  group_code: null,
  start_date: null,
  end_date: null,
  release_date: null,
  units: null,
  provider: cloudbeds,
  created_at: null,
  updated_at: null
)
```

