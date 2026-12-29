# Repull::CancelReservation200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  | [optional] |
| **confirmation_code** | **String** |  | [optional] |
| **listing_id** | **String** |  | [optional] |
| **status** | **String** | &#x60;cancelled&#x60;, or — on a host cancellation on Airbnb (&#x60;cancelledIn: \&quot;airbnb\&quot;&#x60;) — &#x60;cancellation_requested&#x60;: Airbnb took it and the reservation reads &#x60;cancelled&#x60; once Airbnb&#39;s notification lands. | [optional] |
| **channel_cancelled** | **Boolean** | With &#x60;cancelledIn: \&quot;airbnb\&quot;&#x60;: the channel accepted the cancellation. | [optional] |
| **check_in** | **Date** |  | [optional] |
| **check_out** | **Date** |  | [optional] |
| **updated_at** | **String** |  | [optional] |
| **already_cancelled** | **Boolean** | Present and true when the reservation was already cancelled. | [optional] |
| **cancelled_in** | **String** | &#x60;repull&#x60;: cancelled in Repull (a direct, website or owner booking, or a channel booking with &#x60;scope: \&quot;repull\&quot;&#x60;). &#x60;airbnb&#x60;: cancelled on Airbnb as the host (&#x60;reasonCode&#x60;); the reservation reads &#x60;cancelled&#x60; once Airbnb&#39;s notification lands. Absent when it was cancelled in a PMS (&#x60;pms&#x60;). | [optional] |
| **reason_code** | **String** | With &#x60;cancelledIn: \&quot;airbnb\&quot;&#x60;, and on a dry run that sent one: the reason sent to Airbnb. | [optional] |
| **channel_status** | **String** | With &#x60;cancelledIn: \&quot;airbnb\&quot;&#x60;: the status Airbnb gave in its answer (e.g. &#x60;cancelled_by_host&#x60;), or null when it gave none. | [optional] |
| **dry_run** | **Boolean** | Present (true) on a dry run: nothing was changed. The fields below then describe what would happen; &#x60;status&#x60;, &#x60;listingId&#x60;, &#x60;checkIn&#x60;, &#x60;checkOut&#x60; and &#x60;updatedAt&#x60; are absent. | [optional] |
| **would_cancel_in** | **String** | Dry run: where it would be cancelled; null when it would be refused (&#x60;refusal&#x60;) or is already cancelled. | [optional] |
| **refusal** | [**CancelReservation200ResponseRefusal**](CancelReservation200ResponseRefusal.md) |  | [optional] |
| **channel** | **String** | Dry run: the reservation&#39;s channel (&#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;vrbo&#x60;, &#x60;direct&#x60;, …). | [optional] |
| **cancellation_policy** | **String** | Dry run: the booking&#39;s cancellation policy as the channel stated it. | [optional] |
| **payout_at_stake** | [**CancelReservation200ResponsePayoutAtStake**](CancelReservation200ResponsePayoutAtStake.md) |  | [optional] |
| **host_penalty** | **Object** | Dry run: always null. Airbnb does not preview the host cancellation penalty. | [optional] |
| **note** | **String** | Dry run: what the preview means, in words. | [optional] |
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
  channel_cancelled: null,
  check_in: null,
  check_out: null,
  updated_at: null,
  already_cancelled: null,
  cancelled_in: null,
  reason_code: null,
  channel_status: cancelled_by_host,
  dry_run: null,
  would_cancel_in: null,
  refusal: null,
  channel: airbnb,
  cancellation_policy: firm,
  payout_at_stake: null,
  host_penalty: null,
  note: null,
  channel_booking: null,
  pms: null
)
```

