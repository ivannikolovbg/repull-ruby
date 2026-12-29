# Repull::BookingBulkVerifyHotelResult

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **hotel_id** | **String** |  |  |
| **status** | **String** | &#x60;claimed&#x60;: connected to this workspace (also when it already was) and its rooms imported. &#x60;awaiting_designation&#x60;: the host has not picked our connectivity provider in the Booking.com Extranet yet; the Hotel ID is kept for 48 hours and connected automatically once Booking.com approves it. &#x60;property_already_connected&#x60;: another workspace holds it; nothing was written. &#x60;not_found&#x60;: Booking.com does not let us reach the property. &#x60;invalid_format&#x60;: not a Hotel ID. &#x60;error&#x60;: Booking.com failed; send this Hotel ID again later. |  |
| **message** | **String** | Plain-words reason, on every status except &#x60;claimed&#x60;. | [optional] |
| **code** | **String** | On &#x60;error&#x60; only: the underlying failure. | [optional] |
| **session_id** | **String** | The Connect session this Hotel ID ran under. Use it with &#x60;GET /v1/connect/booking/rooms?sessionId&#x3D;&#x60; and &#x60;POST /v1/connect/booking/map-rooms&#x60;. Absent on &#x60;invalid_format&#x60;. | [optional] |
| **connection_id** | **String** | &#x60;claimed&#x60; only: Repull id of the workspace&#39;s Booking.com connection. | [optional] |
| **hotel_name** | **String** |  | [optional] |
| **hotel_type** | **String** |  | [optional] |
| **country** | **String** |  | [optional] |
| **city** | **String** |  | [optional] |
| **missing_capabilities** | **Array&lt;String&gt;** | &#x60;claimed&#x60; only: capabilities Booking.com refused for this property, usually empty (see &#x60;BookingVerifyHotelResponse&#x60;). | [optional] |
| **imported** | **Boolean** | &#x60;claimed&#x60; only: whether the rooms import finished. &#x60;false&#x60;: the property is claimed but its rooms are not in Repull yet; send the same Hotel ID again to retry. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingBulkVerifyHotelResult.new(
  hotel_id: 1234567,
  status: null,
  message: null,
  code: null,
  session_id: cs_8gQrT2v9k3M4nLp7wJxYzAbCdEfGhIjKlMnOp,
  connection_id: 4812,
  hotel_name: null,
  hotel_type: null,
  country: null,
  city: null,
  missing_capabilities: null,
  imported: null
)
```

