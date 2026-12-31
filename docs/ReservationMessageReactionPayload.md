# Repull::ReservationMessageReactionPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reservation_id** | **Integer** |  | [optional] |
| **thread_id** | **String** |  | [optional] |
| **external_thread_id** | **String** |  | [optional] |
| **listing_id** | **Integer** |  | [optional] |
| **channel** | **String** |  | [optional] |
| **message_id** | **String** | The message reacted to. | [optional] |
| **external_message_id** | **String** |  | [optional] |
| **action** | **String** |  | [optional] |
| **reaction** | [**ReservationMessageReactionPayloadReaction**](ReservationMessageReactionPayloadReaction.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReservationMessageReactionPayload.new(
  reservation_id: 987603,
  thread_id: 9870006,
  external_thread_id: 2648057088,
  listing_id: 98706,
  channel: airbnb,
  message_id: 987000020,
  external_message_id: 32877308873,
  action: null,
  reaction: null
)
```

