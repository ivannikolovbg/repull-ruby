# Repull::ReservationsApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**accept_reservation_request**](ReservationsApi.md#accept_reservation_request) | **POST** /v1/reservations/{id}/accept | Accept a booking request |
| [**cancel_reservation**](ReservationsApi.md#cancel_reservation) | **POST** /v1/reservations/{id}/cancel | Cancel a reservation |
| [**confirm_reservation**](ReservationsApi.md#confirm_reservation) | **POST** /v1/reservations/{id}/confirm | Confirm a reservation cancelled in Repull |
| [**create_reservation**](ReservationsApi.md#create_reservation) | **POST** /v1/reservations | Create a reservation |
| [**decline_reservation_request**](ReservationsApi.md#decline_reservation_request) | **POST** /v1/reservations/{id}/decline | Decline a booking request |
| [**get_reservation**](ReservationsApi.md#get_reservation) | **GET** /v1/reservations/{id} | Get reservation details |
| [**get_reservation_summary**](ReservationsApi.md#get_reservation_summary) | **GET** /v1/reservations/summary | Summarize reservations for a period |
| [**get_reservation_virtual_card**](ReservationsApi.md#get_reservation_virtual_card) | **GET** /v1/reservations/{id}/virtual-card | Get a reservation&#39;s virtual card |
| [**list_guest_misconduct_categories**](ReservationsApi.md#list_guest_misconduct_categories) | **GET** /v1/reservations/guest-misconduct-categories | List guest misconduct categories |
| [**list_reservations**](ReservationsApi.md#list_reservations) | **GET** /v1/reservations | List reservations |
| [**quote_reservation**](ReservationsApi.md#quote_reservation) | **POST** /v1/reservations/quote | Quote a reservation in the PMS |
| [**report_guest_misconduct**](ReservationsApi.md#report_guest_misconduct) | **POST** /v1/reservations/{id}/guest-misconduct | Report guest misconduct |
| [**report_invalid_card**](ReservationsApi.md#report_invalid_card) | **POST** /v1/reservations/{id}/invalid-card | Report an invalid card |
| [**report_no_show**](ReservationsApi.md#report_no_show) | **POST** /v1/reservations/{id}/no-show | Report a no-show |
| [**update_reservation**](ReservationsApi.md#update_reservation) | **PATCH** /v1/reservations/{id} | Update a reservation |


## accept_reservation_request

> <AcceptReservationRequest200Response> accept_reservation_request(id, opts)

Accept a booking request

Accept a pending Airbnb, Vrbo or Booking.com booking request — a reservation with status `pending` and `pendingReason: host_approval`, made on a listing without Instant Book. Find them with `GET /v1/reservations?status=pending`. Airbnb, Vrbo and Booking.com expire a request the host has not answered within 24 hours (`respondBy`).  The channel confirms asynchronously: the reservation’s status moves to confirmed, and a `reservation.updated` webhook fires, when the channel’s update lands (usually within seconds). The response reports what the channel was asked to do.  **Airbnb**, for listings connected to Airbnb directly, and **Vrbo**, where the request is answered on Vrbo itself (the same as `POST /v1/channels/vrbo/reservations/{code}`). **Booking.com** (Request to Book), on the official Booking.com connection only — a Booking.com Extranet login cannot answer requests. A request of type `RTB` is booked the moment it is accepted. One of type `INQUIRY` is not: accepting it gives the guest 24 hours to book, and until then the reservation stays `pending` with `pendingReason: guest_payment` (it reads `cancelled` / `statusDetail: request_expired` if the guest does not book in time). **Booking.com requires the host to see its non-discrimination notice every time they accept or decline a request**, so an app that offers these actions for Booking.com must show it next to the buttons: “By accepting or declining this request, you acknowledge that you are doing so in accordance with Booking.com’s [non-discrimination policy](https://partner.booking.com/en-gb/help/legal-security/policies-local-laws/non-discrimination-guidelines-when-accepting-or-declining).” (Booking.com Request to Book onboarding: https://developers.booking.com/connectivity/docs/request-to-book/onboarding.) Other channels have no request step (`422 channel_not_supported`).  **A request relayed by a PMS** (Guesty, Hostaway, …) is answered in that PMS, whatever channel it came from; a PMS whose API cannot answer requests returns `422 pms_write_unsupported` naming it (Hostaway today), and `GET /v1/connect/{provider}` → `capabilities.pms.reservations.respond` says so beforehand. The response then carries `pms`. A reservation that is not pending is refused before the channel is contacted (`409 reservation_not_pending`); one the channel says already moved on is `409 request_no_longer_pending`. Neither is worth retrying.  Takes no body.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of acting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx, a `429 airbnb_rate_limited` or a `403 connection_reauth_required` is not stored — nothing was done — so retrying with the same key reaches Airbnb again.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | Repull reservation id (from `GET /v1/reservations?status=pending`) — not the Airbnb confirmation code.
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Accept a booking request
  result = api_instance.accept_reservation_request(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->accept_reservation_request: #{e}"
end
```

#### Using the accept_reservation_request_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AcceptReservationRequest200Response>, Integer, Hash)> accept_reservation_request_with_http_info(id, opts)

```ruby
begin
  # Accept a booking request
  data, status_code, headers = api_instance.accept_reservation_request_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AcceptReservationRequest200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->accept_reservation_request_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull reservation id (from &#x60;GET /v1/reservations?status&#x3D;pending&#x60;) — not the Airbnb confirmation code. |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**AcceptReservationRequest200Response**](AcceptReservationRequest200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## cancel_reservation

> <CancelReservation200Response> cancel_reservation(id, opts)

Cancel a reservation

Cancels a reservation where it lives.  - **A booking managed in a connected PMS** (Mews, Cloudbeds, Hostaway, Guesty, Beds24, BookingSync, Lodgify, Smoobu, Hospitable, iGMS): cancelled in the PMS, then read back, so Repull and the PMS agree. No cancellation fee is charged. Lodgify *declines* the booking rather than deleting it. **OwnerRez's API cannot cancel** — `422 pms_write_unsupported`; cancel it in OwnerRez. `GET /v1/listings/{id}` → `capabilities.reservations.cancel` says which applies. - **Direct, website or owner bookings**: cancelled in Repull — the nights are released and `reservation.cancelled` fires. - **A channel booking** (Airbnb, Booking.com, Vrbo, tiket.com and every other channel), including one that came in through a PMS: `409 reservation_owned_by_channel`. Cancel it on the channel; the cancellation reaches Repull with the next sync. - **An Airbnb booking with `reasonCode`** (Airbnb connected directly, full access): cancelled **on Airbnb, as the host**, with that reason (`calendar_conflict`, `maintenance_issue`, `unable_to_host`, `other`). **Airbnb’s host cancellation penalties apply.** Only a confirmed booking can be cancelled this way (a pending request is declined: `POST /v1/reservations/{id}/decline`). Airbnb confirms by notification: the reservation reads `cancelled` and `reservation.cancelled` fires when it lands. The response says `cancelledIn: \"airbnb\"`, `status: \"cancellation_requested\"` and `channelCancelled: true` (a read right after still shows the booking until Airbnb's notification lands). Other channels with `reasonCode`: `422 channel_not_supported`. Without `reasonCode` nothing changes from the rules above. - **`\"dryRun\": true`** changes nothing anywhere. It answers where the reservation would be cancelled (`wouldCancelIn`: `airbnb`, `pms` or `repull`) or the refusal the real call would get (`refusal`), the cancellation policy, and `payoutAtStake` — what the booking pays you now (Airbnb: from Airbnb’s current pricing snapshot). `hostPenalty` is always `null`: Airbnb does not preview the host cancellation penalty. - **A channel booking with `\"scope\": \"repull\"`** (any channel connected directly: Airbnb, Booking.com, Vrbo, tiket.com and every other channel): cancelled **in Repull only**. For a guest who asked to cancel when the channel has not processed it yet. The nights reopen on your **other** channels; the booking stays on its own channel (which keeps those nights closed) until the channel cancels it. Later syncs that still show the booking as confirmed do not bring it back. `reservation.cancelled` fires with `cancelledIn: \"repull\"`; when the channel cancels it too, one more `reservation.cancelled` fires with `cancelledIn: \"channel\"` and the nights open on that channel as well. `channelBooking` in the response says where the nights were released. Changed your mind, or the guest kept the stay? `POST /v1/reservations/{id}/confirm` reinstates it. Not available for a channel booking that came in through a PMS (the PMS runs those channels' availability), nor for a block imported from an iCal feed (Repull cannot tell which channel holds it).  Cancelling an already-cancelled reservation is not an error: the response carries `alreadyCancelled: true`.  PMS integrations other than Mews and Cloudbeds are verified against the vendor's API documentation only.  `X-Account-Id` restricts the reservation to one connected account. Returns `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | Reservation id.
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  x_account_id: '126', # String | Restrict the request to one connected account (a Repull connection id, `GET /v1/connect` → `id`). A listing or reservation outside that account answers `404 not_found`. Omit it to act workspace-wide.
  cancel_reservation_request: Repull::CancelReservationRequest.new # CancelReservationRequest | 
}

begin
  # Cancel a reservation
  result = api_instance.cancel_reservation(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->cancel_reservation: #{e}"
end
```

#### Using the cancel_reservation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CancelReservation200Response>, Integer, Hash)> cancel_reservation_with_http_info(id, opts)

```ruby
begin
  # Cancel a reservation
  data, status_code, headers = api_instance.cancel_reservation_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CancelReservation200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->cancel_reservation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Reservation id. |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **x_account_id** | **String** | Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide. | [optional] |
| **cancel_reservation_request** | [**CancelReservationRequest**](CancelReservationRequest.md) |  | [optional] |

### Return type

[**CancelReservation200Response**](CancelReservation200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## confirm_reservation

> <ConfirmReservation200Response> confirm_reservation(id, opts)

Confirm a reservation cancelled in Repull

Reinstates a reservation that was cancelled **in Repull**: a channel booking cancelled with `POST /v1/reservations/{id}/cancel` `{\"scope\":\"repull\"}` (Airbnb, Booking.com, Vrbo, tiket.com and every other channel), or a direct, website or owner booking cancelled in Repull. For when the guest kept the stay after all, or the cancellation was a mistake.  - The booking goes back to the status it had before the cancellation. - Its nights close again in Repull and on every connected channel (`channels` says where). - Channel syncs apply to it normally again: a later cancellation by the channel cancels it as usual. - `reservation.updated` fires with `previousAttributes.status: \"cancelled\"` and `confirmedIn: \"repull\"`.  **Refused, nothing changed:** - `409 reservation_dates_taken` — another booking now holds some of the nights; `conflicts` lists them. Confirming would double-book, and there is no override. - `409 reservation_not_confirmable` — the booking was not cancelled in Repull: the channel cancelled it (`reason: cancelled_by_channel`), the channel has cancelled it too since (`channel_cancelled_too`), or a PMS cancelled it — restore it in the PMS (`cancelled_in_pms`). Also a booking that is not cancelled and not confirmed, such as a booking request (`not_cancelled`; answer it with accept or decline).  Money is not re-charged: a refund made when it was cancelled stays refunded. Confirming a reservation that is already confirmed is not an error: the response carries `alreadyConfirmed: true`.  `X-Account-Id` restricts the reservation to one connected account. Returns `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | Reservation id.
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  x_account_id: '126', # String | Restrict the request to one connected account (a Repull connection id, `GET /v1/connect` → `id`). A listing or reservation outside that account answers `404 not_found`. Omit it to act workspace-wide.
  confirm_reservation_request: Repull::ConfirmReservationRequest.new # ConfirmReservationRequest | 
}

begin
  # Confirm a reservation cancelled in Repull
  result = api_instance.confirm_reservation(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->confirm_reservation: #{e}"
end
```

#### Using the confirm_reservation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ConfirmReservation200Response>, Integer, Hash)> confirm_reservation_with_http_info(id, opts)

```ruby
begin
  # Confirm a reservation cancelled in Repull
  data, status_code, headers = api_instance.confirm_reservation_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ConfirmReservation200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->confirm_reservation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Reservation id. |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **x_account_id** | **String** | Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide. | [optional] |
| **confirm_reservation_request** | [**ConfirmReservationRequest**](ConfirmReservationRequest.md) |  | [optional] |

### Return type

[**ConfirmReservation200Response**](ConfirmReservation200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_reservation

> <ReservationCreateResponse> create_reservation(reservation_create_request, opts)

Create a reservation

Creates a reservation — in the listing's PMS when it has one, otherwise as a direct booking in Repull.  ### Where the booking is made  - **A listing managed in a connected PMS** (Mews, Cloudbeds, Hostaway, Guesty, Beds24, BookingSync, Lodgify, Smoobu, Hospitable, iGMS, OwnerRez, Track, CiiRUS): the booking is created **in the PMS first**, then recorded in Repull from the PMS's own record, so the next sync lands on the same confirmation code and nothing is duplicated. A booking is **never** created only in Repull for such a listing — the PMS would keep selling the dates. What the PMS cannot do is refused (`422 pms_write_unsupported`), never faked. The PMS checks availability: taken dates answer `409 pms_unavailable`. - **Any other listing**: a direct booking made in Repull, with everything that hangs off one — the guest, the conversation, the calendar block and the `reservation.created` fan-out that issues the door code and starts the messaging automations. Priced by the listing's own rates; **availability is NOT checked** (call `GET /v1/availability/{propertyId}` first if that matters).  `GET /v1/listings/{id}` → `capabilities.reservations` says which applies to a listing and exactly what it supports (`create`, `modify`, `cancel`, `quote`, `customPrice`, plus `notes`).  ### Fields by listing kind  | Field | PMS listing | Direct-booking listing | |---|---|---| | `listingId`, `checkIn`, `checkOut`, `guest`, `guestCount`, `adults`, `children` | ✓ | ✓ | | `status` | `confirmed` (default) or `tentative` | ✓ | | `totalPrice` | ✓ where `capabilities.reservations.customPrice`; otherwise the PMS prices the stay | `422 unsupported_field` (priced from the listing's rates) | | `notes`, `unitId`, `sendConfirmationEmail` | ✓ | `422 unsupported_field` | | `units`, `groupHoldId` | ✓ where `capabilities.reservations.multiUnit` / `groupHoldBooking` (Cloudbeds), else `422 pms_write_unsupported` | `422 pms_write_unsupported` | | `checkInTime`, `checkOutTime`, `currency`, `guestId` | `422 unsupported_field` (the PMS's own settings apply) | ✓ | | `platform` | `direct` or `website` (`owner` → `422 pms_write_unsupported`; block owner stays in the PMS) | `direct`, `website` or `owner` |  A field a listing cannot take is refused by name, never silently dropped. `platform` never accepts `airbnb` / `booking` / `vrbo`: those reservations are owned by the channel and arrive through sync.  ### Several units in one booking  Send `units` instead of (or with) `listingId`: one line per room type with how many units, the adults/children in EACH unit, and optionally a named unit (`unitId`, quantity 1). All lines must be in one property. The PMS makes ONE booking; Repull records each unit as its own reservation and returns them all in `reservations` (the first is also the top-level reservation). `groupHoldId` books against a group hold (`/v1/group-holds`). Changing or cancelling one unit of such a booking is done in the PMS (`409 pms_group_booking`). See the Multi-unit bookings, blocks & holds guide.  ### Per-PMS limits  | PMS | create | change | cancel | quote | `totalPrice` | Limits | |---|---|---|---|---|---|---| | Mews | ✓ | ✓ | ✓ | – | ✓ | — | | Cloudbeds | ✓ | ✓ | ✓ | – | – | Books at the rate plan's price. Several rooms in one booking via `units` (adults/children per room) and bookings against a group hold (`groupHoldId`); one room of a multi-room booking is changed or cancelled in Cloudbeds (`409 pms_group_booking`). | | Hostaway | ✓ | ✓ | ✓ | ✓ | ✓ | Direct-channel bookings only; a specific unit is refused; a date change keeps the booked total. | | Guesty | ✓ | ✓ | ✓ | ✓ | ✓ | Cancels direct and Vrbo bookings; other channel bookings are cancelled on the channel. | | Beds24 | ✓ | ✓ | ✓ | ✓ | ✓ | Needs the `write:bookings` scope; a multi-room property needs `unitId`. | | BookingSync | ✓ | ✓ | ✓ | ✓ | ✓ | Needs `bookings_write`; fees and taxes are not itemized; no guest email. | | Lodgify | ✓ | ✓ | ✓ (declines) | ✓ | ✓ | Cancel declines the booking; single-room bookings. | | Smoobu | ✓ | ✓ (no dates) | ✓ | ✓ | ✓ | Dates cannot be changed through Smoobu's API — cancel and rebook, or change them in Smoobu. | | Hospitable | ✓ | ✓ | ✓ | ✓ (Direct plan) | ✓ | Manual reservations only; needs `reservation:write`; adds no fees or taxes. | | iGMS | ✓ | ✓ | ✓ | – | ✓ (required) | iGMS direct bookings only; a price is required; no tentative holds. | | OwnerRez | ✓ | ✓ | – | ✓ | – | No cancel through OwnerRez's API; priced by the property's own rates; needs the `full` scope. | | Track | ✓ | ✓ | ✓ | ✓ | ✓ | Track decides Hold vs Confirmed from the property's channel mode; a set price on a Channel Key needs \"Allow Custom Pricing\"; a unit change needs `moveReasonId` on the connection; a date change re-prices at Track's current rates. | | CiiRUS | ✓ | ✓ | ✓ | ✓ | ✓ | A set price is the rent, with CiiRUS adding its taxes; no tentative holds. | | Streamline | off | – | – | ✓ | ✓ | Quotes use Streamline's own price. Creating bookings through Repull is not switched on yet (`422 pms_write_unsupported`); Streamline's API has no change or cancel — do those in Streamline. |  Every PMS except Cloudbeds refuses group bookings, and every vacation-rental PMS refuses to change or cancel a booking that came from a channel (Airbnb, Booking.com, Vrbo…) — that is done on the channel.  **Verification.** Mews and Cloudbeds were run end to end on their vendors' sandboxes. Every other PMS is **verified against the vendor's API documentation only** — no live account has been written to yet. `capabilities.reservations.verifiedAgainst` says which.  ### Idempotency  **Send `Idempotency-Key`.** A network timeout here is exactly the case it exists for. The key is also sent to the PMS as the booking's reference, so even a retry that reaches the PMS again finds the booking instead of making a second one (`409 pms_duplicate` with `existing`, or the existing booking returned). A completed answer is replayed with `Idempotency-Status: cached` and the PMS is not called again. `502 pms_error` (the PMS could not be reached) is NOT stored — retry with the same key. `502 reservation_created_in_pms_only` IS stored, unlike every other 5xx: the booking exists in the PMS and arrives with the next sync, so a retry replays that answer rather than booking twice.  ### Partial success  When the PMS created the booking but a follow-up step did not apply (for example the notes, or a tentative state), the response is still `201`, with `pms.partial: true` and the steps in `pms.failedSections`. The booking exists — do not create it again.  `X-Account-Id` restricts the listing to one connected account. Returns `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
reservation_create_request = Repull::ReservationCreateRequest.new({check_in: Date.parse('Thu Oct 01 00:00:00 UTC 2026'), check_out: Date.parse('Mon Oct 05 00:00:00 UTC 2026'), guest: Repull::ReservationGuestInput.new({first_name: 'Ada'})}) # ReservationCreateRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  x_account_id: '126' # String | Restrict the request to one connected account (a Repull connection id, `GET /v1/connect` → `id`). A listing or reservation outside that account answers `404 not_found`. Omit it to act workspace-wide.
}

begin
  # Create a reservation
  result = api_instance.create_reservation(reservation_create_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->create_reservation: #{e}"
end
```

#### Using the create_reservation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReservationCreateResponse>, Integer, Hash)> create_reservation_with_http_info(reservation_create_request, opts)

```ruby
begin
  # Create a reservation
  data, status_code, headers = api_instance.create_reservation_with_http_info(reservation_create_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReservationCreateResponse>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->create_reservation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reservation_create_request** | [**ReservationCreateRequest**](ReservationCreateRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **x_account_id** | **String** | Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide. | [optional] |

### Return type

[**ReservationCreateResponse**](ReservationCreateResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## decline_reservation_request

> <AcceptReservationRequest200Response> decline_reservation_request(id, decline_reservation_request_request, opts)

Decline a booking request

Decline a pending Airbnb, Vrbo or Booking.com booking request (a reservation with status `pending`; find them with `GET /v1/reservations?status=pending`).  `reason` is one of Airbnb’s own decline reasons — `dates_not_available`, `not_a_good_fit`, `waiting_for_better_reservation`, `not_comfortable` — or one of the older values (`listing_not_ready`, `different_dates_needed`, `spam`, `other`), which are still accepted and sent to Airbnb as the nearest of Airbnb’s (see `reason`). `message` is required: the channel sends it to the guest with the decline (Airbnb: at most 500 characters; Vrbo: 250; Booking.com: as a message in the request’s conversation). It is not defaulted — a canned message would put words in your mouth.  **Airbnb** also takes an optional private note, `messageToAirbnb` (at most 500 characters). Airbnb sees it; the guest never does. It is refused on other channels rather than dropped.  **Booking.com** takes the same reasons, each sent as Booking’s own rejection reason: `dates_not_available` and `different_dates_needed` → `DATES_NOT_AVAILABLE`; `not_a_good_fit`, `waiting_for_better_reservation` and `listing_not_ready` → `POLICY_DONT_FIT_NEEDS`; `not_comfortable` and `spam` → `NOT_COMFORTABLE`; `other` → `MISSING_INFORMATION`. Booking.com’s rejection carries no text to the guest, so `message` is posted to the guest in the request’s conversation. Official Booking.com connection only (an Extranet login cannot answer requests), and the host must see Booking.com’s non-discrimination notice when declining — see `POST /v1/reservations/{id}/accept`.  **Vrbo** has its own decline reasons: `dates_not_available` is sent as Vrbo’s “dates unavailable” (and blocks the dates, as Vrbo does); any other reason is refused with `422 invalid_params` pointing at `POST /v1/channels/vrbo/reservations/{code}`, which takes Vrbo’s reasons directly.  The channel confirms asynchronously; the reservation’s status moves, and `reservation.updated` fires, when its update lands. Same channel and status rules as `POST /v1/reservations/{id}/accept`.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of acting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx, a `429 airbnb_rate_limited` or a `403 connection_reauth_required` is not stored — nothing was done — so retrying with the same key reaches Airbnb again.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | Repull reservation id (from `GET /v1/reservations?status=pending`) — not the Airbnb confirmation code.
decline_reservation_request_request = Repull::DeclineReservationRequestRequest.new({reason: 'dates_not_available', message: 'Sorry, those dates are no longer available.'}) # DeclineReservationRequestRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Decline a booking request
  result = api_instance.decline_reservation_request(id, decline_reservation_request_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->decline_reservation_request: #{e}"
end
```

#### Using the decline_reservation_request_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AcceptReservationRequest200Response>, Integer, Hash)> decline_reservation_request_with_http_info(id, decline_reservation_request_request, opts)

```ruby
begin
  # Decline a booking request
  data, status_code, headers = api_instance.decline_reservation_request_with_http_info(id, decline_reservation_request_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AcceptReservationRequest200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->decline_reservation_request_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull reservation id (from &#x60;GET /v1/reservations?status&#x3D;pending&#x60;) — not the Airbnb confirmation code. |  |
| **decline_reservation_request_request** | [**DeclineReservationRequestRequest**](DeclineReservationRequestRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**AcceptReservationRequest200Response**](AcceptReservationRequest200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## get_reservation

> <GetReservation200Response> get_reservation(id, opts)

Get reservation details

Returns the full record for a single reservation, scoped to the authenticated workspace. Response shape is identical to a single row in `GET /v1/reservations` so SDK consumers can use the same type for both, plus `capabilities`: which reservation actions (accept, decline, cancel, report a no-show or an invalid card, change the stay, report misconduct) work on it right now, and the channel's time window for the window-bound ones. Returns **404** if the id does not exist OR belongs to a different workspace — the API never differentiates the two so caller can't enumerate other workspaces' ids.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | Internal Repull reservation ID. The booking's channel number (an Airbnb code such as `HMABCD1234`, a Booking.com reservation number) is also accepted here, so `/v1/reservations/HMABCD1234` replaces `GET /v1/channels/airbnb/reservations/{code}`; typed SDKs can use `list_reservations` with `confirmation_code`.
opts = {
  x_schema: 'my-app-schema', # String | Apply a custom or built-in schema to transform the response. Built-in: `native` (default), `calry`, `calry-v1`. Custom: any schema name created via `POST /v1/schema/custom`. Unknown / inactive schema names fall back to `native`.
  include: 'channel_data' # String | `channel_data` adds `channelData`: the booking as its channel describes it, from the same read as the channel's own endpoint. Airbnb: what `GET /v1/channels/airbnb/reservations/{code}` returns (stored; raw Airbnb status, Airbnb ids, account, payout). Booking.com: the reservation as Booking.com returns it, read live (a property connected through the Extranet login: Repull's stored copy). tiket.com: the rows of `GET /v1/channels/tiket/reservations` (one per room). Vrbo and Expedia: their live view (`GET /v1/channels/vrbo/reservations/{code}`, `GET /v1/channels/expedia/reservations/{code}`). `null` for a direct booking or a stay that came through a PMS. When a live read fails, `channelData` is `null` and `channelDataError` says why; the reservation is still returned.
}

begin
  # Get reservation details
  result = api_instance.get_reservation(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->get_reservation: #{e}"
end
```

#### Using the get_reservation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetReservation200Response>, Integer, Hash)> get_reservation_with_http_info(id, opts)

```ruby
begin
  # Get reservation details
  data, status_code, headers = api_instance.get_reservation_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetReservation200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->get_reservation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Internal Repull reservation ID. The booking&#39;s channel number (an Airbnb code such as &#x60;HMABCD1234&#x60;, a Booking.com reservation number) is also accepted here, so &#x60;/v1/reservations/HMABCD1234&#x60; replaces &#x60;GET /v1/channels/airbnb/reservations/{code}&#x60;; typed SDKs can use &#x60;list_reservations&#x60; with &#x60;confirmation_code&#x60;. |  |
| **x_schema** | **String** | Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;. | [optional] |
| **include** | **String** | &#x60;channel_data&#x60; adds &#x60;channelData&#x60;: the booking as its channel describes it, from the same read as the channel&#39;s own endpoint. Airbnb: what &#x60;GET /v1/channels/airbnb/reservations/{code}&#x60; returns (stored; raw Airbnb status, Airbnb ids, account, payout). Booking.com: the reservation as Booking.com returns it, read live (a property connected through the Extranet login: Repull&#39;s stored copy). tiket.com: the rows of &#x60;GET /v1/channels/tiket/reservations&#x60; (one per room). Vrbo and Expedia: their live view (&#x60;GET /v1/channels/vrbo/reservations/{code}&#x60;, &#x60;GET /v1/channels/expedia/reservations/{code}&#x60;). &#x60;null&#x60; for a direct booking or a stay that came through a PMS. When a live read fails, &#x60;channelData&#x60; is &#x60;null&#x60; and &#x60;channelDataError&#x60; says why; the reservation is still returned. | [optional] |

### Return type

[**GetReservation200Response**](GetReservation200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_reservation_summary

> <GetReservationSummary200Response> get_reservation_summary(from, to, opts)

Summarize reservations for a period

Bookings, nights, revenue, payout, average nightly rate, occupancy and cancellations for a period, in one small response — optionally grouped by `month`, `listing` and/or `channel`. Use it for reporting instead of paging through `GET /v1/reservations`.  **Counting (`basis`):** `stay` (default) counts the nights that fall inside `from`–`to` and splits each reservation’s money across its nights, so a stay crossing the window or a month edge brings only its share. `check_in` and `booked` count whole reservations by their check-in or booking date.  **Pace (`as_of`):** keeps only what was on the books at the end of that day — booked by then and not yet cancelled. To compare the next three months with the same months last year like for like, ask for last year’s window with `as_of` set to today’s date one year ago.  Owner stays are reported apart and never count as revenue or occupancy. Pending requests are counted in `pending` only. Reservations on inactive listings are left out.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
from = Date.parse('Tue Nov 10 00:00:00 UTC 2026') # Date | First day of the period.
to = Date.parse('Tue Feb 09 00:00:00 UTC 2027') # Date | Last day of the period (inclusive). At most 732 days after `from`.
opts = {
  account: 'airbnb:11110001', # String | Only the records of one connected account, as `provider:externalAccountId` — the pair from a webhook `account` block, `connect.session.completed`, or `GET /v1/connect/{provider}` → `accounts`. `externalAccountId` is the platform's own id (e.g. `airbnb:11110001`, `booking:12340004`, `booking_extranet:20123456`). The old Extranet / Vrbo login ids (`booking_extranet:88`, `vrbo:46`) still work until 2027-02-12. A record belongs to an account when it is on that account's listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page.
  basis: 'stay', # String | Which date puts a reservation in the period: the nights stayed (`stay`), the check-in date, or the booking date.
  group_by: 'month,listing', # String | Up to two of `month`, `listing`, `channel`, comma-separated. Omit for totals only.
  as_of: Date.parse('Mon Nov 10 00:00:00 UTC 2025'), # Date | Count only what was on the books at the end of this day. A reservation cancelled without a reported cancellation date counts as cancelled.
  listing_id: 56, # Integer | One listing only.
  platform: 'airbnb' # String | One channel only.
}

begin
  # Summarize reservations for a period
  result = api_instance.get_reservation_summary(from, to, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->get_reservation_summary: #{e}"
end
```

#### Using the get_reservation_summary_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetReservationSummary200Response>, Integer, Hash)> get_reservation_summary_with_http_info(from, to, opts)

```ruby
begin
  # Summarize reservations for a period
  data, status_code, headers = api_instance.get_reservation_summary_with_http_info(from, to, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetReservationSummary200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->get_reservation_summary_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **from** | **Date** | First day of the period. |  |
| **to** | **Date** | Last day of the period (inclusive). At most 732 days after &#x60;from&#x60;. |  |
| **account** | **String** | Only the records of one connected account, as &#x60;provider:externalAccountId&#x60; — the pair from a webhook &#x60;account&#x60; block, &#x60;connect.session.completed&#x60;, or &#x60;GET /v1/connect/{provider}&#x60; → &#x60;accounts&#x60;. &#x60;externalAccountId&#x60; is the platform&#39;s own id (e.g. &#x60;airbnb:11110001&#x60;, &#x60;booking:12340004&#x60;, &#x60;booking_extranet:20123456&#x60;). The old Extranet / Vrbo login ids (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still work until 2027-02-12. A record belongs to an account when it is on that account&#39;s listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page. | [optional] |
| **basis** | **String** | Which date puts a reservation in the period: the nights stayed (&#x60;stay&#x60;), the check-in date, or the booking date. | [optional][default to &#39;stay&#39;] |
| **group_by** | **String** | Up to two of &#x60;month&#x60;, &#x60;listing&#x60;, &#x60;channel&#x60;, comma-separated. Omit for totals only. | [optional] |
| **as_of** | **Date** | Count only what was on the books at the end of this day. A reservation cancelled without a reported cancellation date counts as cancelled. | [optional] |
| **listing_id** | **Integer** | One listing only. | [optional] |
| **platform** | **String** | One channel only. | [optional] |

### Return type

[**GetReservationSummary200Response**](GetReservationSummary200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_reservation_virtual_card

> <GetReservationVirtualCard200Response> get_reservation_virtual_card(id, opts)

Get a reservation's virtual card

The one-off virtual card a channel issued to pay for this booking — full number, expiry, security code, holder, the day it can be charged from and the amount — so you can charge it. For bookings the channel collects and pays by virtual card, such as **Expedia Collect**; also Booking.com bookings whose card is stored.  `paymentCollection.virtualCard.detailsAvailable` on `GET /v1/reservations/{id}` says beforehand whether a card is here, and `detailsUrl` is this path. The card is read-only and is never sent in webhooks or kept in your request logs.  Card details are delivered only to workspaces with **Card access** on (dashboard → Settings → Security; every member needs two-factor authentication): `403 card_access_disabled` otherwise. Returns **404** `not_found` when the reservation is not in this workspace, and **404** `virtual_card_not_found` when it has no card with its full details stored. `403 listing_inactive` when the reservation is on an inactive listing.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | The Repull reservation id (`id` from `GET /v1/reservations`).
opts = {
  x_account_id: '126' # String | Restrict the request to one connected account (a Repull connection id, `GET /v1/connect` → `id`). A listing or reservation outside that account answers `404 not_found`. Omit it to act workspace-wide.
}

begin
  # Get a reservation's virtual card
  result = api_instance.get_reservation_virtual_card(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->get_reservation_virtual_card: #{e}"
end
```

#### Using the get_reservation_virtual_card_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetReservationVirtualCard200Response>, Integer, Hash)> get_reservation_virtual_card_with_http_info(id, opts)

```ruby
begin
  # Get a reservation's virtual card
  data, status_code, headers = api_instance.get_reservation_virtual_card_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetReservationVirtualCard200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->get_reservation_virtual_card_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | The Repull reservation id (&#x60;id&#x60; from &#x60;GET /v1/reservations&#x60;). |  |
| **x_account_id** | **String** | Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide. | [optional] |

### Return type

[**GetReservationVirtualCard200Response**](GetReservationVirtualCard200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_guest_misconduct_categories

> <ListGuestMisconductCategories200Response> list_guest_misconduct_categories(opts)

List guest misconduct categories

Booking.com's guest misconduct categories, with their subcategories and the extra fields a category takes (the property-damage category takes `damage` on `POST /v1/reservations/{id}/guest-misconduct`). The list is Booking.com's and the same for every property; Repull reads it from Booking.com at most once a day (`fetchedAt`).  `?channel=expedia`: Expedia's categories (Partner Central's \"Report this guest\" dialog) — `violated_policies`, `drug_activity`, `aggressive_behavior`, `damaged_property`, `fraud` — with no subcategories or extra fields, and `fetchedAt: null` (the list is fixed, not read live).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
opts = {
  channel: 'booking' # String | Whose categories: `booking` (default) or `expedia`.
}

begin
  # List guest misconduct categories
  result = api_instance.list_guest_misconduct_categories(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->list_guest_misconduct_categories: #{e}"
end
```

#### Using the list_guest_misconduct_categories_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListGuestMisconductCategories200Response>, Integer, Hash)> list_guest_misconduct_categories_with_http_info(opts)

```ruby
begin
  # List guest misconduct categories
  data, status_code, headers = api_instance.list_guest_misconduct_categories_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListGuestMisconductCategories200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->list_guest_misconduct_categories_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** | Whose categories: &#x60;booking&#x60; (default) or &#x60;expedia&#x60;. | [optional][default to &#39;booking&#39;] |

### Return type

[**ListGuestMisconductCategories200Response**](ListGuestMisconductCategories200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_reservations

> <ReservationListResponse> list_reservations(opts)

List reservations

Cursor-paginated list of reservations across all connected PMS platforms. Filter by platform, status, listing, or check-in date range.  **Pagination:** Walk pages with `?cursor=` — pass `pagination.nextCursor` from one response back as `?cursor=` on the next request. Stop when `pagination.hasMore` is `false`. `limit` defaults to 50, max 100; requesting more returns 422 (no silent truncation).  `?offset=` is also accepted as a first-class alias for shallow paging (0..10000) — see the `offset` parameter below. Mutually exclusive with `cursor`. For deep pagination cursor remains O(1) per page; offset > 10000 returns 422 with a docs link.  **Incremental sync (only changes since last poll):** pass `?updated_since=<ISO8601>` to receive only reservations amended, cancelled, or created at or after that instant — no full re-walk. Each row carries `updatedAt`; the last row of the final page is your next watermark. Note that `updated_since` changes the page ordering to `updatedAt ASC, id ASC` (and the cursor with it) so mid-walk amendments cannot be skipped — see the parameter description for the full contract.  Reservations on inactive listings are left out (counts and cursors included); they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (`listing_id`) returns `403 listing_inactive`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
opts = {
  account: 'airbnb:11110001', # String | Only the records of one connected account, as `provider:externalAccountId` — the pair from a webhook `account` block, `connect.session.completed`, or `GET /v1/connect/{provider}` → `accounts`. `externalAccountId` is the platform's own id (e.g. `airbnb:11110001`, `booking:12340004`, `booking_extranet:20123456`). The old Extranet / Vrbo login ids (`booking_extranet:88`, `vrbo:46`) still work until 2027-02-12. A record belongs to an account when it is on that account's listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page.
  x_schema: 'my-app-schema', # String | Apply a custom or built-in schema to transform the response. Built-in: `native` (default), `calry`, `calry-v1`. Custom: any schema name created via `POST /v1/schema/custom`. Unknown / inactive schema names fall back to `native`.
  limit: 56, # Integer | Page size (max 100). Requests over the cap return 422.
  cursor: 'cursor_example', # String | Opaque cursor returned in the previous response's `pagination.nextCursor`. Omit to fetch the first page.
  offset: 56, # Integer | First-class alias for cursor-based pagination. Mutually exclusive with `cursor` — passing both returns 422. Accepts integers in `[0, 10000]`; deeper walks must use `cursor` (constant per-page cost). The response always includes `pagination.nextCursor` so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying.
  platform: 'platform_example', # String | Filter by booking platform
  status: 'confirmed', # String | Filter by lifecycle status. Airbnb's own status names are accepted too, so a filter moved from `GET /v1/channels/airbnb/reservations` keeps working: `accepted` (= `confirmed`), `denied` (the host declined the request), `request_voided`, `expired` (a request nobody answered in time) and `failed_verification`. **Case-insensitive** — `confirmed`, `Confirmed`, and `CONFIRMED` all match. Each public value expands to the full set of internal sub-states server-side: `confirmed` matches `accept`/`confirmed`/`modified`, `cancelled` matches every cancellation sub-state (`cancelled_by_host`, `declined`, `expired`, etc.), `pending` covers three different situations, told apart by `pendingReason` on each reservation: a booking **request** awaiting the host (`host_approval` — answer it with `POST /v1/reservations/{id}/accept` or `/decline` before its `respondBy`), and a booking Airbnb is holding for the guest to pay (`guest_payment`) or to complete identity verification (`guest_verification`), which need no action from the host. `completed` is a derived state — combine `status=confirmed` with `check_out_before=<today>` to filter for past stays. `pending` lists only bookings that can still go ahead: a request the channel already let lapse (Airbnb expires a request 24 hours after the guest asks) and any pending booking whose check-in date has passed are left out and appear under `cancelled` with `statusDetail: \"request_expired\"` instead. The stored record is not changed — this is derived when you read it. Airbnb **inquiries** (questions before booking) are not reservations: list them with `GET /v1/inquiries`.
  listing_id: 56, # Integer | Filter to a single listing
  check_in_after: Date.parse('Sun May 31 00:00:00 UTC 2026'), # Date | Check-in date >= this value
  check_in_before: Date.parse('Sun May 31 00:00:00 UTC 2026'), # Date | Check-in date <= this value
  check_out_after: Date.parse('Sun May 31 00:00:00 UTC 2026'), # Date | Check-out date >= this value
  check_out_before: Date.parse('Sun May 31 00:00:00 UTC 2026'), # Date | Check-out date <= this value
  check_in_from: Date.parse('2013-10-20'), # Date | Deprecated alias for `check_in_after`.
  check_in_to: Date.parse('2013-10-20'), # Date | Deprecated alias for `check_in_before`.
  check_in_after2: Date.parse('2013-10-20'), # Date | Use `check_in_after` (snake_case) instead.
  check_in_before2: Date.parse('2013-10-20'), # Date | Use `check_in_before` (snake_case) instead.
  check_out_after2: Date.parse('2013-10-20'), # Date | Use `check_out_after` (snake_case) instead.
  check_out_before2: Date.parse('2013-10-20'), # Date | Use `check_out_before` (snake_case) instead.
  confirmation_code: 'HMABCD1234', # String | One booking by its channel number: an Airbnb confirmation code, a Booking.com reservation number (also matched as the canonical number of a Booking.com booking imported through the Extranet), a Vrbo or Expedia confirmation. Replaces `GET /v1/channels/{channel}/reservations/{code}`.
  confirmation_code2: 'confirmation_code_example', # String | Use `confirmation_code` (snake_case) instead.
  airbnb_listing_id: '1234567890123456003', # String | Airbnb's own listing id: the Airbnb bookings of the listing linked to it. This is what `listing_id` meant on `GET /v1/channels/airbnb/reservations`; here `listing_id` is the Repull listing id. An Airbnb id not linked in this workspace returns an empty page.
  include: 'channel_data', # String | `channel_data` adds `channelData` to each row: the booking as its channel describes it, from Repull's stored copy — for Airbnb the row `GET /v1/channels/airbnb/reservations` returns (raw Airbnb status, Airbnb listing and guest ids, account, payout), for tiket.com the rows of `GET /v1/channels/tiket/reservations` (one per room). Other rows carry `channelData: null` on the list; `GET /v1/reservations/{id}?include=channel_data` also reads Booking.com, Vrbo and Expedia live.
  start_date: Date.parse('2013-10-20'), # Date | Alias for `check_in_after`, the name `GET /v1/channels/airbnb/reservations` takes. Use `check_in_after`.
  end_date: Date.parse('2013-10-20'), # Date | Alias for `check_in_before`, the name `GET /v1/channels/airbnb/reservations` takes. Use `check_in_before`.
  updated_since: Time.parse('2026-08-01T00:00Z'), # Time | Incremental sync: return only records whose `updatedAt` is at or after this instant. This is the only filter on record **mutation** time — every `check_*` filter targets guest **stay** dates.  **Accepted formats.** ISO 8601, with `Z` or a numeric offset — both work: - `2026-08-01T00:00:00Z` - `2026-08-01T00:00:00.123Z` - `2026-08-01T00:00:00+00:00` - `2026-08-01T02:30:00-07:00` (offset colon optional: `-0700`) - `2026-08-01T00:00` (seconds optional) - `2026-08-01T00:00:00` — no zone designator, interpreted as **UTC** - `2026-08-01` — date only, means midnight UTC  Anything else returns 422 `invalid_params` naming the field; the value is never silently ignored.  **Ordering changes when you pass this.** Results are ordered `updatedAt ASC, id ASC` (instead of the endpoint default) and the cursor keys on the same pair. That is required for correctness: under the default ordering a record amended mid-walk can move behind the cursor and never be emitted — which is exactly the event you are polling for. Ascending mutation time is monotonic with the cursor, so anything touched during a walk resurfaces later in it or on the next poll.  **Cursors are not interchangeable between the two orderings.** Keep `updated_since` on every page of an incremental walk; replaying a cursor from the other ordering returns 422 rather than a page that silently skips rows.  **Watermark.** The bound is inclusive (`updatedAt >= value`), so the last row of the final page is the watermark for the next poll — re-polling with it re-emits that row. Delivery is at-least-once; upsert by `id`.
  include_total: true # Boolean | When `true` (default), the response's `pagination.total` carries the count of rows matching the current filter, across all pages. Pass `false` to skip the count for very large workspaces where the per-page COUNT(*) cost matters.
}

begin
  # List reservations
  result = api_instance.list_reservations(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->list_reservations: #{e}"
end
```

#### Using the list_reservations_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReservationListResponse>, Integer, Hash)> list_reservations_with_http_info(opts)

```ruby
begin
  # List reservations
  data, status_code, headers = api_instance.list_reservations_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReservationListResponse>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->list_reservations_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account** | **String** | Only the records of one connected account, as &#x60;provider:externalAccountId&#x60; — the pair from a webhook &#x60;account&#x60; block, &#x60;connect.session.completed&#x60;, or &#x60;GET /v1/connect/{provider}&#x60; → &#x60;accounts&#x60;. &#x60;externalAccountId&#x60; is the platform&#39;s own id (e.g. &#x60;airbnb:11110001&#x60;, &#x60;booking:12340004&#x60;, &#x60;booking_extranet:20123456&#x60;). The old Extranet / Vrbo login ids (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still work until 2027-02-12. A record belongs to an account when it is on that account&#39;s listings and on its channel (a PMS account: came in through that PMS). An account with no listings returns an empty page. | [optional] |
| **x_schema** | **String** | Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;. | [optional] |
| **limit** | **Integer** | Page size (max 100). Requests over the cap return 422. | [optional][default to 50] |
| **cursor** | **String** | Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page. | [optional] |
| **offset** | **Integer** | First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. | [optional][default to 0] |
| **platform** | **String** | Filter by booking platform | [optional] |
| **status** | **String** | Filter by lifecycle status. Airbnb&#39;s own status names are accepted too, so a filter moved from &#x60;GET /v1/channels/airbnb/reservations&#x60; keeps working: &#x60;accepted&#x60; (&#x3D; &#x60;confirmed&#x60;), &#x60;denied&#x60; (the host declined the request), &#x60;request_voided&#x60;, &#x60;expired&#x60; (a request nobody answered in time) and &#x60;failed_verification&#x60;. **Case-insensitive** — &#x60;confirmed&#x60;, &#x60;Confirmed&#x60;, and &#x60;CONFIRMED&#x60; all match. Each public value expands to the full set of internal sub-states server-side: &#x60;confirmed&#x60; matches &#x60;accept&#x60;/&#x60;confirmed&#x60;/&#x60;modified&#x60;, &#x60;cancelled&#x60; matches every cancellation sub-state (&#x60;cancelled_by_host&#x60;, &#x60;declined&#x60;, &#x60;expired&#x60;, etc.), &#x60;pending&#x60; covers three different situations, told apart by &#x60;pendingReason&#x60; on each reservation: a booking **request** awaiting the host (&#x60;host_approval&#x60; — answer it with &#x60;POST /v1/reservations/{id}/accept&#x60; or &#x60;/decline&#x60; before its &#x60;respondBy&#x60;), and a booking Airbnb is holding for the guest to pay (&#x60;guest_payment&#x60;) or to complete identity verification (&#x60;guest_verification&#x60;), which need no action from the host. &#x60;completed&#x60; is a derived state — combine &#x60;status&#x3D;confirmed&#x60; with &#x60;check_out_before&#x3D;&lt;today&gt;&#x60; to filter for past stays. &#x60;pending&#x60; lists only bookings that can still go ahead: a request the channel already let lapse (Airbnb expires a request 24 hours after the guest asks) and any pending booking whose check-in date has passed are left out and appear under &#x60;cancelled&#x60; with &#x60;statusDetail: \&quot;request_expired\&quot;&#x60; instead. The stored record is not changed — this is derived when you read it. Airbnb **inquiries** (questions before booking) are not reservations: list them with &#x60;GET /v1/inquiries&#x60;. | [optional] |
| **listing_id** | **Integer** | Filter to a single listing | [optional] |
| **check_in_after** | **Date** | Check-in date &gt;&#x3D; this value | [optional] |
| **check_in_before** | **Date** | Check-in date &lt;&#x3D; this value | [optional] |
| **check_out_after** | **Date** | Check-out date &gt;&#x3D; this value | [optional] |
| **check_out_before** | **Date** | Check-out date &lt;&#x3D; this value | [optional] |
| **check_in_from** | **Date** | Deprecated alias for &#x60;check_in_after&#x60;. | [optional] |
| **check_in_to** | **Date** | Deprecated alias for &#x60;check_in_before&#x60;. | [optional] |
| **check_in_after2** | **Date** | Use &#x60;check_in_after&#x60; (snake_case) instead. | [optional] |
| **check_in_before2** | **Date** | Use &#x60;check_in_before&#x60; (snake_case) instead. | [optional] |
| **check_out_after2** | **Date** | Use &#x60;check_out_after&#x60; (snake_case) instead. | [optional] |
| **check_out_before2** | **Date** | Use &#x60;check_out_before&#x60; (snake_case) instead. | [optional] |
| **confirmation_code** | **String** | One booking by its channel number: an Airbnb confirmation code, a Booking.com reservation number (also matched as the canonical number of a Booking.com booking imported through the Extranet), a Vrbo or Expedia confirmation. Replaces &#x60;GET /v1/channels/{channel}/reservations/{code}&#x60;. | [optional] |
| **confirmation_code2** | **String** | Use &#x60;confirmation_code&#x60; (snake_case) instead. | [optional] |
| **airbnb_listing_id** | **String** | Airbnb&#39;s own listing id: the Airbnb bookings of the listing linked to it. This is what &#x60;listing_id&#x60; meant on &#x60;GET /v1/channels/airbnb/reservations&#x60;; here &#x60;listing_id&#x60; is the Repull listing id. An Airbnb id not linked in this workspace returns an empty page. | [optional] |
| **include** | **String** | &#x60;channel_data&#x60; adds &#x60;channelData&#x60; to each row: the booking as its channel describes it, from Repull&#39;s stored copy — for Airbnb the row &#x60;GET /v1/channels/airbnb/reservations&#x60; returns (raw Airbnb status, Airbnb listing and guest ids, account, payout), for tiket.com the rows of &#x60;GET /v1/channels/tiket/reservations&#x60; (one per room). Other rows carry &#x60;channelData: null&#x60; on the list; &#x60;GET /v1/reservations/{id}?include&#x3D;channel_data&#x60; also reads Booking.com, Vrbo and Expedia live. | [optional] |
| **start_date** | **Date** | Alias for &#x60;check_in_after&#x60;, the name &#x60;GET /v1/channels/airbnb/reservations&#x60; takes. Use &#x60;check_in_after&#x60;. | [optional] |
| **end_date** | **Date** | Alias for &#x60;check_in_before&#x60;, the name &#x60;GET /v1/channels/airbnb/reservations&#x60; takes. Use &#x60;check_in_before&#x60;. | [optional] |
| **updated_since** | **Time** | Incremental sync: return only records whose &#x60;updatedAt&#x60; is at or after this instant. This is the only filter on record **mutation** time — every &#x60;check_*&#x60; filter targets guest **stay** dates.  **Accepted formats.** ISO 8601, with &#x60;Z&#x60; or a numeric offset — both work: - &#x60;2026-08-01T00:00:00Z&#x60; - &#x60;2026-08-01T00:00:00.123Z&#x60; - &#x60;2026-08-01T00:00:00+00:00&#x60; - &#x60;2026-08-01T02:30:00-07:00&#x60; (offset colon optional: &#x60;-0700&#x60;) - &#x60;2026-08-01T00:00&#x60; (seconds optional) - &#x60;2026-08-01T00:00:00&#x60; — no zone designator, interpreted as **UTC** - &#x60;2026-08-01&#x60; — date only, means midnight UTC  Anything else returns 422 &#x60;invalid_params&#x60; naming the field; the value is never silently ignored.  **Ordering changes when you pass this.** Results are ordered &#x60;updatedAt ASC, id ASC&#x60; (instead of the endpoint default) and the cursor keys on the same pair. That is required for correctness: under the default ordering a record amended mid-walk can move behind the cursor and never be emitted — which is exactly the event you are polling for. Ascending mutation time is monotonic with the cursor, so anything touched during a walk resurfaces later in it or on the next poll.  **Cursors are not interchangeable between the two orderings.** Keep &#x60;updated_since&#x60; on every page of an incremental walk; replaying a cursor from the other ordering returns 422 rather than a page that silently skips rows.  **Watermark.** The bound is inclusive (&#x60;updatedAt &gt;&#x3D; value&#x60;), so the last row of the final page is the watermark for the next poll — re-polling with it re-emits that row. Delivery is at-least-once; upsert by &#x60;id&#x60;. | [optional] |
| **include_total** | **Boolean** | When &#x60;true&#x60; (default), the response&#39;s &#x60;pagination.total&#x60; carries the count of rows matching the current filter, across all pages. Pass &#x60;false&#x60; to skip the count for very large workspaces where the per-page COUNT(*) cost matters. | [optional][default to true] |

### Return type

[**ReservationListResponse**](ReservationListResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## quote_reservation

> <ReservationQuoteResponse> quote_reservation(reservation_quote_request, opts)

Quote a reservation in the PMS

Prices a stay and checks its availability **in the PMS that manages the listing**, without booking anything. It is the same check `POST /v1/reservations` makes before booking when no `totalPrice` is sent, so `available: true` with a `total` is what that create would be priced at (dates can still be taken in between).  `available: false` is an answer, not an error: the PMS's reasons are in `restrictions` (minimum stay, closed to arrival, taken dates…).  - A listing **not managed in a PMS** answers `422 pms_not_linked`. Book it directly with `POST /v1/reservations`, or price it with `GET /v1/quotes`. - A PMS **without a quote API** (Mews, Cloudbeds, iGMS) answers `422 pms_write_unsupported`. You can still create the booking; on iGMS a `totalPrice` is required.  `GET /v1/listings/{id}` → `capabilities.reservations.quote` says whether a listing can be quoted.  ### Per-PMS limits  | PMS | create | change | cancel | quote | `totalPrice` | Limits | |---|---|---|---|---|---|---| | Mews | ✓ | ✓ | ✓ | – | ✓ | — | | Cloudbeds | ✓ | ✓ | ✓ | – | – | Books at the rate plan's price. Several rooms in one booking via `units` (adults/children per room) and bookings against a group hold (`groupHoldId`); one room of a multi-room booking is changed or cancelled in Cloudbeds (`409 pms_group_booking`). | | Hostaway | ✓ | ✓ | ✓ | ✓ | ✓ | Direct-channel bookings only; a specific unit is refused; a date change keeps the booked total. | | Guesty | ✓ | ✓ | ✓ | ✓ | ✓ | Cancels direct and Vrbo bookings; other channel bookings are cancelled on the channel. | | Beds24 | ✓ | ✓ | ✓ | ✓ | ✓ | Needs the `write:bookings` scope; a multi-room property needs `unitId`. | | BookingSync | ✓ | ✓ | ✓ | ✓ | ✓ | Needs `bookings_write`; fees and taxes are not itemized; no guest email. | | Lodgify | ✓ | ✓ | ✓ (declines) | ✓ | ✓ | Cancel declines the booking; single-room bookings. | | Smoobu | ✓ | ✓ (no dates) | ✓ | ✓ | ✓ | Dates cannot be changed through Smoobu's API — cancel and rebook, or change them in Smoobu. | | Hospitable | ✓ | ✓ | ✓ | ✓ (Direct plan) | ✓ | Manual reservations only; needs `reservation:write`; adds no fees or taxes. | | iGMS | ✓ | ✓ | ✓ | – | ✓ (required) | iGMS direct bookings only; a price is required; no tentative holds. | | OwnerRez | ✓ | ✓ | – | ✓ | – | No cancel through OwnerRez's API; priced by the property's own rates; needs the `full` scope. | | Track | ✓ | ✓ | ✓ | ✓ | ✓ | Track decides Hold vs Confirmed from the property's channel mode; a set price on a Channel Key needs \"Allow Custom Pricing\"; a unit change needs `moveReasonId` on the connection; a date change re-prices at Track's current rates. | | CiiRUS | ✓ | ✓ | ✓ | ✓ | ✓ | A set price is the rent, with CiiRUS adding its taxes; no tentative holds. | | Streamline | off | – | – | ✓ | ✓ | Quotes use Streamline's own price. Creating bookings through Repull is not switched on yet (`422 pms_write_unsupported`); Streamline's API has no change or cancel — do those in Streamline. |  Every PMS except Cloudbeds refuses group bookings, and every vacation-rental PMS refuses to change or cancel a booking that came from a channel (Airbnb, Booking.com, Vrbo…) — that is done on the channel.  **Verification.** Mews and Cloudbeds were run end to end on their vendors' sandboxes. Every other PMS is **verified against the vendor's API documentation only** — no live account has been written to yet. `capabilities.reservations.verifiedAgainst` says which.  `X-Account-Id` restricts the listing to one connected account. Returns `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
reservation_quote_request = Repull::ReservationQuoteRequest.new({listing_id: 12345, check_in: Date.parse('Thu Oct 01 00:00:00 UTC 2026'), check_out: Date.parse('Mon Oct 05 00:00:00 UTC 2026')}) # ReservationQuoteRequest | 
opts = {
  x_account_id: '126' # String | Restrict the request to one connected account (a Repull connection id, `GET /v1/connect` → `id`). A listing or reservation outside that account answers `404 not_found`. Omit it to act workspace-wide.
}

begin
  # Quote a reservation in the PMS
  result = api_instance.quote_reservation(reservation_quote_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->quote_reservation: #{e}"
end
```

#### Using the quote_reservation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReservationQuoteResponse>, Integer, Hash)> quote_reservation_with_http_info(reservation_quote_request, opts)

```ruby
begin
  # Quote a reservation in the PMS
  data, status_code, headers = api_instance.quote_reservation_with_http_info(reservation_quote_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReservationQuoteResponse>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->quote_reservation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reservation_quote_request** | [**ReservationQuoteRequest**](ReservationQuoteRequest.md) |  |  |
| **x_account_id** | **String** | Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide. | [optional] |

### Return type

[**ReservationQuoteResponse**](ReservationQuoteResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## report_guest_misconduct

> <ReportGuestMisconduct200Response> report_guest_misconduct(id, report_guest_misconduct_request, opts)

Report guest misconduct

Report a guest's misconduct — property damage, house rules broken, and the other categories Booking.com lists — to **Booking.com**, on the official Booking.com connection. Pick the category (and subcategory) from `GET /v1/reservations/guest-misconduct-categories`; the property-damage category also takes `damage`. Booking.com takes it from the check-in date until 7 days after the check-out date. The booking itself does not change.  **Expedia** (Partner Central's \"Report this guest\"): send `categoryId` — one of `GET /v1/reservations/guest-misconduct-categories?channel=expedia` (`violated_policies`, `drug_activity`, `aggressive_behavior`, `damaged_property`, `fraud`) — and `details` (up to 1000 characters). `subcategoryId`, `escalate`, `allowRebooking` and `damage` are Booking.com only. Expedia records the report at once (it cannot be undone) and takes one per booking: a second answers `409 already_reported`. Its refusal comes back as `422 channel_rejected` with its words.  Other channels: `422 channel_not_supported`. A property connected only through the Booking.com Extranet login: `422 not_available_on_extranet`. `GET /v1/reservations/{id}` → `capabilities.canReportMisconduct` says beforehand whether it applies.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of reporting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx is not stored — nothing was reported — so retrying with the same key reaches the channel again.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | Repull reservation id (`GET /v1/reservations` → `id`) — not the channel confirmation code.
report_guest_misconduct_request = Repull::BookingGuestMisconductReport.new({category_id: '3', details: 'Broke the coffee table and left the balcony door open during a storm.', escalate: false, allow_rebooking: false}) # ReportGuestMisconductRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  x_account_id: '126' # String | Restrict the request to one connected account (a Repull connection id, `GET /v1/connect` → `id`). A listing or reservation outside that account answers `404 not_found`. Omit it to act workspace-wide.
}

begin
  # Report guest misconduct
  result = api_instance.report_guest_misconduct(id, report_guest_misconduct_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->report_guest_misconduct: #{e}"
end
```

#### Using the report_guest_misconduct_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReportGuestMisconduct200Response>, Integer, Hash)> report_guest_misconduct_with_http_info(id, report_guest_misconduct_request, opts)

```ruby
begin
  # Report guest misconduct
  data, status_code, headers = api_instance.report_guest_misconduct_with_http_info(id, report_guest_misconduct_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReportGuestMisconduct200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->report_guest_misconduct_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull reservation id (&#x60;GET /v1/reservations&#x60; → &#x60;id&#x60;) — not the channel confirmation code. |  |
| **report_guest_misconduct_request** | [**ReportGuestMisconductRequest**](ReportGuestMisconductRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **x_account_id** | **String** | Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide. | [optional] |

### Return type

[**ReportGuestMisconduct200Response**](ReportGuestMisconduct200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## report_invalid_card

> <ReportGuestMisconduct200Response> report_invalid_card(id, opts)

Report an invalid card

Report that the guest's card is invalid (expired, wrong number, declined), or cancel the booking because it is. On **Booking.com** (official Booking.com connection) and **Expedia**.  **Expedia** (Partner Central's \"Request updated card\"): send `reason` (why the card is invalid: `invalid_card_number`, `invalid_expiration_date`, `invalid_security_code`, `insufficient_funds`, `invalid_account`, `other`) and, optionally, `message` for the guest. Expedia asks the guest for a new card at once; it cannot be undone. Expedia decides per booking whether it takes the report (for example, once per booking); its refusal comes back as `422 channel_rejected` with its words. `cancel` is Booking.com only.  **Booking.com**:  - **`{}`** (or `\"cancel\": false`): Booking.com emails and texts the guest asking for a new card. Booking.com takes it from the booking until 00:00 on the check-in date (property time), for the whole reservation. `financials.cardStatus` and `reservation.card.status_changed` follow what Booking.com does next. - **`\"cancel\": true`**: Booking.com cancels the booking because the card is invalid (usually after the guest did not give a new one). The reservation becomes `status: cancelled` with `statusDetail: cancelled_invalid_card`, its nights reopen on your other channels (`released`), and `reservation.cancelled` fires with `cancelledIn: \"channel\"`.  Other channels: `422 channel_not_supported`. A property connected only through the Booking.com Extranet login: `422 not_available_on_extranet`. `GET /v1/reservations/{id}` → `capabilities.canReportInvalidCard` says beforehand whether it applies.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of reporting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx is not stored — nothing was reported — so retrying with the same key reaches the channel again.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | Repull reservation id (`GET /v1/reservations` → `id`) — not the channel confirmation code.
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  x_account_id: '126', # String | Restrict the request to one connected account (a Repull connection id, `GET /v1/connect` → `id`). A listing or reservation outside that account answers `404 not_found`. Omit it to act workspace-wide.
  report_invalid_card_request: Repull::BookingInvalidCardReport.new # ReportInvalidCardRequest | 
}

begin
  # Report an invalid card
  result = api_instance.report_invalid_card(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->report_invalid_card: #{e}"
end
```

#### Using the report_invalid_card_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReportGuestMisconduct200Response>, Integer, Hash)> report_invalid_card_with_http_info(id, opts)

```ruby
begin
  # Report an invalid card
  data, status_code, headers = api_instance.report_invalid_card_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReportGuestMisconduct200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->report_invalid_card_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull reservation id (&#x60;GET /v1/reservations&#x60; → &#x60;id&#x60;) — not the channel confirmation code. |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **x_account_id** | **String** | Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide. | [optional] |
| **report_invalid_card_request** | [**ReportInvalidCardRequest**](ReportInvalidCardRequest.md) |  | [optional] |

### Return type

[**ReportGuestMisconduct200Response**](ReportGuestMisconduct200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## report_no_show

> <ReportGuestMisconduct200Response> report_no_show(id, opts)

Report a no-show

Report that the guest did not show up.  **Booking.com** (official Booking.com connection): sent to Booking.com as a no-show, for the whole reservation or for some of its rooms (`rooms`), optionally waiving the no-show fee (`waiveFees` — Booking.com then charges no commission for the booking). Booking.com takes it from 00:00 on the check-in date (property time) until 48 hours after the check-out date. **A no-show is final:** Booking.com releases the room and the booking cannot change any more, so the reservation becomes `status: cancelled` with `statusDetail: no_show`, its nights reopen on your other channels (`released`), and `reservation.cancelled` fires with `cancelledIn: \"channel\"`.  **Expedia**: Partner Central's no-show, the same as `POST /v1/channels/expedia/reservations/{code}` with `{\"action\":\"no_show\"}` (from check-in day). Send no body. While Partner Central is still working the answer is `202` with a `jobId` to read at `GET /v1/channels/expedia/jobs/{jobId}`.  Other channels: `422 channel_not_supported`. A property connected only through the Booking.com Extranet login: `422 not_available_on_extranet`. `GET /v1/reservations/{id}` → `capabilities.canReportNoShow` says beforehand whether it applies, and `capabilities.windows.canReportNoShow` when.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of reporting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx is not stored — nothing was reported — so retrying with the same key reaches the channel again.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | Repull reservation id (`GET /v1/reservations` → `id`) — not the channel confirmation code.
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  x_account_id: '126', # String | Restrict the request to one connected account (a Repull connection id, `GET /v1/connect` → `id`). A listing or reservation outside that account answers `404 not_found`. Omit it to act workspace-wide.
  report_no_show_request: Repull::ReportNoShowRequest.new # ReportNoShowRequest | 
}

begin
  # Report a no-show
  result = api_instance.report_no_show(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->report_no_show: #{e}"
end
```

#### Using the report_no_show_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReportGuestMisconduct200Response>, Integer, Hash)> report_no_show_with_http_info(id, opts)

```ruby
begin
  # Report a no-show
  data, status_code, headers = api_instance.report_no_show_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReportGuestMisconduct200Response>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->report_no_show_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull reservation id (&#x60;GET /v1/reservations&#x60; → &#x60;id&#x60;) — not the channel confirmation code. |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **x_account_id** | **String** | Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide. | [optional] |
| **report_no_show_request** | [**ReportNoShowRequest**](ReportNoShowRequest.md) |  | [optional] |

### Return type

[**ReportGuestMisconduct200Response**](ReportGuestMisconduct200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_reservation

> <ReservationUpdateResponse> update_reservation(id, reservation_update_request, opts)

Update a reservation

Changes the dates, the occupancy, or the unit.  **A stay managed in a connected PMS is changed in the PMS first**, then Repull's copy is refreshed from the PMS's record — changing only Repull's copy would be reverted by the next sync. On such a stay, `checkIn`, `checkOut` and `guestCount` are changed; moving it to another listing and changing its check-in/check-out times are done in the PMS (`422 pms_write_unsupported`), as is anything the PMS's API cannot change (for example dates on Smoobu). A channel booking that came in through the PMS (Airbnb, Booking.com, …) is changed on the channel (`409 reservation_owned_by_channel`). The PMS checks availability: taken dates answer `409 pms_unavailable`. The PMS's outcome comes back as `pms`. `GET /v1/listings/{id}` → `capabilities.reservations.modify` says whether a listing's PMS supports changes.  **Any other stay** drives the same command path the dashboard does, so the side effects come with it: the change audit is appended, bound task due dates re-sync, the old calendar dates unblock and the new ones block, the conversation's cached listing is invalidated, and `reservation.updated` fires — which is what revokes and re-issues the door code.  **A Booking.com booking after check-in** (connected directly on the official Booking.com connection, confirmed, check-in date today or earlier in the property's time zone): `checkOut` and/or `total` — and nothing else — change the stay **on Booking.com** (a stay change: the guest leaves earlier or later, at a new total for the whole stay). Booking.com does not recount availability for it, so Repull reprices and recounts the nights and pushes them to your channels; the response carries `stayChange` with Booking.com's answer. Booking.com refuses it for properties on Booking.com payments (Repull cannot see which those are): that comes back as `422 channel_rejected` with Booking.com's text, as does any other refusal. A property connected only through the Booking.com Extranet login answers `422 not_available_on_extranet`. Any other change to a Booking.com booking, and every change before check-in, is the channel's (`409 reservation_owned_by_channel`). `total` on any other reservation is refused by name (`422 unsupported_field`). `GET /v1/reservations/{id}` → `capabilities.canChangeStay` says whether it applies.  Supply at least one field; an empty body returns 422 rather than a 200 that changed nothing.  **Moving and re-dating in one call is one operation.** Send `listingId` together with `checkIn`/`checkOut` and it is applied as a single move, so the access code is re-issued once rather than twice.  ### Fields this endpoint deliberately does NOT accept  Each is rejected by name with the reason, never accepted and ignored:  | Field | Why | |---|---| | `guest` / `guestDetails` | Guest name, email and phone live on the guest record. The underlying command has no branch for them, so accepting them would return a success that changed nothing. | | `pricing` / `totalPrice` / `currency` | Repricing writes the price breakdown, the pricing row and a pricing-history entry. It belongs to its own endpoint. (The one exception is `total` in a Booking.com stay change, above.) | | `status` | Not a field. Cancelling, confirming and checking out are separate operations with materially different side effects — cancellation issues a credit refund and revokes access codes. | | `platform` | Immutable: it records where the booking actually originated. | | `notes` | `internal_notes` is an append-only audit trail the system writes on every change. |  **Availability is NOT checked for stays outside a PMS.** A date change that overlaps another booking will be written. Call `GET /v1/availability/{propertyId}` first if that matters.  `X-Account-Id` restricts the reservation (and a listing it is moved to) to one connected account. Returns `403 listing_inactive` when the reservation is on an inactive listing, or when a `listingId` move targets one; nothing is changed.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ReservationsApi.new
id = 56 # Integer | Internal Repull reservation ID.
reservation_update_request = Repull::ReservationUpdateRequest.new # ReservationUpdateRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  x_account_id: '126' # String | Restrict the request to one connected account (a Repull connection id, `GET /v1/connect` → `id`). A listing or reservation outside that account answers `404 not_found`. Omit it to act workspace-wide.
}

begin
  # Update a reservation
  result = api_instance.update_reservation(id, reservation_update_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->update_reservation: #{e}"
end
```

#### Using the update_reservation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReservationUpdateResponse>, Integer, Hash)> update_reservation_with_http_info(id, reservation_update_request, opts)

```ruby
begin
  # Update a reservation
  data, status_code, headers = api_instance.update_reservation_with_http_info(id, reservation_update_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReservationUpdateResponse>
rescue Repull::ApiError => e
  puts "Error when calling ReservationsApi->update_reservation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Internal Repull reservation ID. |  |
| **reservation_update_request** | [**ReservationUpdateRequest**](ReservationUpdateRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **x_account_id** | **String** | Restrict the request to one connected account (a Repull connection id, &#x60;GET /v1/connect&#x60; → &#x60;id&#x60;). A listing or reservation outside that account answers &#x60;404 not_found&#x60;. Omit it to act workspace-wide. | [optional] |

### Return type

[**ReservationUpdateResponse**](ReservationUpdateResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json

