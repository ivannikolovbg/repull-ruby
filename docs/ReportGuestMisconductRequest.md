# Repull::ReportGuestMisconductRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **category_id** | **String** | A category &#x60;id&#x60; from &#x60;GET /v1/reservations/guest-misconduct-categories&#x60;. |  |
| **subcategory_id** | **String** | One of the category&#39;s &#x60;subcategories[].id&#x60;, when it has them. | [optional] |
| **details** | **String** | What happened, in your words (Booking.com&#39;s limit: 240 characters). |  |
| **escalate** | **Boolean** | &#x60;true&#x60;: ask Booking.com to follow the report up with you. &#x60;false&#x60;: only record it. |  |
| **allow_rebooking** | **Boolean** | &#x60;false&#x60;: stop this guest booking your property again. |  |
| **damage** | [**ReportGuestMisconductRequestDamage**](ReportGuestMisconductRequestDamage.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReportGuestMisconductRequest.new(
  category_id: 3,
  subcategory_id: 12,
  details: Broke the coffee table and left the balcony door open during a storm.,
  escalate: null,
  allow_rebooking: null,
  damage: null
)
```

