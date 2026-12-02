# Repull::UnitBlockCreateRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** |  |  |
| **start_date** | **Date** |  |  |
| **end_date** | **Date** | Exclusive, like a checkout date. |  |
| **units** | [**Array&lt;UnitBlockCreateRequestUnitsInner&gt;**](UnitBlockCreateRequestUnitsInner.md) |  |  |
| **reason** | **String** |  | [optional] |
| **guest** | [**UnitBlockCreateRequestGuest**](UnitBlockCreateRequestGuest.md) |  | [optional] |
| **hold_hours** | **Integer** | &#x60;hold&#x60; only (required): how long the units are kept. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UnitBlockCreateRequest.new(
  type: null,
  start_date: Wed Mar 10 00:00:00 UTC 2027,
  end_date: Fri Mar 12 00:00:00 UTC 2027,
  units: null,
  reason: null,
  guest: null,
  hold_hours: null
)
```

