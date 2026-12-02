# Repull::GroupHoldCreateRequestUnitsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **Integer** |  |  |
| **quantity** | **Integer** |  |  |
| **start_date** | **Date** | Narrow this line (within the hold&#39;s dates). | [optional] |
| **end_date** | **Date** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GroupHoldCreateRequestUnitsInner.new(
  listing_id: 30908,
  quantity: 5,
  start_date: null,
  end_date: null
)
```

