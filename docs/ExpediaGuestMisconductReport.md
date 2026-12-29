# Repull::ExpediaGuestMisconductReport

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **category_id** | **String** | One of &#x60;GET /v1/reservations/guest-misconduct-categories?channel&#x3D;expedia&#x60;. |  |
| **details** | **String** | What happened, in your words (Expedia&#39;s limit: 1000 characters). |  |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaGuestMisconductReport.new(
  category_id: damaged_property,
  details: Broke the coffee table and the balcony door.
)
```

