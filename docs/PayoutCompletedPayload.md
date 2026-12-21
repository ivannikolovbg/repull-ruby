# Repull::PayoutCompletedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** | Same as &#x60;platform&#x60;. |  |
| **platform** | **String** | The channel that paid, as &#x60;GET /v1/transactions&#x60; names it (&#x60;booking&#x60; &#x3D; Booking.com, however it is connected). Additive (2026-12-21): Airbnb events carry it too. |  |
| **account_id** | **String** | The account that was paid: the Airbnb host id; the Vrbo account (&#x60;vrbo:…&#x60;, as &#x60;GET /v1/channels/vrbo/connection&#x60; names it); the Booking.com property (hotel) id, &#x60;null&#x60; when unknown. |  |
| **account_name** | **String** |  | [optional] |
| **payout** | [**PayoutCompletedPayloadPayout**](PayoutCompletedPayloadPayout.md) |  |  |
| **lines** | [**Array&lt;PayoutCompletedPayloadLinesInner&gt;**](PayoutCompletedPayloadLinesInner.md) | In payout order (&#x60;payout.lineIndex&#x60;) for Airbnb and Vrbo. Same type as &#x60;payout&#x60;. |  |

## Example

```ruby
require 'repull'

instance = Repull::PayoutCompletedPayload.new(
  channel: null,
  platform: null,
  account_id: 10000001,
  account_name: null,
  payout: null,
  lines: null
)
```

