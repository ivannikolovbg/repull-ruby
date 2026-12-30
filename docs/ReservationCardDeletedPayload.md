# Repull::ReservationCardDeletedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **object** | [**ReservationWebhookObject**](ReservationWebhookObject.md) |  |  |
| **card** | [**VaultCard**](VaultCard.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ReservationCardDeletedPayload.new(
  object: null,
  card: null
)
```

