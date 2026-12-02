# Repull::UnitBlock

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The PMS&#39;s block id. | [optional] |
| **type** | **String** | &#x60;blocked&#x60; — out of sale (owner stay, event); &#x60;out_of_service&#x60; — maintenance; &#x60;hold&#x60; — kept for &#x60;guest&#x60; until &#x60;expiresAt&#x60;. Null when the PMS did not say. | [optional] |
| **start_date** | **Date** | First blocked night. | [optional] |
| **end_date** | **Date** | The day after the last blocked night (exclusive). | [optional] |
| **reason** | **String** |  | [optional] |
| **units** | [**Array&lt;UnitBlockUnitsInner&gt;**](UnitBlockUnitsInner.md) |  | [optional] |
| **guest** | [**UnitBlockGuest**](UnitBlockGuest.md) |  | [optional] |
| **hold_hours** | **Integer** |  | [optional] |
| **expires_at** | **Time** | When a &#x60;hold&#x60; lapses (known for holds made through the API). | [optional] |
| **provider** | **String** |  | [optional] |
| **created_at** | **Time** |  | [optional] |
| **updated_at** | **Time** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UnitBlock.new(
  id: 17961907985432547,
  type: null,
  start_date: null,
  end_date: null,
  reason: null,
  units: null,
  guest: null,
  hold_hours: null,
  expires_at: null,
  provider: cloudbeds,
  created_at: null,
  updated_at: null
)
```

