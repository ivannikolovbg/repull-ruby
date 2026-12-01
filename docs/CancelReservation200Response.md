# Repull::CancelReservation200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  | [optional] |
| **confirmation_code** | **String** |  | [optional] |
| **listing_id** | **String** |  | [optional] |
| **status** | **String** |  | [optional] |
| **check_in** | **Date** |  | [optional] |
| **check_out** | **Date** |  | [optional] |
| **updated_at** | **String** |  | [optional] |
| **already_cancelled** | **Boolean** | Present and true when the reservation was already cancelled. | [optional] |
| **cancelled_in** | **String** | Present when the booking was cancelled in Repull (a direct, website or owner booking, or a channel booking with &#x60;scope: \&quot;repull\&quot;&#x60;). Absent when it was cancelled in a PMS (&#x60;pms&#x60;). | [optional] |
| **channel_booking** | [**CancelReservation200ResponseChannelBooking**](CancelReservation200ResponseChannelBooking.md) |  | [optional] |
| **pms** | [**ReservationPmsOutcome**](ReservationPmsOutcome.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CancelReservation200Response.new(
  id: null,
  confirmation_code: null,
  listing_id: null,
  status: null,
  check_in: null,
  check_out: null,
  updated_at: null,
  already_cancelled: null,
  cancelled_in: null,
  channel_booking: null,
  pms: null
)
```

