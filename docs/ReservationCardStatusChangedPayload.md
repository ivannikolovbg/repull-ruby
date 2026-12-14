# Repull::ReservationCardStatusChangedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **object** | [**ReservationWebhookObject**](ReservationWebhookObject.md) |  |  |
| **card_status** | **String** | The new card status. |  |
| **previous_attributes** | [**ReservationCardStatusChangedPayloadPreviousAttributes**](ReservationCardStatusChangedPayloadPreviousAttributes.md) |  |  |
| **revision** | **Time** | The reservation&#39;s &#x60;updatedAt&#x60; — order two deliveries about it without parsing the body. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationCardStatusChangedPayload.new(
  object: null,
  card_status: verified,
  previous_attributes: null,
  revision: null
)
```

