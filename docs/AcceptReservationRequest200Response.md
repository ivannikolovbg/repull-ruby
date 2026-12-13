# Repull::AcceptReservationRequest200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reservation_id** | **String** |  |  |
| **confirmation_code** | **String** |  |  |
| **channel** | **String** | The channel the request came from: &#x60;airbnb&#x60;, &#x60;vrbo&#x60; or &#x60;booking&#x60; (Booking.com) when it was answered on the channel. A request relayed by a PMS (&#x60;pms&#x60; is set) carries the channel that PMS reported for it, which can be any reservation &#x60;platform&#x60; value. |  |
| **pms** | **String** | Present only when the request came through a PMS and was answered in it: the PMS (e.g. &#x60;guesty&#x60;). | [optional] |
| **action** | **String** |  |  |
| **status** | **String** | What the channel was asked to do and did not refuse. The reservation itself moves when the channel’s own update lands, usually within seconds — that is when &#x60;reservation.request.updated&#x60; fires (&#x60;requestStatus&#x60; &#x60;accepted&#x60; or &#x60;declined&#x60;), plus &#x60;reservation.created&#x60; for an accepted request. |  |
| **decline_reason** | **String** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::AcceptReservationRequest200Response.new(
  reservation_id: 236354,
  confirmation_code: HM9J2MFR3W,
  channel: airbnb,
  pms: guesty,
  action: null,
  status: null,
  decline_reason: null
)
```

