# Repull::GroupHoldUnitsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **date** | **Date** |  | [optional] |
| **held** | **Integer** |  | [optional] |
| **booked** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GroupHoldUnitsInner.new(
  listing_id: 30908,
  date: null,
  held: 5,
  booked: 1
)
```

