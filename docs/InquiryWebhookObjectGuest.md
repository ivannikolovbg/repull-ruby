# Repull::InquiryWebhookObjectGuest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  | [optional] |
| **first_name** | **String** |  | [optional] |
| **reputation** | [**GuestReputation**](GuestReputation.md) | Airbnb inquiries only: the guest&#39;s Airbnb reputation. Airbnb gives it on a guest&#39;s reservations, not on inquiries, so it is known only for a guest who has booked (or requested to book) one of your listings before; otherwise &#x60;null&#x60;. Absent on other channels. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::InquiryWebhookObjectGuest.new(
  id: null,
  first_name: null,
  reputation: null
)
```

