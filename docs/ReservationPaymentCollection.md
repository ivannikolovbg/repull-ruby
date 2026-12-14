# Repull::ReservationPaymentCollection

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **collected_by** | **String** | &#x60;channel&#x60;: the channel takes the guest&#39;s money and pays the property (by bank transfer or a virtual card). &#x60;property&#x60;: the guest pays the property directly. |  |
| **virtual_card** | [**ReservationVirtualCard**](ReservationVirtualCard.md) | The virtual card the channel pays the property with. &#x60;null&#x60; when payment is not by virtual card. |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationPaymentCollection.new(
  collected_by: channel,
  virtual_card: null
)
```

