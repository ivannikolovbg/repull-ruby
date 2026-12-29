# Repull::ListInquiries200ResponseDataInnerGuest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull guest id. | [optional] |
| **first_name** | **String** |  | [optional] |
| **reputation** | [**GuestReputation**](GuestReputation.md) | Airbnb inquiries only: the guest&#39;s Airbnb reputation (reviews from hosts, verified, joined). Airbnb gives it on a guest&#39;s reservations, not on inquiries, so it is known only for a guest who has booked or requested one of your listings before; otherwise &#x60;null&#x60;. Absent on other channels. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListInquiries200ResponseDataInnerGuest.new(
  id: 365763,
  first_name: Ximena,
  reputation: null
)
```

