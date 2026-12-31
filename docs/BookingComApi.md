# Repull::BookingComApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**acknowledge_booking_reservations**](BookingComApi.md#acknowledge_booking_reservations) | **POST** /v1/channels/booking/reservations | Acknowledge Booking.com reservations |
| [**add_booking_listing_photos**](BookingComApi.md#add_booking_listing_photos) | **POST** /v1/channels/booking/listings/{id}/photos | Add photos to Booking.com |
| [**booking_property_action**](BookingComApi.md#booking_property_action) | **POST** /v1/channels/booking/properties/{id} | Take a property off sale / put it back, or open / close it (unlist/relist/open/close) |
| [**booking_setup**](BookingComApi.md#booking_setup) | **POST** /v1/channels/booking/setup | Booking.com property setup actions |
| [**bulk_update_booking_host_profile**](BookingComApi.md#bulk_update_booking_host_profile) | **PUT** /v1/channels/booking/host-profile | Set the Booking.com host profile on many properties |
| [**create_booking_webhook**](BookingComApi.md#create_booking_webhook) | **POST** /v1/channels/booking/webhooks | Subscribe to a Booking.com notification |
| [**delete_booking_host_photo**](BookingComApi.md#delete_booking_host_photo) | **DELETE** /v1/channels/booking/properties/{id}/host-profile/photo | Remove a Booking.com host photo or company logo |
| [**delete_booking_listing_photos**](BookingComApi.md#delete_booking_listing_photos) | **DELETE** /v1/channels/booking/listings/{id}/photos | Delete Booking.com photos |
| [**delete_booking_webhook**](BookingComApi.md#delete_booking_webhook) | **DELETE** /v1/channels/booking/webhooks | Unsubscribe from a Booking.com notification |
| [**get_booking_availability**](BookingComApi.md#get_booking_availability) | **GET** /v1/channels/booking/availability | Read current Booking.com rates/availability/restrictions |
| [**get_booking_charges**](BookingComApi.md#get_booking_charges) | **GET** /v1/channels/booking/charges | Get Booking.com charges |
| [**get_booking_content**](BookingComApi.md#get_booking_content) | **GET** /v1/channels/booking/content | Get Booking.com content |
| [**get_booking_host_profile**](BookingComApi.md#get_booking_host_profile) | **GET** /v1/channels/booking/properties/{id}/host-profile | Get a Booking.com property&#39;s host profile |
| [**get_booking_listing_details**](BookingComApi.md#get_booking_listing_details) | **GET** /v1/channels/booking/listings/{id}/details | Get the Booking.com room details |
| [**get_booking_listing_pricing**](BookingComApi.md#get_booking_listing_pricing) | **GET** /v1/channels/booking/listings/{id}/pricing | Get Booking.com pricing for a listing |
| [**get_booking_listing_quality**](BookingComApi.md#get_booking_listing_quality) | **GET** /v1/channels/booking/listings/{id}/quality | Get Booking.com listing quality |
| [**get_booking_listing_rooms**](BookingComApi.md#get_booking_listing_rooms) | **GET** /v1/channels/booking/listings/{id}/rooms | Get the Booking.com rooms |
| [**get_booking_property**](BookingComApi.md#get_booking_property) | **GET** /v1/channels/booking/properties/{id} | Get Booking.com connection for a listing |
| [**get_booking_room**](BookingComApi.md#get_booking_room) | **GET** /v1/channels/booking/properties/{id}/rooms/{roomId} | Get a Booking.com room&#39;s occupancy and bathrooms |
| [**list_booking_conversations**](BookingComApi.md#list_booking_conversations) | **GET** /v1/channels/booking/messaging | List Booking.com conversations |
| [**list_booking_listing_photos**](BookingComApi.md#list_booking_listing_photos) | **GET** /v1/channels/booking/listings/{id}/photos | List the Booking.com photos |
| [**list_booking_properties**](BookingComApi.md#list_booking_properties) | **GET** /v1/channels/booking/properties | List Booking.com properties |
| [**list_booking_property_rooms**](BookingComApi.md#list_booking_property_rooms) | **GET** /v1/channels/booking/properties/{id}/rooms | List Booking.com rooms + rate-plan ids for a listing |
| [**list_booking_reservations**](BookingComApi.md#list_booking_reservations) | **GET** /v1/channels/booking/reservations | List Booking.com reservations |
| [**list_booking_reviews**](BookingComApi.md#list_booking_reviews) | **GET** /v1/channels/booking/reviews | List Booking.com reviews |
| [**list_booking_room_names**](BookingComApi.md#list_booking_room_names) | **GET** /v1/channels/booking/properties/{id}/rooms/{roomId}/names | List the names a Booking.com room can take |
| [**list_booking_transactions**](BookingComApi.md#list_booking_transactions) | **GET** /v1/channels/booking/transactions | List Booking.com transactions (settlement ledger) |
| [**list_booking_webhooks**](BookingComApi.md#list_booking_webhooks) | **GET** /v1/channels/booking/webhooks | List Booking.com webhook subscriptions |
| [**map_booking_room**](BookingComApi.md#map_booking_room) | **POST** /v1/channels/booking/listings/map | Map a Booking.com room to a Repull listing |
| [**rename_booking_property**](BookingComApi.md#rename_booking_property) | **PATCH** /v1/channels/booking/properties/{id} | Rename a Booking.com property |
| [**rename_booking_room**](BookingComApi.md#rename_booking_room) | **PATCH** /v1/channels/booking/properties/{id}/rooms/{roomId} | Change a Booking.com room: name, occupancy, bathrooms |
| [**reorder_booking_listing_photos**](BookingComApi.md#reorder_booking_listing_photos) | **PUT** /v1/channels/booking/listings/{id}/photos/order | Reorder the Booking.com photos |
| [**reply_booking_review**](BookingComApi.md#reply_booking_review) | **POST** /v1/channels/booking/reviews | Reply to Booking.com review |
| [**send_booking_message**](BookingComApi.md#send_booking_message) | **POST** /v1/channels/booking/messaging | Send Booking.com message |
| [**set_booking_listing_cover_photo**](BookingComApi.md#set_booking_listing_cover_photo) | **PUT** /v1/channels/booking/listings/{id}/photos/cover | Set the Booking.com cover photo |
| [**update_booking_availability**](BookingComApi.md#update_booking_availability) | **PUT** /v1/channels/booking/availability | Update Booking.com rates/availability |
| [**update_booking_charges**](BookingComApi.md#update_booking_charges) | **PUT** /v1/channels/booking/charges | Set Booking.com charges |
| [**update_booking_content**](BookingComApi.md#update_booking_content) | **POST** /v1/channels/booking/content | Update Booking.com content |
| [**update_booking_host_profile**](BookingComApi.md#update_booking_host_profile) | **PUT** /v1/channels/booking/properties/{id}/host-profile | Set a Booking.com property&#39;s host profile |
| [**update_booking_listing_details**](BookingComApi.md#update_booking_listing_details) | **PUT** /v1/channels/booking/listings/{id}/details | Set the Booking.com room size and floors |
| [**update_booking_listing_photo**](BookingComApi.md#update_booking_listing_photo) | **PATCH** /v1/channels/booking/listings/{id}/photos | Update a Booking.com photo |
| [**update_booking_listing_pricing**](BookingComApi.md#update_booking_listing_pricing) | **PUT** /v1/channels/booking/listings/{id}/pricing | Update Booking.com pricing for a listing |
| [**update_booking_listing_rooms**](BookingComApi.md#update_booking_listing_rooms) | **PUT** /v1/channels/booking/listings/{id}/rooms | Set the Booking.com rooms |
| [**upload_booking_host_photo**](BookingComApi.md#upload_booking_host_photo) | **PUT** /v1/channels/booking/properties/{id}/host-profile/photo | Upload a Booking.com host photo or company logo |


## acknowledge_booking_reservations

> acknowledge_booking_reservations(acknowledge_booking_reservations_request)

Acknowledge Booking.com reservations

Acknowledge one or more reservations so Booking.com removes them from the `new` queue. The body carries `reservation_ids` (non-empty array). Acknowledge only after you have durably persisted each reservation.  Only reservations that belong to this workspace can be acknowledged. If any id in `reservation_ids` is not one of this workspace's Booking.com reservations (`confirmationCode` on `GET /v1/reservations?platform=booking`), nothing is acknowledged and the response is `404 not_found` naming those ids in `reservation_ids`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
acknowledge_booking_reservations_request = Repull::AcknowledgeBookingReservationsRequest.new({reservation_ids: ['reservation_ids_example']}) # AcknowledgeBookingReservationsRequest | 

begin
  # Acknowledge Booking.com reservations
  api_instance.acknowledge_booking_reservations(acknowledge_booking_reservations_request)
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->acknowledge_booking_reservations: #{e}"
end
```

#### Using the acknowledge_booking_reservations_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> acknowledge_booking_reservations_with_http_info(acknowledge_booking_reservations_request)

```ruby
begin
  # Acknowledge Booking.com reservations
  data, status_code, headers = api_instance.acknowledge_booking_reservations_with_http_info(acknowledge_booking_reservations_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->acknowledge_booking_reservations_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **acknowledge_booking_reservations_request** | [**AcknowledgeBookingReservationsRequest**](AcknowledgeBookingReservationsRequest.md) |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## add_booking_listing_photos

> <AddBookingListingPhotos201Response> add_booking_listing_photos(id, add_booking_listing_photos_request, opts)

Add photos to Booking.com

Add 1–20 photos from hosted http(s) image URLs (JPEG or PNG) Booking.com downloads, each with optional `tag_ids`. Booking.com processes them in the background (seconds to minutes); they then appear in `GET …/photos`. Put one in this listing's room gallery with `PATCH …/photos` `{ photo_id, room_gallery: true }`, make it the main photo with `PUT …/photos/cover`, move it with `PUT …/photos/order`.  Booking.com photos have no caption and Booking.com takes no image data: `caption` and `image` are refused with `422` naming the field.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
add_booking_listing_photos_request = Repull::AddBookingListingPhotosRequest.new({photos: [Repull::AddBookingListingPhotosRequestPhotosInner.new({url: 'url_example'})]}) # AddBookingListingPhotosRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Add photos to Booking.com
  result = api_instance.add_booking_listing_photos(id, add_booking_listing_photos_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->add_booking_listing_photos: #{e}"
end
```

#### Using the add_booking_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AddBookingListingPhotos201Response>, Integer, Hash)> add_booking_listing_photos_with_http_info(id, add_booking_listing_photos_request, opts)

```ruby
begin
  # Add photos to Booking.com
  data, status_code, headers = api_instance.add_booking_listing_photos_with_http_info(id, add_booking_listing_photos_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AddBookingListingPhotos201Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->add_booking_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **add_booking_listing_photos_request** | [**AddBookingListingPhotosRequest**](AddBookingListingPhotosRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**AddBookingListingPhotos201Response**](AddBookingListingPhotos201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## booking_property_action

> <BookingPropertyActionResponse> booking_property_action(id, booking_property_action_request, opts)

Take a property off sale / put it back, or open / close it (unlist/relist/open/close)

Stop this listing's Booking.com property being sold, or start it again. `id` is a **Repull listing id**, not a Booking.com hotel id, as on the GET.  **Booking.com has no unlist, so this is an availability write.** Airbnb has a real deactivate; Booking.com does not. `unlist` closes the mapped room across the whole forward window, so the property stops selling. `relist` is not its mirror image: it re-syncs the true calendar, so dates that are genuinely blocked (a reservation, an owner stay) stay blocked and only the closure `unlist` wrote lifts. Re-opening everything would sell dates that are not for sale.  **Which property gets closed.** A listing can be mapped to more than one Booking.com property — the same unit re-listed under a new property keeps its old mapping, and workspaces routinely sit on five or six. With exactly one, send nothing. With several, name one with `hotelId` (or `?hotel_id=`); omit it and the request is refused with **`409 ambiguous_booking_mapping`** listing the candidates, and nothing is written. That refusal matters more here than on a publish: writing content into the wrong property is recoverable, closing the wrong property's availability takes real inventory off sale while the property you meant keeps selling. Naming a property this listing is not mapped to is a `404` that names the ones it is.  **This does not change the listing in Repull.** `active` — what Repull bills and serves — is untouched by both actions and is deliberately not echoed in the response, so the two ideas can never be read as one field. To take a listing off the market on every channel at once, use `POST /v1/listings/{id}/offline`.  **Opening and closing the property on Booking.com.** `open` runs Booking.com's readiness check and, only if it passes, opens the property. On a property that is not ready it changes nothing and answers **`422 booking_rejected`** with Booking.com's own reasons in `blockers` (for example \"Room 1234000701 does not have kitchen or kitchenette\"), so it is safe to ask. It opens a property Booking.com has in a build stage (`XML: Being built`, `XML: Ready to open`) or closed; an open property answers `changed: false`. `close` closes the property on Booking.com, with an optional `reason` (default `PROPERTY_NOT_AVAILABLE`). An inactive listing cannot be opened (`403 listing_inactive`), and neither can a property another inactive listing shares.  **When Repull opens a property by itself.** Repull opens a Booking.com property automatically only while every listing mapped to it is active. Keep a listing that is not ready inactive and its property is never opened; activate it and Repull opens the property, provided Booking.com's own readiness check passes. Activate with `POST /v1/listings/status` (or `PATCH /v1/listings/{id}`); its response has a `bookingProperties` entry per property saying whether it opened. Deactivating never closes a property that is already open — use `close` for that.  Any other action returns a structured `422` naming the ones that are supported. To push content use `POST /v1/listings/{id}/publish/booking`; to map rooms use `POST /v1/connect/booking/map-rooms`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.
booking_property_action_request = Repull::BookingPropertyActionRequest.new({action: 'action_example'}) # BookingPropertyActionRequest | 
opts = {
  hotel_id: 'hotel_id_example', # String | Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body's `hotelId`; the body wins when both are sent.
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Take a property off sale / put it back, or open / close it (unlist/relist/open/close)
  result = api_instance.booking_property_action(id, booking_property_action_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->booking_property_action: #{e}"
end
```

#### Using the booking_property_action_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingPropertyActionResponse>, Integer, Hash)> booking_property_action_with_http_info(id, booking_property_action_request, opts)

```ruby
begin
  # Take a property off sale / put it back, or open / close it (unlist/relist/open/close)
  data, status_code, headers = api_instance.booking_property_action_with_http_info(id, booking_property_action_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingPropertyActionResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->booking_property_action_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |
| **booking_property_action_request** | [**BookingPropertyActionRequest**](BookingPropertyActionRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;; the body wins when both are sent. | [optional] |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**BookingPropertyActionResponse**](BookingPropertyActionResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## booking_setup

> booking_setup(booking_setup_request)

Booking.com property setup actions

**Official Booking.com connection only (raw Booking.com data).** Every action uses Booking.com's own property management API, so it works only for properties on the official Booking.com connection. An action on a `property_id` connected through the Booking.com Extranet login answers `422 not_available_on_extranet`.  Action-router for putting a property onto Booking.com — including building one from nothing. Select the step with `action`.  ## Opening a property  - `create-property` — create a NEW Booking.com property for a Repull listing (`listing_id`). Creates the property, its first room with the listing's beds, a rate plan and the room-rate product that makes the room sellable (under the listing's cancellation policy), sets the contact and invoice details and the facilities, seeds availability and rates, syncs the calendar, then runs Booking.com's readiness check and reports what still blocks opening in `warnings`. Send `contact` (`name`, `email`, `phone` in international form); without it the workspace owner is used, and a workspace with no usable contact is refused before anything is created. The listing's cleaning fee and pet fee are copied to the property as Booking.com charges (a pet fee only when the listing allows pets); send `copy_fees: false` to create it without them and set its charges yourself with `PUT /v1/channels/booking/charges` — later publishes then leave its charges alone. Returns 201.    **Full setup in one call.** `create-property` also takes `name`, `property_category`, `occupancy` (max guests / adults / children, bedrooms, beds, bathrooms and the bathroom layout), `rooms` (rooms and beds), `advance_booking` (`min_hours`, `max_days`), `pricing_type` (+ `max_occupancy` for `rlo`) and `accepted_payment_types`. Everything is checked before anything is created. Occupancy, rooms and the advance booking window are saved on the listing first, so the room is built from them and every later publish keeps them. Booking.com takes these in separate calls, so the answer lists each one in `steps` (`listing_content`, `property`, `contacts`, `invoice_details`, `accepted_payment_types`, `room`, `bathrooms`, `rate_plan`, `room_rate`, `pricing_type`, `calendar`, `advance_booking`, `open`) with `ok` and Booking.com's reason when it refused. A step that fails after the property exists does not undo it: it is listed with `ok: false` and in `warnings`, and can be retried on its own (`PATCH …/rooms/{roomId}`, `PATCH …/rate-plans/{ratePlanId}`, `POST /v1/channels/booking/content`, `PUT /v1/listings/{id}/content` + publish). Payments by Booking.com cannot be switched off through any Booking.com API — only in the Extranet or by your Booking.com account manager. - `add-room` — add another room type (and its sellable product) to a property (`listing_id`, `property_id`). Returns 201. - `add-unit` — raise the number of identical units on an existing room (`listing_id`, `property_id`, `room_id`). - `advance` — run Booking.com's readiness check for a property (`property_id`) and, when it passes, open it. Returns `checked`, `opened`, `sellable` and `blockers` — Booking.com's own reasons it cannot open yet.  ## Account and policy steps  - `create-legal-entity` — register a legal entity directly (returns 201). Not normally needed: see the legal-entity rules below. Repull records that this workspace created it. - `check-legal-status` — the status of one of this workspace's own legal entities (`leid`): one it created through Repull (`create-legal-entity`, or the one `create-property` registered), or one its Booking.com properties already run under. Returns `{ action, legalEntityId, legalEntity }`, `legalEntity` being Booking.com's legal details for it. Any other id answers `404 not_found`, the same as an unknown id: a legal entity's details are readable for any id on the connectivity-provider credentials every workspace shares, so Repull shows them only to the workspace that owns the entity. - `check-readiness` — whether a property is ready to open (`property_id`): `ready` and `blockers`, without trying to open it. - `open-property` — open the property for sale (`property_id`). Refused with `422 booking_rejected` naming the blockers when it is not ready. - `set-contacts` — set property contacts (`property_id`, `contacts` in Booking.com's Contacts API shape; at most one carries the `general` profile). - `set-policies` — add a cancellation policy (`property_id`, `policyCode`, optional `prepaymentRequired`). House rules, pets, children and the damage deposit are `POST /v1/channels/booking/content` with `type: \"settings\"`.  ## Three things about Booking.com that cost real money  **A newly created property is NOT sellable.** Booking.com opens it only when its readiness check passes, and the check names what is missing — a main photo still processing, no availability, a licence the region requires. The response always reports `status: \"being_built\"` and `sellable: false`, never a guess, with the reasons in `warnings`. Resolve them, then `advance`.  **A room with no ACTIVE rate plan is invisible.** Booking only renders rooms that have at least one active product linkage (room × rate plan). A room can be created successfully, return a `roomId`, and never appear on the property page. If `rateId` comes back `null` from `create-property` or `add-room`, that is exactly what happened: create a rate plan with `POST /v1/listings/{id}/rate-plans` (or reactivate one with `PATCH /v1/listings/{id}/rate-plans/{ratePlanId}` `{\"active\": true}`), then add the room again. More rate plans (non-refundable, breakfast, a derived discount) are created the same way.  **Room names are Booking.com's.** Travellers see one of Booking.com's standard names (\"Two-Bedroom Apartment\"), chosen from the listing's bedrooms. The listing's own name is kept as the operator-side reference, never shown to guests.  ## The legal entity is resolved, not asked for  A property is created against the legal entity Booking.com contracts with, invoices and pays. You do not normally send one:  1. If this workspace already creates properties under a legal entity, that one is reused. A second is never registered. 2. If it has none and the request carries `legal_entity` (`company_name`, `legal_contact_name`, `legal_contact_email`), one is registered and used. Booking.com emails the legal contact a contract; creation only succeeds once it is signed. 3. If it has none and no `legal_entity`, the request is refused with `422 legal_entity_required` naming the fields — a contracted company is never invented.  `legal_entity_id` overrides all of that. An id that already carries another workspace's properties is refused with `403 legal_entity_not_yours` before anything is created.  ## What you do not control  Properties are created against Booking's **production** target only. A test-target property cannot be sold through and there is no route back from one, so `target` is not a parameter — sending it changes nothing.  The property category comes from `property_category`, else the listing's existing Booking.com property, else the listing's property type (Apartment when it has none; Holiday home, Villa or Chalet when it says so). The initial room count is 1. Latitude and longitude come from the listing and are adjusted slightly to clear Booking.com's duplicate detection — send the property's true position on the listing and do not pre-adjust it yourself.  The property name comes from `name`, else the listing's guest title. Check-in/check-out times, capacity and price come from the listing; the currency is `currency`, else the listing's (see Currencies across channels: https://repull.dev/docs/currencies). Its postal code is taken from the listing's own `postalCode`; when the listing has none, it falls back to a connected Airbnb listing. A listing with neither is created without a postal code, so set `postalCode` on the listing first.  ## Guards  Every action that takes a `property_id` requires a property connected to this workspace; any other id returns `404 not_found`. Every action that takes a `listing_id` requires a listing in this workspace; any other id returns `404 not_found`.  `create-property` refuses a listing with no coordinates (`422 missing_coordinates`) before anything is created — creating a Booking.com property cannot be undone.  `create-property` is subject to the same published-listing gate as the dashboard: no plan, or the plan's listing limit reached, returns `403 billing_error` with `used` and `limit`, and nothing is created.  Returns `403 listing_inactive` when the listing — or any listing mapped to the Booking.com property — is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  If a property is created and a later step fails, the response is `422 booking_create_partial` carrying `property_id`. The property EXISTS. Do not retry `create-property`, which would open a second one — continue with `add-room` and `advance`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
booking_setup_request = Repull::BookingSetupRequest.new({action: 'create-property'}) # BookingSetupRequest | 

begin
  # Booking.com property setup actions
  api_instance.booking_setup(booking_setup_request)
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->booking_setup: #{e}"
end
```

#### Using the booking_setup_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> booking_setup_with_http_info(booking_setup_request)

```ruby
begin
  # Booking.com property setup actions
  data, status_code, headers = api_instance.booking_setup_with_http_info(booking_setup_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->booking_setup_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **booking_setup_request** | [**BookingSetupRequest**](BookingSetupRequest.md) |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## bulk_update_booking_host_profile

> <BookingHostProfileBulkResponse> bulk_update_booking_host_profile(booking_host_profile_bulk_update)

Set the Booking.com host profile on many properties

Apply one host profile to several Booking.com properties, or to all of them, in one call. The body takes the same fields as `PUT /v1/channels/booking/properties/{id}/host-profile` (left-out fields stay as they are), plus exactly one of:  - `propertyIds`: Booking.com hotel ids (`hotelId` in `GET /v1/channels/booking/properties`); - `listingIds`: Repull listing ids, each resolved to its property; - `all: true`: every Booking.com property connected to this workspace.  Booking.com takes host profiles one property at a time, so Repull works on the properties in parallel and answers once all are done, with one result per property: `applied` (with `changed`, the parts written; `[]` when the property already matched), `failed` (with `errors`, Booking.com's reasons and request ids, and `changed`, what did land) or `skipped` (under `all: true`, a property Repull cannot change through the API: one connected through the Extranet login, or one with an inactive listing; `reason` says which). A property you named that cannot be changed is `failed`, not `skipped`.  The call is idempotent: running it again sends only what still differs, so it is safe to retry after a timeout or to rerun after fixing a failed property. `photoUrl` is downloaded once and uploaded to every property; a bad URL is refused (`422 photo_fetch_failed`) before any property is touched. Invalid fields are refused the same way.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
booking_host_profile_bulk_update = Repull::BookingHostProfileBulkUpdate.new # BookingHostProfileBulkUpdate | 

begin
  # Set the Booking.com host profile on many properties
  result = api_instance.bulk_update_booking_host_profile(booking_host_profile_bulk_update)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->bulk_update_booking_host_profile: #{e}"
end
```

#### Using the bulk_update_booking_host_profile_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingHostProfileBulkResponse>, Integer, Hash)> bulk_update_booking_host_profile_with_http_info(booking_host_profile_bulk_update)

```ruby
begin
  # Set the Booking.com host profile on many properties
  data, status_code, headers = api_instance.bulk_update_booking_host_profile_with_http_info(booking_host_profile_bulk_update)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingHostProfileBulkResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->bulk_update_booking_host_profile_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **booking_host_profile_bulk_update** | [**BookingHostProfileBulkUpdate**](BookingHostProfileBulkUpdate.md) |  |  |

### Return type

[**BookingHostProfileBulkResponse**](BookingHostProfileBulkResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_booking_webhook

> create_booking_webhook(create_booking_webhook_request)

Subscribe to a Booking.com notification

**Not available through the API — always returns `403 forbidden`.** Booking.com notification subscriptions belong to the Repull platform account that every workspace shares: they are per notification type, not per property, so reading or changing them would affect every workspace. Booking.com events for your own properties are delivered through Repull webhooks — subscribe with `POST /v1/webhooks`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
create_booking_webhook_request = Repull::CreateBookingWebhookRequest.new({notification_type: 'notification_type_example', callback_url: 'callback_url_example'}) # CreateBookingWebhookRequest | 

begin
  # Subscribe to a Booking.com notification
  api_instance.create_booking_webhook(create_booking_webhook_request)
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->create_booking_webhook: #{e}"
end
```

#### Using the create_booking_webhook_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> create_booking_webhook_with_http_info(create_booking_webhook_request)

```ruby
begin
  # Subscribe to a Booking.com notification
  data, status_code, headers = api_instance.create_booking_webhook_with_http_info(create_booking_webhook_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->create_booking_webhook_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **create_booking_webhook_request** | [**CreateBookingWebhookRequest**](CreateBookingWebhookRequest.md) |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## delete_booking_host_photo

> <BookingHostPhotoResponse> delete_booking_host_photo(id, opts)

Remove a Booking.com host photo or company logo

Remove the host photo or company logo from one Booking.com property's host profile. Nothing else in the profile changes. Removing a photo that is not there changes nothing (`changed: []`).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property.
}

begin
  # Remove a Booking.com host photo or company logo
  result = api_instance.delete_booking_host_photo(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->delete_booking_host_photo: #{e}"
end
```

#### Using the delete_booking_host_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingHostPhotoResponse>, Integer, Hash)> delete_booking_host_photo_with_http_info(id, opts)

```ruby
begin
  # Remove a Booking.com host photo or company logo
  data, status_code, headers = api_instance.delete_booking_host_photo_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingHostPhotoResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->delete_booking_host_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. | [optional] |

### Return type

[**BookingHostPhotoResponse**](BookingHostPhotoResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## delete_booking_listing_photos

> <DeleteBookingListingPhotos200Response> delete_booking_listing_photos(id, photo_id, opts)

Delete Booking.com photos

Delete photos by `photoId` (comma-separated for several). A photo is deleted from the PROPERTY, so from every room's gallery too. Every id is checked first: one that is not on the property refuses the whole call with `404` and nothing is deleted. Booking.com refuses to delete the main photo while the property is open — set another one with `PUT …/photos/cover` first. Each photo is reported; some refused is `200` with `errors`, all refused is `422 booking_rejected`.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
photo_id = 'k3X5bSaBQFQ' # String | The `id` of the photo to delete (comma-separated for several).
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Delete Booking.com photos
  result = api_instance.delete_booking_listing_photos(id, photo_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->delete_booking_listing_photos: #{e}"
end
```

#### Using the delete_booking_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<DeleteBookingListingPhotos200Response>, Integer, Hash)> delete_booking_listing_photos_with_http_info(id, photo_id, opts)

```ruby
begin
  # Delete Booking.com photos
  data, status_code, headers = api_instance.delete_booking_listing_photos_with_http_info(id, photo_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <DeleteBookingListingPhotos200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->delete_booking_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **photo_id** | **String** | The &#x60;id&#x60; of the photo to delete (comma-separated for several). |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**DeleteBookingListingPhotos200Response**](DeleteBookingListingPhotos200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## delete_booking_webhook

> delete_booking_webhook(notification_type)

Unsubscribe from a Booking.com notification

**Not available through the API — always returns `403 forbidden`.** Booking.com notification subscriptions belong to the Repull platform account that every workspace shares: they are per notification type, not per property, so reading or changing them would affect every workspace. Booking.com events for your own properties are delivered through Repull webhooks — subscribe with `POST /v1/webhooks`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
notification_type = 'notification_type_example' # String | Booking.com CNS notification type to unsubscribe.

begin
  # Unsubscribe from a Booking.com notification
  api_instance.delete_booking_webhook(notification_type)
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->delete_booking_webhook: #{e}"
end
```

#### Using the delete_booking_webhook_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> delete_booking_webhook_with_http_info(notification_type)

```ruby
begin
  # Unsubscribe from a Booking.com notification
  data, status_code, headers = api_instance.delete_booking_webhook_with_http_info(notification_type)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->delete_booking_webhook_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **notification_type** | **String** | Booking.com CNS notification type to unsubscribe. |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_availability

> <BookingAvailabilityStateResponse> get_booking_availability(property_id, opts)

Read current Booking.com rates/availability/restrictions

**Deprecated** — use `GET /v1/availability?listing_ids=…&source=channel`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#booking-availability). It is removed only once no one calls it.  **Official Booking.com connection only (raw Booking.com data).** This reads Booking.com's own rates and availability API, so it answers only for properties on the official Booking.com connection. To read a listing's calendar on any channel and connection type, use `GET /v1/availability/{propertyId}`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Read the current rate, availability, and restriction state for a Booking.com property so you can reconcile before writing with the PUT on this path. Keyed by `property_id` (the Booking hotel id), symmetric with the PUT.  Proxies Booking's `getRoomRateAvailability` — the returned fields (price, rooms-to-sell, min/max stay, closed-to-arrival/departure, stop-sell) are whatever Booking.com emits for the window. `number_of_days` can be up to 366: Booking.com answers at most 31 days per read, so a longer window is read in 31-day pieces and merged into one answer. A listing-id-keyed equivalent is available at `GET /v1/channels/booking/listings/{id}/pricing`.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
property_id = 'property_id_example' # String | Booking.com hotel/property id.
opts = {
  start_date: Date.parse('2013-10-20'), # Date | Window start (ISO YYYY-MM-DD). Without it the window starts today.
  number_of_days: 56, # Integer | Window length in days, 1 to 366. Booking.com itself answers at most 31 days per read: a longer window is read in consecutive 31-day Booking.com calls and merged, so `result` has every night of it in the same shape as a short read (each room once, its nights in date order). More than 366 returns `400 invalid_params`.
  room_id: 'room_id_example', # String | Restrict to a single Booking.com room id.
  room_level: true # Boolean | Defaults to `true`: availability per room, which is how Booking.com keeps inventory. Send `false` for the per-rate read — its `roomsToSell` is often 0 for rooms that are on sale.
}

begin
  # Read current Booking.com rates/availability/restrictions
  result = api_instance.get_booking_availability(property_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_availability: #{e}"
end
```

#### Using the get_booking_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingAvailabilityStateResponse>, Integer, Hash)> get_booking_availability_with_http_info(property_id, opts)

```ruby
begin
  # Read current Booking.com rates/availability/restrictions
  data, status_code, headers = api_instance.get_booking_availability_with_http_info(property_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingAvailabilityStateResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Booking.com hotel/property id. |  |
| **start_date** | **Date** | Window start (ISO YYYY-MM-DD). Without it the window starts today. | [optional] |
| **number_of_days** | **Integer** | Window length in days, 1 to 366. Booking.com itself answers at most 31 days per read: a longer window is read in consecutive 31-day Booking.com calls and merged, so &#x60;result&#x60; has every night of it in the same shape as a short read (each room once, its nights in date order). More than 366 returns &#x60;400 invalid_params&#x60;. | [optional] |
| **room_id** | **String** | Restrict to a single Booking.com room id. | [optional] |
| **room_level** | **Boolean** | Defaults to &#x60;true&#x60;: availability per room, which is how Booking.com keeps inventory. Send &#x60;false&#x60; for the per-rate read — its &#x60;roomsToSell&#x60; is often 0 for rooms that are on sale. | [optional] |

### Return type

[**BookingAvailabilityStateResponse**](BookingAvailabilityStateResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_charges

> <GetBookingCharges200Response> get_booking_charges(property_id)

Get Booking.com charges

**Official Booking.com connection only (raw Booking.com data).** This reads Booking.com's own charges API, which is available only on the official Booking.com connection; there is no unified equivalent. What a guest was charged on a stay is in the reservation's price breakdown on `GET /v1/reservations/{id}`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Fetch the extra-charge set (cleaning fee, resort fee, city tax, etc.) configured for a Booking.com property. Pass the Booking.com `property_id` as a query param — required.  The answer is Booking.com's envelope as before (`data.propertyCharges`, `data.roomCharges`, `errors`, `warnings`, `meta`) with `data.propertyId` and `data.currency` added: the property's Booking.com currency, in which every fixed `amount.value` is charged (`null` when Booking.com has not reported it yet). Each charge keeps Booking.com's structure (`chargeKey` + `chargePeriods`), so one read here can be sent back to `PUT` as is.  A property whose access Booking.com withdrew (Booking.com 403, code 497 \"Authorization error\") answers `403 connection_reauth_required`: reconnect it with `POST /v1/connect/booking`; retrying will not help.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
property_id = 'property_id_example' # String | Booking.com hotel/property id.

begin
  # Get Booking.com charges
  result = api_instance.get_booking_charges(property_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_charges: #{e}"
end
```

#### Using the get_booking_charges_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetBookingCharges200Response>, Integer, Hash)> get_booking_charges_with_http_info(property_id)

```ruby
begin
  # Get Booking.com charges
  data, status_code, headers = api_instance.get_booking_charges_with_http_info(property_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetBookingCharges200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_charges_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Booking.com hotel/property id. |  |

### Return type

[**GetBookingCharges200Response**](GetBookingCharges200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_content

> <BookingContentResponse> get_booking_content(property_id, opts)

Get Booking.com content

Read one kind of content for a Booking.com property, straight from Booking.com.  | `type` | What it is | |---|---| | `photos` | The property's photos, across every page of Booking.com's photo list (if Repull has to stop early the answer says `truncated: true` with `truncatedReason`). Add `room_id` to read one room's gallery. To delete photos, set the order, the main photo or tags, use `/v1/channels/booking/listings/{id}/photos` (and `/photos/order`, `/photos/cover`), the same photo routes Airbnb and Vrbo have. | | `facilities` | Property facilities, or a room's with `room_id`. `GET` returns Booking.com's id with `name` — Booking.com's own name for it (`PARKING`, `WIRELESS_LAN`), from its Facilities meta list — and `category: null` (Booking.com's official API has no facility categories). Write back with the ids. | | `description` | The property description. Booking.com rewrites what you send into its own multilingual copy; allow about 3 hours to appear. | | `settings` | House rules, pets, children, damage deposit, invoice recipient, booking model. | | `policies` | Cancellation and prepayment policies. | | `licences` | The region's licence rules and the licence on file. | | `checkin_methods` | How guests get in (holiday homes). | | `contacts` | Who Booking.com contacts about the property. |  `amenities` is accepted as another name for `facilities`, and `descriptions` for `description`.  **Properties connected through the Booking.com Extranet login.** Booking.com's content API does not answer for them, so `facilities` and `policies` come from what Repull reads off the Extranet once a day, in the same shape, with `source: \"extranet\"` and `readAt`. Facilities list only what is present, with each one's `name` and `category`; `room_id` returns that room's amenities. Policies add each policy's `name`, `prepaymentDescription`, `nonRefundable` and the `ratePlans` that use it (`policyCode` is null), and the response adds `rules`: check-in and check-out times, house rules, children, age limit, internet, parking, damage deposit, extra charges, accepted cards and how guests get in. Other types, and every write, answer `422 not_available_on_extranet`; before the first read, `409 content_not_synced`. Neither means the connection needs reconnecting.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
property_id = 'property_id_example' # String | Booking.com property id.
opts = {
  type: 'photos', # String | Which content to read.
  room_id: 'room_id_example' # String | A Booking.com room id, for `photos`, `facilities` and `licences`.
}

begin
  # Get Booking.com content
  result = api_instance.get_booking_content(property_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_content: #{e}"
end
```

#### Using the get_booking_content_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingContentResponse>, Integer, Hash)> get_booking_content_with_http_info(property_id, opts)

```ruby
begin
  # Get Booking.com content
  data, status_code, headers = api_instance.get_booking_content_with_http_info(property_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingContentResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_content_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Booking.com property id. |  |
| **type** | **String** | Which content to read. | [optional][default to &#39;photos&#39;] |
| **room_id** | **String** | A Booking.com room id, for &#x60;photos&#x60;, &#x60;facilities&#x60; and &#x60;licences&#x60;. | [optional] |

### Return type

[**BookingContentResponse**](BookingContentResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_host_profile

> <GetBookingHostProfile200Response> get_booking_host_profile(id, opts)

Get a Booking.com property's host profile

Read the host profile Booking.com shows on the property page, live from Booking.com: the host or company name, whether it is a company, whether the host lives on site, the built / renovated / renting-since dates, the host photo or logo, the languages spoken, and the host messages per language.  `messages` is keyed by message type, then by Booking.com language code: `aboutHost` (Booking.com's `owner_info`, \"about the host\" or \"about the company\"), `neighbourhood` (`neighborhood_info`), `welcome` (`welcome_message`) and `familyTips` (Booking.com family tips). The shape is the same as the `PUT` body, so a read can be edited and sent back.  A property with no host profile yet answers with `profileExists: false` and empty fields, not an error.  The trader (professional host) declaration is not part of any Booking.com connectivity API; it is set in the Booking.com Extranet.  Refusals: `403 listing_inactive`, `422 not_available_on_extranet` (property connected through the Extranet login), `403 insufficient_access` (Booking.com refused Repull access to the property).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The host profile of the Booking.com property this listing is published under.
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. A read without it uses the oldest mapping (the rest are in `otherHotelIds`); a write without it is refused with `409 ambiguous_booking_mapping`.
}

begin
  # Get a Booking.com property's host profile
  result = api_instance.get_booking_host_profile(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_host_profile: #{e}"
end
```

#### Using the get_booking_host_profile_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetBookingHostProfile200Response>, Integer, Hash)> get_booking_host_profile_with_http_info(id, opts)

```ruby
begin
  # Get a Booking.com property's host profile
  data, status_code, headers = api_instance.get_booking_host_profile_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetBookingHostProfile200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_host_profile_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The host profile of the Booking.com property this listing is published under. |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. A read without it uses the oldest mapping (the rest are in &#x60;otherHotelIds&#x60;); a write without it is refused with &#x60;409 ambiguous_booking_mapping&#x60;. | [optional] |

### Return type

[**GetBookingHostProfile200Response**](GetBookingHostProfile200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_listing_details

> <GetBookingListingDetails200Response> get_booking_listing_details(id, opts)

Get the Booking.com room details

The size (`interiorSize`, as on Vrbo) and the floors of the Booking.com room (unit) this listing is mapped to. Read live from Booking.com's Rooms API.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Get the Booking.com room details
  result = api_instance.get_booking_listing_details(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_listing_details: #{e}"
end
```

#### Using the get_booking_listing_details_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetBookingListingDetails200Response>, Integer, Hash)> get_booking_listing_details_with_http_info(id, opts)

```ruby
begin
  # Get the Booking.com room details
  data, status_code, headers = api_instance.get_booking_listing_details_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetBookingListingDetails200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_listing_details_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**GetBookingListingDetails200Response**](GetBookingListingDetails200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_listing_pricing

> <BookingPricingResponse> get_booking_listing_pricing(id, opts)

Get Booking.com pricing for a listing

Resolves the Repull listing id to its Booking.com `hotel_id` (via the room mapping the Connect flow records for the authenticated workspace), then proxies Booking's `getRoomRateAvailability` for the requested window. Pricing on Booking is per-room/per-rate-plan, so `room_id` and `room_level` flow through query params unchanged.  Mirrors the per-channel `/listings/{id}/pricing` shape used by Airbnb so SDK consumers can carry a Repull listing id across channels. `id` is a Repull listing id, never a Booking.com hotel id — the hotel-id surface is `/v1/channels/booking/availability`.  A listing can be published under several Booking.com properties. GET uses the oldest and reports the rest in `otherHotelIds`; PUT refuses with `409 ambiguous_booking_mapping` rather than push rates into a property it guessed at. `?hotel_id=` names the property explicitly for either.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. Resolved to a Booking.com hotel id via the workspace mapping.
opts = {
  start_date: Date.parse('2013-10-20'), # Date | 
  number_of_days: 56, # Integer | Window length in days, 1 to 366. Booking.com answers at most 31 days per read: a longer window is read in consecutive 31-day Booking.com calls and merged into one answer. More than 366 returns `400 invalid_params`.
  room_id: 'room_id_example', # String | 
  room_level: true, # Boolean | Defaults to `true`: availability per room, which is how Booking.com keeps inventory. Send `false` for the per-rate read — its `roomsToSell` is often 0 for rooms that are on sale.
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in `otherHotelIds`), while a write is refused with `409 ambiguous_booking_mapping` rather than guess. `GET /v1/channels/booking/properties` lists the valid ids.
}

begin
  # Get Booking.com pricing for a listing
  result = api_instance.get_booking_listing_pricing(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_listing_pricing: #{e}"
end
```

#### Using the get_booking_listing_pricing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingPricingResponse>, Integer, Hash)> get_booking_listing_pricing_with_http_info(id, opts)

```ruby
begin
  # Get Booking.com pricing for a listing
  data, status_code, headers = api_instance.get_booking_listing_pricing_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingPricingResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_listing_pricing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. Resolved to a Booking.com hotel id via the workspace mapping. |  |
| **start_date** | **Date** |  | [optional] |
| **number_of_days** | **Integer** | Window length in days, 1 to 366. Booking.com answers at most 31 days per read: a longer window is read in consecutive 31-day Booking.com calls and merged into one answer. More than 366 returns &#x60;400 invalid_params&#x60;. | [optional] |
| **room_id** | **String** |  | [optional] |
| **room_level** | **Boolean** | Defaults to &#x60;true&#x60;: availability per room, which is how Booking.com keeps inventory. Send &#x60;false&#x60; for the per-rate read — its &#x60;roomsToSell&#x60; is often 0 for rooms that are on sale. | [optional] |
| **hotel_id** | **String** | Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in &#x60;otherHotelIds&#x60;), while a write is refused with &#x60;409 ambiguous_booking_mapping&#x60; rather than guess. &#x60;GET /v1/channels/booking/properties&#x60; lists the valid ids. | [optional] |

### Return type

[**BookingPricingResponse**](BookingPricingResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_listing_quality

> <GetBookingListingQuality200Response> get_booking_listing_quality(id, opts)

Get Booking.com listing quality

The quality of the listing's Booking.com property in the shape Expedia's quality uses — `score` / `outOf` (Booking.com's page score, with the area average), `nextSteps` (the page-score steps not done yet, then Booking.com's opportunities in its priority order) and `subscores` (page score, quality rating, review score and work-friendly score as percentages) — plus Booking.com's full Property Scores and Opportunities answers. Read live, read-only.  When one of the two reads fails and the other answers, the answer is `200` with the failed part in `unavailable` and Booking.com's reason; when both fail it is the error (`403 insufficient_access` with Booking.com's reason, …) — never an empty answer.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Get Booking.com listing quality
  result = api_instance.get_booking_listing_quality(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_listing_quality: #{e}"
end
```

#### Using the get_booking_listing_quality_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetBookingListingQuality200Response>, Integer, Hash)> get_booking_listing_quality_with_http_info(id, opts)

```ruby
begin
  # Get Booking.com listing quality
  data, status_code, headers = api_instance.get_booking_listing_quality_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetBookingListingQuality200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_listing_quality_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**GetBookingListingQuality200Response**](GetBookingListingQuality200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_listing_rooms

> <GetBookingListingRooms200Response> get_booking_listing_rooms(id, opts)

Get the Booking.com rooms

The bedrooms and living rooms, with their beds, of the Booking.com room (unit) this listing is mapped to, in Airbnb's room fields (`roomNumber`, `roomType`, `beds[{type, quantity}]`) with Booking.com's own names next to them. Read live from Booking.com's Rooms API.  Bathrooms, occupancy and the room's name are on `GET /v1/channels/booking/properties/{id}/rooms/{roomId}`; the size and floors on `GET …/details`. A listing mapped to the property as a whole (not to a room) answers `404`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Get the Booking.com rooms
  result = api_instance.get_booking_listing_rooms(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_listing_rooms: #{e}"
end
```

#### Using the get_booking_listing_rooms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetBookingListingRooms200Response>, Integer, Hash)> get_booking_listing_rooms_with_http_info(id, opts)

```ruby
begin
  # Get the Booking.com rooms
  data, status_code, headers = api_instance.get_booking_listing_rooms_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetBookingListingRooms200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_listing_rooms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**GetBookingListingRooms200Response**](GetBookingListingRooms200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_property

> get_booking_property(id)

Get Booking.com connection for a listing

Return the Booking.com connection record(s) for a Repull listing — the linked Booking hotel id, sync flags, markup, sync category, suspension state, and the Booking room the mapping runs through.  `id` is a **Repull listing id**, not a Booking.com hotel id, despite the `properties` segment. (The hotel-id surface is `/v1/channels/booking/availability`.) The mapping is read from wherever the Connect flow recorded it — `listings_booking_rooms` for anything mapped through `POST /v1/connect/booking/map-rooms`, which is essentially every live mapping. A listing on a room of a property connected through the Booking.com Extranet login is returned the same way, as `GET /v1/channels/booking/properties` lists it (each row's `id` is then the Extranet connection's id).  An ARRAY, because one listing can be published under several Booking.com properties at once; `mappedVia` says which record carries each mapping. A listing with no Booking.com mapping returns 404, and the message says which id space the path takes.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.

begin
  # Get Booking.com connection for a listing
  api_instance.get_booking_property(id)
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_property: #{e}"
end
```

#### Using the get_booking_property_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> get_booking_property_with_http_info(id)

```ruby
begin
  # Get Booking.com connection for a listing
  data, status_code, headers = api_instance.get_booking_property_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_property_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_room

> <BookingRoomSettingsResponse> get_booking_room(id, room_id, opts)

Get a Booking.com room's occupancy and bathrooms

The room's max guests, adults, children and infants and its bathrooms, read live from Booking.com.  `id` is a **Repull listing id**; `roomId` is the Booking.com `roomId` from `GET /v1/channels/booking/properties/{id}/rooms`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.
room_id = 'room_id_example' # String | Booking.com room id.
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is on more than one property.
}

begin
  # Get a Booking.com room's occupancy and bathrooms
  result = api_instance.get_booking_room(id, room_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_room: #{e}"
end
```

#### Using the get_booking_room_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingRoomSettingsResponse>, Integer, Hash)> get_booking_room_with_http_info(id, room_id, opts)

```ruby
begin
  # Get a Booking.com room's occupancy and bathrooms
  data, status_code, headers = api_instance.get_booking_room_with_http_info(id, room_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingRoomSettingsResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->get_booking_room_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |
| **room_id** | **String** | Booking.com room id. |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is on more than one property. | [optional] |

### Return type

[**BookingRoomSettingsResponse**](BookingRoomSettingsResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_booking_conversations

> <Array<BookingConversation>> list_booking_conversations

List Booking.com conversations

**Official Booking.com connection only (raw Booking.com data).** This reads Booking.com's own messaging API, so it answers only for properties on the official Booking.com connection. To read guest messages from every channel and connection type, use `GET /v1/conversations` (`platform=booking` for Booking.com only) and `GET /v1/conversations/{id}/messages`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  List Booking.com guest conversations. Cursor-paginated. Use the messaging POST to send a reply.  Scoped to this workspace. With `property_id`, the property must be connected to this workspace — any other id returns `404 not_found`. Without it, only messages for this workspace's own Booking.com properties are returned.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new

begin
  # List Booking.com conversations
  result = api_instance.list_booking_conversations
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_conversations: #{e}"
end
```

#### Using the list_booking_conversations_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<Array<BookingConversation>>, Integer, Hash)> list_booking_conversations_with_http_info

```ruby
begin
  # List Booking.com conversations
  data, status_code, headers = api_instance.list_booking_conversations_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <Array<BookingConversation>>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_conversations_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**Array&lt;BookingConversation&gt;**](BookingConversation.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_booking_listing_photos

> <ListBookingListingPhotos200Response> list_booking_listing_photos(id, opts)

List the Booking.com photos

The photos of the listing's Booking.com property, every page of Booking.com's list, each with its tags, whether it is the main photo (`cover`), its position (`rank`) and whether it is in this listing's room gallery. Also the property gallery (order, main photo, smart ordering), the room gallery and Booking.com's tag list. Read live from Booking.com's Photo API.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # List the Booking.com photos
  result = api_instance.list_booking_listing_photos(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_listing_photos: #{e}"
end
```

#### Using the list_booking_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListBookingListingPhotos200Response>, Integer, Hash)> list_booking_listing_photos_with_http_info(id, opts)

```ruby
begin
  # List the Booking.com photos
  data, status_code, headers = api_instance.list_booking_listing_photos_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListBookingListingPhotos200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**ListBookingListingPhotos200Response**](ListBookingListingPhotos200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_booking_properties

> <Array<BookingProperty>> list_booking_properties(opts)

List Booking.com properties

List every Booking.com property this workspace holds. Each property is returned ONCE, with the Repull listings mapped under it.  A Booking.com property is a building; its rooms are what guests book, and each room is mapped to one Repull listing — so one property routinely carries many listings. `listings[].roomBookingId` is the Booking.com room id an ARI write takes.  A property whose rooms are not mapped yet is still listed, with `mappingStatus: \"unmapped\"` and an empty `listings` array. That is a real mid-onboarding state, not an error: finish `POST /v1/connect/booking/map-rooms` and the listings appear. Such a property used to be dropped silently, which made a mapped-but-unreadable workspace indistinguishable from one with no Booking connection at all.  Inactive listings are left out of `listings` unless `?status=inactive|all` asks for them; they then appear with identity fields only (`listingId`, `name`, `city`, `status`, `inactiveReason`, room). `mappingStatus` counts every mapped listing, inactive ones included, so a property whose listings are all inactive is still `mapped`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
opts = {
  status: 'active' # String | `active` (default) leaves inactive listings out. `inactive` returns only them and `all` returns both. An inactive listing comes back with identity fields only (ids, `name`, `city`, `status`, `inactiveReason`, its account), which is enough to show what can be activated. Every row carries `status`.
}

begin
  # List Booking.com properties
  result = api_instance.list_booking_properties(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_properties: #{e}"
end
```

#### Using the list_booking_properties_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<Array<BookingProperty>>, Integer, Hash)> list_booking_properties_with_http_info(opts)

```ruby
begin
  # List Booking.com properties
  data, status_code, headers = api_instance.list_booking_properties_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <Array<BookingProperty>>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_properties_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** | &#x60;active&#x60; (default) leaves inactive listings out. &#x60;inactive&#x60; returns only them and &#x60;all&#x60; returns both. An inactive listing comes back with identity fields only (ids, &#x60;name&#x60;, &#x60;city&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60;, its account), which is enough to show what can be activated. Every row carries &#x60;status&#x60;. | [optional][default to &#39;active&#39;] |

### Return type

[**Array&lt;BookingProperty&gt;**](BookingProperty.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_booking_property_rooms

> <BookingRoomsRatesResponse> list_booking_property_rooms(id, opts)

List Booking.com rooms + rate-plan ids for a listing

Return every Booking.com room and its rate plans for a listing, each with the `roomId` / `rateId` needed to assemble a restriction write via `PUT /v1/channels/booking/availability`.  `id` is a **Repull listing id**, not a Booking.com hotel id, despite the `properties` segment — resolved to the Booking `hotel_id` through the workspace mapping, read from wherever the Connect flow recorded it (`listings_booking_rooms` for anything mapped through `POST /v1/connect/booking/map-rooms`). A listing with no active Booking.com mapping returns 404, and the message says which id space the path takes. When the listing is published under several properties the oldest is used, the rest come back in `otherHotelIds`, and `?hotel_id=` names a different one. Sourced from Booking's B.XML roomrates feed, which returns rooms and rate plans together (the rooms-unit feed alone omits rate-plan ids). This is the API-key surface for the room/rate ids that were previously only reachable inside the hosted Connect room-mapping flow.  `source` says where the answer came from. `booking` means it was read live just now. If Booking.com returns nothing usable for the property, the rooms and rate plans recorded at the last import are served instead, `source` is `mirror`, and `mirrorReason` names what went wrong live — the ids are Booking.com's own and can be written against, but they can be stale, and `maxPersons`, `policy`, `policyId`, `policyCode`, `pricingType` and `isChildRate` come back `null` because only the live feed states them. `rooms` is empty only when Booking.com and the last import both have nothing; a read that failed is an error, never an empty list.  Each rate plan's `policy` is named from Booking.com's cancellation code with the same names `GET /v1/listings/{id}/rate-plans` uses (`flexible`, `non_refundable`, …; `policyCode` is the code itself), never from Booking.com's own label for the policy, which does not follow the policy.  Each rate plan carries `maxPersons` — the party size that rate plan prices, which is the `occupancy` a rate amount must be written at. Each room carries `maxAdults`, Booking.com's capacity for the room, which is what a rate write falls back to when the rate plan states no `maxPersons`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. Resolved to a Booking.com hotel id via the workspace mapping.
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in `otherHotelIds`), while a write is refused with `409 ambiguous_booking_mapping` rather than guess. `GET /v1/channels/booking/properties` lists the valid ids.
}

begin
  # List Booking.com rooms + rate-plan ids for a listing
  result = api_instance.list_booking_property_rooms(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_property_rooms: #{e}"
end
```

#### Using the list_booking_property_rooms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingRoomsRatesResponse>, Integer, Hash)> list_booking_property_rooms_with_http_info(id, opts)

```ruby
begin
  # List Booking.com rooms + rate-plan ids for a listing
  data, status_code, headers = api_instance.list_booking_property_rooms_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingRoomsRatesResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_property_rooms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. Resolved to a Booking.com hotel id via the workspace mapping. |  |
| **hotel_id** | **String** | Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in &#x60;otherHotelIds&#x60;), while a write is refused with &#x60;409 ambiguous_booking_mapping&#x60; rather than guess. &#x60;GET /v1/channels/booking/properties&#x60; lists the valid ids. | [optional] |

### Return type

[**BookingRoomsRatesResponse**](BookingRoomsRatesResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_booking_reservations

> <ListBookingReservations200Response> list_booking_reservations(opts)

List Booking.com reservations

Pull reservations from Booking.com. `type=new` (default) returns un-acknowledged bookings; `type=modified` returns changed bookings. Pass both `reservation_id` and `hotel_id` to fetch a single reservation's full details. Acknowledge processed reservations with the POST so Booking stops re-serving them in the `new` queue.  Scoped to this workspace. `hotel_id` (or its alias `property_id`) must be a property connected to this workspace; any other id returns `404 not_found`, the same as an id that does not exist. Without a hotel, `new`/`modified` cover every Booking.com property this workspace holds (and return `404 not_found` if it holds none). A `reservation_id` that belongs to another workspace returns `404 not_found`.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
opts = {
  type: 'new', # String | Which set to pull. `details` requires `reservation_id` + `hotel_id`.
  hotel_id: 'hotel_id_example', # String | Booking.com hotel id — filters `new`/`modified`, and is required with `reservation_id` for details.
  reservation_id: 'reservation_id_example' # String | Booking.com reservation id — with `hotel_id`, returns that reservation's details.
}

begin
  # List Booking.com reservations
  result = api_instance.list_booking_reservations(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_reservations: #{e}"
end
```

#### Using the list_booking_reservations_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListBookingReservations200Response>, Integer, Hash)> list_booking_reservations_with_http_info(opts)

```ruby
begin
  # List Booking.com reservations
  data, status_code, headers = api_instance.list_booking_reservations_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListBookingReservations200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_reservations_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** | Which set to pull. &#x60;details&#x60; requires &#x60;reservation_id&#x60; + &#x60;hotel_id&#x60;. | [optional][default to &#39;new&#39;] |
| **hotel_id** | **String** | Booking.com hotel id — filters &#x60;new&#x60;/&#x60;modified&#x60;, and is required with &#x60;reservation_id&#x60; for details. | [optional] |
| **reservation_id** | **String** | Booking.com reservation id — with &#x60;hotel_id&#x60;, returns that reservation&#39;s details. | [optional] |

### Return type

[**ListBookingReservations200Response**](ListBookingReservations200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_booking_reviews

> list_booking_reviews(property_id)

List Booking.com reviews

**Official Booking.com connection only (raw Booking.com data).** This reads Booking.com's own reviews API, so it answers only for properties on the official Booking.com connection. To read reviews from every channel and connection type, use `GET /v1/reviews` (`platform=booking` for Booking.com only). For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  List guest reviews for a Booking.com property. Pass `property_id` (the Booking.com hotel id) as a query param — required.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
property_id = 'property_id_example' # String | Booking.com hotel/property id.

begin
  # List Booking.com reviews
  api_instance.list_booking_reviews(property_id)
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_reviews: #{e}"
end
```

#### Using the list_booking_reviews_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> list_booking_reviews_with_http_info(property_id)

```ruby
begin
  # List Booking.com reviews
  data, status_code, headers = api_instance.list_booking_reviews_with_http_info(property_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_reviews_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Booking.com hotel/property id. |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_booking_room_names

> <BookingRoomNamesResponse> list_booking_room_names(id, room_id, opts)

List the names a Booking.com room can take

The names a Booking.com room can be given with `PATCH /v1/channels/booking/properties/{id}/rooms/{roomId}`. Booking.com names rooms from a fixed list per unit type; this returns the names of the room's unit type that fit its bedroom count (a name with no bedroom count fits any room). `current` marks the room's own name; `inUse` marks names another room of the property already has, which Booking.com would refuse.  `unitTypes` lists the unit types a room can be given. Pass `?unitTypeId=` to list the names of another type, for a type change.  Refusals: `422 not_available_on_extranet` (property connected through the Extranet login), `422 invalid_unit_type`, `403 insufficient_access`, `403 listing_inactive`, `404 not_found` (no such room on the property).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.
room_id = 'room_id_example' # String | Booking.com room id (`roomId` from `GET /v1/channels/booking/properties/{id}/rooms`).
opts = {
  unit_type_id: 56, # Integer | List the names of this unit type instead of the room's own (one of `unitTypes[].unitTypeId`).
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Omit it and the oldest mapping is used.
}

begin
  # List the names a Booking.com room can take
  result = api_instance.list_booking_room_names(id, room_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_room_names: #{e}"
end
```

#### Using the list_booking_room_names_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingRoomNamesResponse>, Integer, Hash)> list_booking_room_names_with_http_info(id, room_id, opts)

```ruby
begin
  # List the names a Booking.com room can take
  data, status_code, headers = api_instance.list_booking_room_names_with_http_info(id, room_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingRoomNamesResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_room_names_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |
| **room_id** | **String** | Booking.com room id (&#x60;roomId&#x60; from &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60;). |  |
| **unit_type_id** | **Integer** | List the names of this unit type instead of the room&#39;s own (one of &#x60;unitTypes[].unitTypeId&#x60;). | [optional] |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Omit it and the oldest mapping is used. | [optional] |

### Return type

[**BookingRoomNamesResponse**](BookingRoomNamesResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_booking_transactions

> <ListBookingTransactions200Response> list_booking_transactions(opts)

List Booking.com transactions (settlement ledger)

**Deprecated** — use `GET /v1/transactions?platform=booking`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#booking-transactions). It is removed only once no one calls it.  The Booking.com settlement ledger for this workspace: every payout (Payments by Booking.com → bank transfer) and reservation charge, with the gross the guest paid, Booking's commission and payments service fee, and the net paid out, each tied to its reservation. Official Connectivity-API and extranet-connected accounts are returned together as one Booking.com — there is no `booking_extranet` distinction and nothing extra to request. Cursor-paginated, newest first. (For all channels at once, use `/v1/transactions`.) Nothing about a listing that is inactive in Repull (not billed) is served — no rows, no counts, no totals: rows on inactive listings are left out; an Airbnb payout whose lines are all on inactive listings is left out; a payout that also paid active listings shows only those lines, and its `amount` / `payout.paidOutAmount` are their sum, not the bank transfer. A row tied to no listing (an account-level adjustment) is served only when its account has an active listing. A payout statement that lists a booking not served is not linked (`payout.statementUnavailableReason: \"covers_inactive_listings\"`). Activate the listings to see their rows.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
opts = {
  type: 'type_example', # String | Filter by transaction type, e.g. `Payout`, `Reservation`, `Refund`.
  status: 'status_example', # String | Filter by raw status.
  is_payout: true, # Boolean | When `true`, only payout rows (money that reached the host).
  limit: 56, # Integer | Page size (default 100, max 500).
  cursor: 'cursor_example' # String | Opaque pagination cursor from a previous `pagination.nextCursor`.
}

begin
  # List Booking.com transactions (settlement ledger)
  result = api_instance.list_booking_transactions(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_transactions: #{e}"
end
```

#### Using the list_booking_transactions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListBookingTransactions200Response>, Integer, Hash)> list_booking_transactions_with_http_info(opts)

```ruby
begin
  # List Booking.com transactions (settlement ledger)
  data, status_code, headers = api_instance.list_booking_transactions_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListBookingTransactions200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_transactions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** | Filter by transaction type, e.g. &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Refund&#x60;. | [optional] |
| **status** | **String** | Filter by raw status. | [optional] |
| **is_payout** | **Boolean** | When &#x60;true&#x60;, only payout rows (money that reached the host). | [optional] |
| **limit** | **Integer** | Page size (default 100, max 500). | [optional] |
| **cursor** | **String** | Opaque pagination cursor from a previous &#x60;pagination.nextCursor&#x60;. | [optional] |

### Return type

[**ListBookingTransactions200Response**](ListBookingTransactions200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_booking_webhooks

> list_booking_webhooks

List Booking.com webhook subscriptions

**Not available through the API — always returns `403 forbidden`.** Booking.com notification subscriptions belong to the Repull platform account that every workspace shares: they are per notification type, not per property, so reading or changing them would affect every workspace. Booking.com events for your own properties are delivered through Repull webhooks — subscribe with `POST /v1/webhooks`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new

begin
  # List Booking.com webhook subscriptions
  api_instance.list_booking_webhooks
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_webhooks: #{e}"
end
```

#### Using the list_booking_webhooks_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> list_booking_webhooks_with_http_info

```ruby
begin
  # List Booking.com webhook subscriptions
  data, status_code, headers = api_instance.list_booking_webhooks_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->list_booking_webhooks_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## map_booking_room

> <MapBookingRoomResponse> map_booking_room(map_booking_room_request)

Map a Booking.com room to a Repull listing

Link a Booking.com room to a canonical Repull listing — the API-key equivalent of the room mapping the hosted Connect flow performs, and the counterpart of `POST /v1/channels/airbnb/listings/map`.  Discover `roomBookingId` with `GET /v1/channels/booking/properties/{id}/rooms`, which returns every room of a property with the `roomId` this route takes.  Booking.com attaches at the ROOM level: a property is a building and its rooms are what a guest books, so each room maps to one listing. Pass `listingId: null` to unmap a room and remove its channel link.  The room mapping and its channel link are repointed together in one transaction, so a link can never outlive the mapping it describes — a stale link keeps routing that room's reservations to the previous listing. Re-sending a mapping that is already in place writes nothing (`alreadyMapped: true`).  **The property's reservations are pulled as part of the call.** Once the room is mapped, every active reservation Booking.com holds for the property is imported and attached to its listing — `reservationsImported` says how many were processed. One already present is left as it is, so re-sending never duplicates. You do not need a follow-up call: reservations that arrived before the room was mapped are never picked up by the regular sync, so this is the moment they are brought in. It runs on every successful map, including a re-send, so re-sending retries an import that did not run. If the import cannot run, the mapping still stands and `reservationsImported` is `null`. A property with a long booking history can take tens of seconds. Unmapping pulls nothing.  Unlike the Airbnb route, there is no conflict when the target listing already carries another Booking.com room: one listing served by several rooms is a normal arrangement and is not refused.  Scope is enforced on both sides against your workspace — the room's property and the target listing. A room or listing belonging to another workspace returns the same 404 as one that does not exist.  Returns `403 listing_inactive` when the target listing, or the listing the room is mapped to now, is inactive; nothing is changed.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
map_booking_room_request = Repull::MapBookingRoomRequest.new({room_booking_id: 'room_booking_id_example', listing_id: 37}) # MapBookingRoomRequest | 

begin
  # Map a Booking.com room to a Repull listing
  result = api_instance.map_booking_room(map_booking_room_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->map_booking_room: #{e}"
end
```

#### Using the map_booking_room_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<MapBookingRoomResponse>, Integer, Hash)> map_booking_room_with_http_info(map_booking_room_request)

```ruby
begin
  # Map a Booking.com room to a Repull listing
  data, status_code, headers = api_instance.map_booking_room_with_http_info(map_booking_room_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <MapBookingRoomResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->map_booking_room_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **map_booking_room_request** | [**MapBookingRoomRequest**](MapBookingRoomRequest.md) |  |  |

### Return type

[**MapBookingRoomResponse**](MapBookingRoomResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## rename_booking_property

> <BookingPropertyRenameResponse> rename_booking_property(id, booking_property_rename_request, opts)

Rename a Booking.com property

Change the property name guests see on Booking.com. Only the name is sent (Booking.com's Property API) — never rooms, prices or availability.  `id` is a **Repull listing id**: the property is the one this listing is on (send `?hotel_id=` when it is on several; without it such a listing is refused with `409 ambiguous_booking_mapping`).  The name is checked against Booking.com's rules before anything is sent: 3–255 characters, no emoji, none of `| < >`, and not all capitals (`422 invalid_params` naming `name`). Booking.com's own refusal comes back as `422 booking_rejected` with its reason. The property is read back and the name it now holds is returned; Repull's stored copy is updated. Sending the name it already has changes nothing (`changed: false`).  To name a property when you create it, send `name` to `POST /v1/channels/booking/setup` `create-property`.  Refusals: `422 invalid_params`, `422 booking_rejected`, `422 not_available_on_extranet` (property connected through the Extranet login), `409 ambiguous_booking_mapping`, `403 listing_inactive`, `404 not_found`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.
booking_property_rename_request = Repull::BookingPropertyRenameRequest.new({name: 'Maple Road Apartments'}) # BookingPropertyRenameRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is on more than one property.
}

begin
  # Rename a Booking.com property
  result = api_instance.rename_booking_property(id, booking_property_rename_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->rename_booking_property: #{e}"
end
```

#### Using the rename_booking_property_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingPropertyRenameResponse>, Integer, Hash)> rename_booking_property_with_http_info(id, booking_property_rename_request, opts)

```ruby
begin
  # Rename a Booking.com property
  data, status_code, headers = api_instance.rename_booking_property_with_http_info(id, booking_property_rename_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingPropertyRenameResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->rename_booking_property_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |
| **booking_property_rename_request** | [**BookingPropertyRenameRequest**](BookingPropertyRenameRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is on more than one property. | [optional] |

### Return type

[**BookingPropertyRenameResponse**](BookingPropertyRenameResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## rename_booking_room

> <RenameBookingRoom200Response> rename_booking_room(id, room_id, booking_room_rename_request, opts)

Change a Booking.com room: name, occupancy, bathrooms

Change a Booking.com room's name (and unit type), its occupancy (max guests, adults, children) and its bathrooms, without touching anything else. Send any combination.  ## Occupancy and bathrooms  `maxGuests`, `maxAdults` and `maxChildren` go to the room's occupancy on Booking.com; adults and children can't be more than guests, and infants stay as they are. `bathrooms` sets how many bathrooms the room has, keeping the ones Booking.com already has and where they are; `bathroomDetails` sets the exact list (`[{\"type\": \"private\", \"location\": \"ensuite\"}]`, `[]` for none). The room is read back and the answer is what Booking.com holds (`BookingRoomSettingsResponse`). The same values are stored on the listing that owns the room (`storedOnListingId`), so a later `POST /v1/listings/{id}/publish/booking` sends them again instead of reverting them. To set them on the listing first and publish later, use `PUT /v1/listings/{id}/content` with `occupancy.maxAdults`, `occupancy.maxChildren`, `occupancy.bathroomDetails`.  When one part lands and Booking.com refuses another, the answer is 200 with `errors` naming the refused part and Booking.com's reason; when nothing lands it is `422 booking_rejected`.  ## Name  Give a Booking.com room a new name, and optionally a new unit type, without touching anything else. Only the name (and, for a type change, the type) is sent to Booking.com: never prices, availability or restrictions.  `id` is a **Repull listing id** (as on `GET /v1/channels/booking/properties/{id}/rooms`); `roomId` is the Booking.com `roomId` from that endpoint. Any room of the listing's property can be renamed.  Booking.com names rooms from a fixed list per unit type, not free text. Send `unitNameId`, or `name` with the exact text of a name. `GET /v1/channels/booking/properties/{id}/rooms/{roomId}/names` lists the names the room can take. A name that states a bedroom count (\"Two-Bedroom Apartment\", \"Studio Apartment\" = none) must match the room's bedrooms on Booking.com.  To change the unit type too, send `unitTypeId` with a name of that type. Booking.com changes the type on the same room; the room's beds and sub-rooms stay as they are.  After the change the room is read back from Booking.com and the name it now holds is returned. Repull's stored copy of the room is updated, so `GET …/rooms` shows the new name. Sending the name the room already has changes nothing (`changed: false`).  Refusals: `409 room_name_taken` (another room of the property has this name), `422 invalid_unit_name` (not a name for this unit type or bedroom count; `valid_values` lists the right ones), `422 invalid_unit_type`, `422 not_available_on_extranet` (property connected through the Extranet login), `403 insufficient_access` (Booking.com refused Repull access to the property's rooms), `403 listing_inactive`, `409 ambiguous_booking_mapping` (listing on several properties: pass `?hotel_id=`), `422 booking_rejected`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.
room_id = 'room_id_example' # String | Booking.com room id (`roomId` from `GET /v1/channels/booking/properties/{id}/rooms`).
booking_room_rename_request = Repull::BookingRoomRenameRequest.new # BookingRoomRenameRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Without it such a listing is refused with `409 ambiguous_booking_mapping`.
}

begin
  # Change a Booking.com room: name, occupancy, bathrooms
  result = api_instance.rename_booking_room(id, room_id, booking_room_rename_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->rename_booking_room: #{e}"
end
```

#### Using the rename_booking_room_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RenameBookingRoom200Response>, Integer, Hash)> rename_booking_room_with_http_info(id, room_id, booking_room_rename_request, opts)

```ruby
begin
  # Change a Booking.com room: name, occupancy, bathrooms
  data, status_code, headers = api_instance.rename_booking_room_with_http_info(id, room_id, booking_room_rename_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RenameBookingRoom200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->rename_booking_room_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |
| **room_id** | **String** | Booking.com room id (&#x60;roomId&#x60; from &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60;). |  |
| **booking_room_rename_request** | [**BookingRoomRenameRequest**](BookingRoomRenameRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Without it such a listing is refused with &#x60;409 ambiguous_booking_mapping&#x60;. | [optional] |

### Return type

[**RenameBookingRoom200Response**](RenameBookingRoom200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## reorder_booking_listing_photos

> <ReorderBookingListingPhotos200Response> reorder_booking_listing_photos(id, reorder_booking_listing_photos_request, opts)

Reorder the Booking.com photos

Put the photos in this order, first photo first. Photos left out keep their order after the ones sent (as on Airbnb and Vrbo), so moving one photo to the front is `{\"photo_ids\": [\"<id>\"]}`. Booking.com ignores a manual order while its smart ordering is on, so Repull turns smart ordering off first and says so in `note`. `room_gallery: true` orders this listing's room gallery instead (rooms have no smart ordering). Duplicates, and ids not in that gallery, are refused before anything is sent. Re-sending the order already in place sends nothing.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
reorder_booking_listing_photos_request = Repull::ReorderBookingListingPhotosRequest.new({photo_ids: ['photo_ids_example']}) # ReorderBookingListingPhotosRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Reorder the Booking.com photos
  result = api_instance.reorder_booking_listing_photos(id, reorder_booking_listing_photos_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->reorder_booking_listing_photos: #{e}"
end
```

#### Using the reorder_booking_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReorderBookingListingPhotos200Response>, Integer, Hash)> reorder_booking_listing_photos_with_http_info(id, reorder_booking_listing_photos_request, opts)

```ruby
begin
  # Reorder the Booking.com photos
  data, status_code, headers = api_instance.reorder_booking_listing_photos_with_http_info(id, reorder_booking_listing_photos_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReorderBookingListingPhotos200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->reorder_booking_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **reorder_booking_listing_photos_request** | [**ReorderBookingListingPhotosRequest**](ReorderBookingListingPhotosRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**ReorderBookingListingPhotos200Response**](ReorderBookingListingPhotos200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## reply_booking_review

> <ReplyBookingReview200Response> reply_booking_review(reply_booking_review_request)

Reply to Booking.com review

**Official Booking.com connection only (raw Booking.com data).** This writes through Booking.com's own reviews API, so it works only for properties on the official Booking.com connection. To reply on any channel and connection type, use `POST /v1/reviews/{id}/reply`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Post a public host reply to a guest review on Booking.com. Booking allows one host reply per review — repeated POSTs are rejected by upstream.  Booking.com does NOT support host-authored reviews of guests via the API (platform-level limitation), so this endpoint is reply-only.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
reply_booking_review_request = Repull::ReplyBookingReviewRequest.new({property_id: 'property_id_example', review_id: 'review_id_example', response: 'response_example'}) # ReplyBookingReviewRequest | 

begin
  # Reply to Booking.com review
  result = api_instance.reply_booking_review(reply_booking_review_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->reply_booking_review: #{e}"
end
```

#### Using the reply_booking_review_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReplyBookingReview200Response>, Integer, Hash)> reply_booking_review_with_http_info(reply_booking_review_request)

```ruby
begin
  # Reply to Booking.com review
  data, status_code, headers = api_instance.reply_booking_review_with_http_info(reply_booking_review_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReplyBookingReview200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->reply_booking_review_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reply_booking_review_request** | [**ReplyBookingReviewRequest**](ReplyBookingReviewRequest.md) |  |  |

### Return type

[**ReplyBookingReview200Response**](ReplyBookingReview200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## send_booking_message

> send_booking_message(send_booking_message_request)

Send Booking.com message

**Official Booking.com connection only (raw Booking.com data).** This sends through Booking.com's own messaging API, so it works only for properties on the official Booking.com connection. To message a guest on any channel and connection type, use `POST /v1/conversations/{id}/messages`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Send a text message in a Booking.com conversation as the host. Booking enforces content rules similar to Airbnb.  **Text only.** To send photos, use `POST /v1/conversations/{id}/messages` with `attachments` (JPEG or PNG, up to 10 MB each, with message text) — it uploads the files to Booking.com and records them in the conversation. Passing `attachments`, `attachment_ids` or `mediaUrl` here returns `422 attachments_not_supported` and sends nothing.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
send_booking_message_request = Repull::SendBookingMessageRequest.new({property_id: 37, conversation_id: 'conversation_id_example', message: 'message_example'}) # SendBookingMessageRequest | 

begin
  # Send Booking.com message
  api_instance.send_booking_message(send_booking_message_request)
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->send_booking_message: #{e}"
end
```

#### Using the send_booking_message_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> send_booking_message_with_http_info(send_booking_message_request)

```ruby
begin
  # Send Booking.com message
  data, status_code, headers = api_instance.send_booking_message_with_http_info(send_booking_message_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->send_booking_message_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **send_booking_message_request** | [**SendBookingMessageRequest**](SendBookingMessageRequest.md) |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_booking_listing_cover_photo

> <SetBookingListingCoverPhoto200Response> set_booking_listing_cover_photo(id, set_vrbo_listing_cover_photo_request, opts)

Set the Booking.com cover photo

Make one photo the main photo of the listing's Booking.com property — the photo guests see first. The gallery is read back. Sending the photo that already is the main photo changes nothing (`changed: false`).  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
set_vrbo_listing_cover_photo_request = Repull::SetVrboListingCoverPhotoRequest.new({photo_id: 'photo_id_example'}) # SetVrboListingCoverPhotoRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Set the Booking.com cover photo
  result = api_instance.set_booking_listing_cover_photo(id, set_vrbo_listing_cover_photo_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->set_booking_listing_cover_photo: #{e}"
end
```

#### Using the set_booking_listing_cover_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SetBookingListingCoverPhoto200Response>, Integer, Hash)> set_booking_listing_cover_photo_with_http_info(id, set_vrbo_listing_cover_photo_request, opts)

```ruby
begin
  # Set the Booking.com cover photo
  data, status_code, headers = api_instance.set_booking_listing_cover_photo_with_http_info(id, set_vrbo_listing_cover_photo_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SetBookingListingCoverPhoto200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->set_booking_listing_cover_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **set_vrbo_listing_cover_photo_request** | [**SetVrboListingCoverPhotoRequest**](SetVrboListingCoverPhotoRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**SetBookingListingCoverPhoto200Response**](SetBookingListingCoverPhoto200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_booking_availability

> <UpdateBookingAvailability200Response> update_booking_availability(booking_availability_update_request)

Update Booking.com rates/availability

**Deprecated** — use `PATCH /v1/availability/batch with `items[]` (or PUT /v1/availability/{id} with `ratePlanId`)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#booking-availability). It is removed only once no one calls it.  **Official Booking.com connection only (raw Booking.com data).** This writes through Booking.com's own rates and availability API, so it works only for properties on the official Booking.com connection. To change a listing's calendar on any channel, use `PUT /v1/availability/{propertyId}`. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Write rates, availability and restrictions to a Booking.com property. `type` selects the write:  - `rates` — nightly prices, plus any length-of-stay / arrival restrictions sent with them. - `availability` — inventory (`availableRooms`), the stop-sell flag (`closed`), and restrictions. Omit `availableRooms` and `closed` for a restriction-only write. - `derived-pricing` — occupancy-based pricing: what a smaller party pays relative to the nightly price (see below).  **Dates are inclusive at both ends.** `{ \"start\": \"2026-11-04\", \"end\": \"2026-11-04\" }` is exactly one night.  **A rate amount needs an occupancy.** Booking.com stores the amount against the party size the rate plan prices: sent above that number it declines the price in silence, sent below it it answers 400. Send `occupancy`, or omit it and Repull resolves it from Booking.com's own data and echoes the value and its `source` back in `occupancy[]`. If it cannot be resolved the write is refused with `422` naming `updates[N].occupancy`.  **Restrictions are sent in the same call, on their own wire.** A price and a minimum stay are two writes on Booking.com's side. Send them together and the response reports each separately: `price` and `restrictions` carry their own state, their own read-back, and — when refused — Booking.com's own reason. The top-level `applied` is `partial` when they disagree, so a price that landed is never reported as a failure. `minStay`, `maxStay`, `minStayArrival`, `maxStayArrival`, `closedToArrival`, `closedToDeparture` and the advance booking window `minAdvanceRes` / `maxAdvanceRes` are written and read back. The advance window is a string in Booking.com's format — days and/or hours as `nD`, `nH` or `nDnH` (`\"2D\"`, `\"12H\"`, `\"1D6H\"`), at most `\"360D\"`; `\"0D\"` removes it; any other value is `422 restriction_out_of_range`. Booking.com keeps the window per night beside the night's own open/closed status, so Repull reads each night first and writes it back with its own status — a closed night stays closed. `exactStayArrival` is refused with `422 restriction_not_supported`; set it on the rate plan in the Extranet. Nothing you send is ever silently ignored.  **Length-of-stay limits.** Booking.com keeps a maximum stay of 1–90 nights and a minimum of 1–91; `0` removes the limit. A value outside that is refused with `422 restriction_out_of_range` naming the field — Booking.com would acknowledge it and then store something else (a `maxStayArrival` of 365 is stored as no maximum), so send `0` for \"no limit\". `minStay`/`maxStay` are stay-through limits (any stay covering the night); `minStayArrival`/`maxStayArrival` apply only to stays that start on the night.  **Occupancy-based pricing (`type: \"derived-pricing\"`).** The nightly price you write with `type: \"rates\"` is the price for `leadingOccupancy` guests (the rate plan's `maxPersons`). Each item in `occupancies` prices another party size relative to it: `additional` is a signed amount in the rate currency, `percentage` a signed percent. The rule applies to every night, date-specific prices included. A write replaces the rate plan's whole rule set; `\"occupancies\": []` removes every rule. Example — EUR 12.01 off for 1 and 2 guests on a 3-guest rate: `{\"type\":\"derived-pricing\",\"property_id\":\"12340003\",\"updates\":[{\"roomId\":\"1234000301\",\"rateId\":\"30000002\",\"leadingOccupancy\":3,\"occupancies\":[{\"persons\":2,\"additional\":-12.01},{\"persons\":1,\"additional\":-12.01}]}]}`. The rules are read back after the write, and at any time on `GET /v1/channels/booking/properties/{id}/rooms` (`rates[].occupancyPricing`). A wrong shape is `422 invalid_params` naming the field; a rule Booking.com refuses is `422 booking_rejected` with its code.  **Inventory is not part of a rate update.** `roomsToSell` on a `rates` update returns `422 inventory_not_in_rate_update`; send it as `type: \"availability\"` instead.  **The response says what is known.** Booking.com acknowledges a write with no per-date status, so the nights are read back — prices and restrictions out of the same read: `applied` is `verified`, `mismatch`, `partial`, `rejected` or `unverified` (send `verify: false` to skip the read-back). A restriction-only `availability` write is read back the same way. Every night is read, however long the range. A bare acknowledgement is never reported as \"all updates applied\". Booking.com stores a 1-night minimum as no minimum, so `minStay: 1` reads back as `0` and still counts as applied.  Restrictions never leak across channels — this endpoint writes only to Booking.com. When Booking.com refuses a write outright, their own reason comes back as `422 booking_rejected` with `booking_ruid`; a genuine outage on their side is `502 booking_error`.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
booking_availability_update_request = Repull::BookingAvailabilityUpdateRequest.new({type: 'type_example', property_id: nil, updates: [Repull::BookingAvailabilityUpdate.new({room_id: 'room_id_example', rate_id: 'rate_id_example', date_range: Repull::BookingAvailabilityUpdateDateRange.new({start: Date.today, _end: Date.today})})]}) # BookingAvailabilityUpdateRequest | 

begin
  # Update Booking.com rates/availability
  result = api_instance.update_booking_availability(booking_availability_update_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_availability: #{e}"
end
```

#### Using the update_booking_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateBookingAvailability200Response>, Integer, Hash)> update_booking_availability_with_http_info(booking_availability_update_request)

```ruby
begin
  # Update Booking.com rates/availability
  data, status_code, headers = api_instance.update_booking_availability_with_http_info(booking_availability_update_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateBookingAvailability200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **booking_availability_update_request** | [**BookingAvailabilityUpdateRequest**](BookingAvailabilityUpdateRequest.md) |  |  |

### Return type

[**UpdateBookingAvailability200Response**](UpdateBookingAvailability200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_booking_charges

> update_booking_charges(update_booking_charges_request)

Set Booking.com charges

**Official Booking.com connection only (raw Booking.com data).** This writes through Booking.com's own charges API, which is available only on the official Booking.com connection. On an Extranet connection, change charges in the Booking.com Extranet. For a property connected through the Booking.com Extranet login it answers `422 not_available_on_extranet` with the endpoint to use instead.  Set or remove extra charges (cleaning fee, pet fee, taxes …) on a Booking.com property. The body carries the target `property_id` and `charges` in Booking.com's Charges API shape: `{ \"property_charges\": [...], \"room_charges\": [...] }`, each charge a `charge_key` (`type`, `guest_origin`, `travel_purpose`) and its `charge_periods`. The camelCase shape `GET` returns is accepted too, and a bare array is read as `property_charges`.  **Only the charge types you name are changed.** Every other charge on the property is left as it is, so you do not need to resend charges you are not changing.  **Removing a charge:** send the charge with `configuration: null` on each period to clear, using the `from` date `GET` returns for that period:  ```json {\"property_id\":\"12340005\",\"charges\":{\"property_charges\":[{\"charge_key\":{\"type\":\"PETFEE\",\"guest_origin\":\"ANY\",\"travel_purpose\":\"ANY\"},\"charge_periods\":[{\"applicable\":{\"from\":\"2026-11-26\"},\"configuration\":null}]}]}} ```  An amount of `0` and an empty `charge_periods` do not remove a charge — Booking.com refuses both, and so does this endpoint, with `422 invalid_params` naming the field. A write Booking.com refuses is `422 booking_rejected` with Booking.com's own reason.  Modes Booking.com accepts on a write: `PER_STAY`, `PER_NIGHT`, `PER_PERSON_PER_STAY`, `PER_PERSON_PER_NIGHT`, `PERCENTAGE` (with `base`) and `INCALCULABLE`. There is no per-pet mode.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
update_booking_charges_request = Repull::UpdateBookingChargesRequest.new({property_id: 'property_id_example', charges: Repull::UpdateBookingChargesRequestCharges.new}) # UpdateBookingChargesRequest | 

begin
  # Set Booking.com charges
  api_instance.update_booking_charges(update_booking_charges_request)
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_charges: #{e}"
end
```

#### Using the update_booking_charges_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> update_booking_charges_with_http_info(update_booking_charges_request)

```ruby
begin
  # Set Booking.com charges
  data, status_code, headers = api_instance.update_booking_charges_with_http_info(update_booking_charges_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_charges_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **update_booking_charges_request** | [**UpdateBookingChargesRequest**](UpdateBookingChargesRequest.md) |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_booking_content

> update_booking_content(update_booking_content_request)

Update Booking.com content

Write one kind of content to a Booking.com property only. Nothing on the canonical listing or on Airbnb changes. To send the listing's own content to every channel instead, use `PUT /v1/listings/{id}/content` and publish.  | `type` | What it is | |---|---| | `photos` | The property's photos, across every page of Booking.com's photo list (if Repull has to stop early the answer says `truncated: true` with `truncatedReason`). Add `room_id` to read one room's gallery. To delete photos, set the order, the main photo or tags, use `/v1/channels/booking/listings/{id}/photos` (and `/photos/order`, `/photos/cover`), the same photo routes Airbnb and Vrbo have. | | `facilities` | Property facilities, or a room's with `room_id`. `GET` returns Booking.com's id with `name` — Booking.com's own name for it (`PARKING`, `WIRELESS_LAN`), from its Facilities meta list — and `category: null` (Booking.com's official API has no facility categories). Write back with the ids. | | `description` | The property description. Booking.com rewrites what you send into its own multilingual copy; allow about 3 hours to appear. | | `settings` | House rules, pets, children, damage deposit, invoice recipient, booking model. | | `policies` | Cancellation and prepayment policies. | | `licences` | The region's licence rules and the licence on file. | | `checkin_methods` | How guests get in (holiday homes). | | `contacts` | Who Booking.com contacts about the property. |  `amenities` is accepted as another name for `facilities`, and `descriptions` for `description`.  What each `type` takes:  - `description`: `text`, optional `language` (default `en`). - `facilities`: `facilities: [{ facilityId | roomFacilityId, state: \"PRESENT\" | \"MISSING\", instances? }]` — the ids `GET ?type=facilities` returns. Facilities you do not send stay as they are. - `photos`: `photos: [{ url }]`, uploaded in the background. With `room_id`, send `photo_ids` instead to add photos that have finished processing to that room. - `settings`: `settings: { <block>: {…} }`, for example `{ \"pets\": { \"pets_allowed\": \"PETS_ALLOWED\" } }`. Each block is written separately and reported in `results`. Setting `pets_allowed` to `PETS_NOT_ALLOWED` also removes the property's pet fee (`results.pets.petFeeRemoved`) and sets `policies.booking.allowsPets` to `false` on the listings mapped to it, so a later push does not add a pet fee back. - `policies`: `policyCode` (152 = free cancellation at any time, 1 = non-refundable, …), optional `prepaymentRequired`; add `policyId` to change an existing policy. A property holds at most 7 policies and none can be deleted. - `licences`: `variantId` and `contentData: [{ name, value }]`, from the rules `GET ?type=licences` returns; optional `room_id`. - `checkin_methods`: `methods: [{ checkin_method }]`, using a name from `GET ?type=checkin_methods` `available`. - `contacts`: `contacts: [...]` in Booking.com's contact shape.  If Booking.com refuses the write, the response is `422 booking_rejected` with Booking.com's reason, even when Booking.com answered HTTP 200. Resending the same body will be refused again.  `property_id` must be a Booking.com property connected to this workspace (`GET /v1/channels/booking/properties` lists them). Any other id — including one connected to a different workspace — returns `404 not_found`, the same answer as an id that does not exist.  Returns `403 listing_inactive` when any listing mapped to the Booking.com property is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
update_booking_content_request = Repull::UpdateBookingContentRequest.new({type: 'photos', property_id: 'property_id_example'}) # UpdateBookingContentRequest | 

begin
  # Update Booking.com content
  api_instance.update_booking_content(update_booking_content_request)
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_content: #{e}"
end
```

#### Using the update_booking_content_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> update_booking_content_with_http_info(update_booking_content_request)

```ruby
begin
  # Update Booking.com content
  data, status_code, headers = api_instance.update_booking_content_with_http_info(update_booking_content_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_content_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **update_booking_content_request** | [**UpdateBookingContentRequest**](UpdateBookingContentRequest.md) |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_booking_host_profile

> <BookingHostProfileWriteResponse> update_booking_host_profile(id, booking_host_profile_update, opts)

Set a Booking.com property's host profile

Change the host profile of one Booking.com property. Every field is optional: **fields you leave out stay as they are** on Booking.com, and so do message languages you leave out.  - `nameOrCompany`, `isCompanyProfile`, `hostLocation` (`onsite` / `offsite`), `builtDate`, `renovatedDate`, `rentingSince` (dates as `YYYY-MM-DD`; Booking.com cannot clear a date once set). - `languagesSpoken`: Booking.com language codes, e.g. `[\"en-gb\", \"sv\"]`. Replaces the list; `[]` clears it. - `photoUrl`: an image URL Repull downloads and uploads as the host photo or company logo; `null` removes the photo. - `messages`: `{ \"aboutHost\": { \"en-gb\": \"…\", \"sv\": \"…\" }, \"neighbourhood\": { … } }`. Types: `aboutHost` (Booking.com `owner_info`), `neighbourhood` (`neighborhood_info`), `welcome` (`welcome_message`), `familyTips` (Booking.com family tips). One message per type and language, at most 2,000 characters. A language set to `null` or `\"\"` removes that message; a type set to `null` removes it in every language. Languages are Booking.com codes: `en-gb` or `en-us`, not `en`.  Only what differs from Booking.com's current profile is sent, so repeating a request changes nothing (`changed: []`). The answer is the profile as Booking.com holds it afterwards, plus `changed`, the parts that were written.  To apply the same profile to many properties, or all of them, use `PUT /v1/channels/booking/host-profile`.  Refusals: `422 invalid_params` (checked before anything is sent; `valid_values` lists the accepted language codes), `422 photo_fetch_failed` (the photo URL could not be downloaded), `422 booking_rejected` (Booking.com refused; `message` is its reason, `booking_ruid` its request id, `changed` what did land and `errors` each refused part), `403 listing_inactive`, `403 insufficient_access`, `409 ambiguous_booking_mapping` (pass `?hotel_id=`), `422 not_available_on_extranet`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The host profile of the Booking.com property this listing is published under.
booking_host_profile_update = Repull::BookingHostProfileUpdate.new # BookingHostProfileUpdate | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. A read without it uses the oldest mapping (the rest are in `otherHotelIds`); a write without it is refused with `409 ambiguous_booking_mapping`.
}

begin
  # Set a Booking.com property's host profile
  result = api_instance.update_booking_host_profile(id, booking_host_profile_update, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_host_profile: #{e}"
end
```

#### Using the update_booking_host_profile_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingHostProfileWriteResponse>, Integer, Hash)> update_booking_host_profile_with_http_info(id, booking_host_profile_update, opts)

```ruby
begin
  # Set a Booking.com property's host profile
  data, status_code, headers = api_instance.update_booking_host_profile_with_http_info(id, booking_host_profile_update, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingHostProfileWriteResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_host_profile_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The host profile of the Booking.com property this listing is published under. |  |
| **booking_host_profile_update** | [**BookingHostProfileUpdate**](BookingHostProfileUpdate.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. A read without it uses the oldest mapping (the rest are in &#x60;otherHotelIds&#x60;); a write without it is refused with &#x60;409 ambiguous_booking_mapping&#x60;. | [optional] |

### Return type

[**BookingHostProfileWriteResponse**](BookingHostProfileWriteResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_booking_listing_details

> <UpdateBookingListingDetails200Response> update_booking_listing_details(id, update_booking_listing_details_request, opts)

Set the Booking.com room size and floors

Set the room's size (`interiorSize: { value, unit: sqm | sqft }`, as on Vrbo) and the floors it is on (`floors`, 0 = ground floor). Only what differs from Booking.com is sent, one part at a time, so a refused part does not stop the other: some refused is `200` with `errors`, all refused is `422 booking_rejected`. The answer is read back from Booking.com.  What lands is also stored on the listing, so a later `POST /v1/listings/{id}/publish/booking` sends the same instead of reverting it (`storedOnListingId`). The size goes to `details.propertySize`, the lowest floor to `details.listingFloor`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
update_booking_listing_details_request = Repull::UpdateBookingListingDetailsRequest.new # UpdateBookingListingDetailsRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Set the Booking.com room size and floors
  result = api_instance.update_booking_listing_details(id, update_booking_listing_details_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_listing_details: #{e}"
end
```

#### Using the update_booking_listing_details_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateBookingListingDetails200Response>, Integer, Hash)> update_booking_listing_details_with_http_info(id, update_booking_listing_details_request, opts)

```ruby
begin
  # Set the Booking.com room size and floors
  data, status_code, headers = api_instance.update_booking_listing_details_with_http_info(id, update_booking_listing_details_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateBookingListingDetails200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_listing_details_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **update_booking_listing_details_request** | [**UpdateBookingListingDetailsRequest**](UpdateBookingListingDetailsRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**UpdateBookingListingDetails200Response**](UpdateBookingListingDetails200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_booking_listing_photo

> <UpdateBookingListingPhoto200Response> update_booking_listing_photo(id, update_booking_listing_photo_request, opts)

Update a Booking.com photo

Change one photo: its tags (`tag_ids` replaces them; `[]` removes them all) and whether it is in this listing's room gallery (`room_gallery: true` puts it in, `false` takes it out — the photo stays on the property). Each part is sent on its own: when one is refused and the other lands the answer is `200` with `errors`; when nothing lands it is `422 booking_rejected`. The answer is the photo as Booking.com now has it.  Booking.com keeps photos per PROPERTY; each room — the unit a Repull listing is mapped to — has its own gallery drawn from them. So every photo of the property is listed, and `inRoomGallery` marks the ones in this listing's room gallery (Expedia's `onRoomType`). Photo ids are the `id`s of `GET …/photos`; a photo that is not on this listing's property is refused with `404` before anything is sent.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
update_booking_listing_photo_request = Repull::UpdateBookingListingPhotoRequest.new({photo_id: 'photo_id_example'}) # UpdateBookingListingPhotoRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Update a Booking.com photo
  result = api_instance.update_booking_listing_photo(id, update_booking_listing_photo_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_listing_photo: #{e}"
end
```

#### Using the update_booking_listing_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateBookingListingPhoto200Response>, Integer, Hash)> update_booking_listing_photo_with_http_info(id, update_booking_listing_photo_request, opts)

```ruby
begin
  # Update a Booking.com photo
  data, status_code, headers = api_instance.update_booking_listing_photo_with_http_info(id, update_booking_listing_photo_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateBookingListingPhoto200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_listing_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **update_booking_listing_photo_request** | [**UpdateBookingListingPhotoRequest**](UpdateBookingListingPhotoRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**UpdateBookingListingPhoto200Response**](UpdateBookingListingPhoto200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_booking_listing_pricing

> <BookingPricingUpdateResponse> update_booking_listing_pricing(id, booking_pricing_update_request, opts)

Update Booking.com pricing for a listing

Writes nightly prices for a listing's Booking.com room + rate plan. Each update needs `roomId` + `rateId` + `dateRange` + `price` + `currency`; `dateRange` is inclusive at both ends, so `start` equal to `end` writes exactly one night.  **Occupancy.** Booking.com stores a rate amount against the party size the rate plan prices. Send `occupancy` and that is what is used; omit it and it is resolved from Booking.com's own data for that (room, rate plan) and echoed back in `occupancy[]` with its `source`. When it cannot be resolved the write is refused with `422` naming `updates[N].occupancy` — a price is never sent at a guessed party size, because Booking.com declines such an amount without saying so.  **Inventory is a separate write.** `roomsToSell` on a rate update returns `422 inventory_not_in_rate_update`; use `PUT /v1/channels/booking/availability` with `type: \"availability\"`.  **Restrictions ride along, on their own wire.** Send `restrictions` with the price and Booking.com receives two writes; the response reports each separately in `price` and `restrictions`, each with its own state, read-back and — when refused — Booking.com's own reason. `minStay`, `maxStay`, `minStayArrival`, `maxStayArrival`, `closedToArrival`, `closedToDeparture` and the advance booking window `minAdvanceRes` / `maxAdvanceRes` are written and read back. The advance window is a string in Booking.com's format — days and/or hours as `nD`, `nH` or `nDnH` (`\"2D\"`, `\"12H\"`, `\"1D6H\"`), at most `\"360D\"`; `\"0D\"` removes it; any other value is `422 restriction_out_of_range`. Booking.com keeps the window per night beside the night's own open/closed status, so Repull reads each night first and writes it back with its own status — a closed night stays closed. `exactStayArrival` is refused with `422 restriction_not_supported`; set it on the rate plan in the Extranet. Nothing you send is silently ignored.  **The response says what is known.** Booking.com acknowledges a write without per-date status, so the affected nights are read back — prices and restrictions out of the same read — and `applied` reports `verified`, `mismatch`, `partial`, `rejected` or `unverified`. `partial` means one half landed and the other did not, which is never reported as a total failure. Send `verify: false` to skip the read-back; `applied` is then `unverified`. Booking.com stores a 1-night minimum as no minimum, so `minStay: 1` reads back as `0` and still counts as applied.  `id` is a Repull listing id. When it is published under several Booking.com properties this returns `409 ambiguous_booking_mapping` and pushes nothing — name the property with `?hotel_id=` instead.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.
booking_pricing_update_request = Repull::BookingPricingUpdateRequest.new({updates: [Repull::BookingPricingRateUpdate.new({room_id: 'room_id_example', rate_id: 'rate_id_example', date_range: Repull::BookingPricingRateUpdateDateRange.new({start: Date.today, _end: Date.today}), price: 3.56, currency: 'EUR'})]}) # BookingPricingUpdateRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in `otherHotelIds`), while a write is refused with `409 ambiguous_booking_mapping` rather than guess. `GET /v1/channels/booking/properties` lists the valid ids.
}

begin
  # Update Booking.com pricing for a listing
  result = api_instance.update_booking_listing_pricing(id, booking_pricing_update_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_listing_pricing: #{e}"
end
```

#### Using the update_booking_listing_pricing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingPricingUpdateResponse>, Integer, Hash)> update_booking_listing_pricing_with_http_info(id, booking_pricing_update_request, opts)

```ruby
begin
  # Update Booking.com pricing for a listing
  data, status_code, headers = api_instance.update_booking_listing_pricing_with_http_info(id, booking_pricing_update_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingPricingUpdateResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_listing_pricing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |
| **booking_pricing_update_request** | [**BookingPricingUpdateRequest**](BookingPricingUpdateRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when this listing is published under more than one property. Omit it and a read uses the oldest mapping (reporting the rest in &#x60;otherHotelIds&#x60;), while a write is refused with &#x60;409 ambiguous_booking_mapping&#x60; rather than guess. &#x60;GET /v1/channels/booking/properties&#x60; lists the valid ids. | [optional] |

### Return type

[**BookingPricingUpdateResponse**](BookingPricingUpdateResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_booking_listing_rooms

> <UpdateBookingListingRooms200Response> update_booking_listing_rooms(id, update_booking_listing_rooms_request, opts)

Set the Booking.com rooms

Set the bedrooms and living rooms with their beds — Airbnb's `room_type` and `beds[{type, quantity}]`. Booking.com sub-rooms have no ids of their own, so this is the whole layout (like Expedia's room-type `spaces`): it replaces what Booking.com has, and each room gets exactly the beds sent. A single-room unit type takes one `studio`; an Apartment, Holiday Home and the like take bedrooms and living rooms; a layout of the other kind is refused with `422 invalid_params` before anything is sent. The layout already in place sends nothing (`changed: false`). The answer is the layout read back from Booking.com; `previous` is the one before.  What lands is also stored on the listing, so a later `POST /v1/listings/{id}/publish/booking` sends the same instead of reverting it (`storedOnListingId`).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id. The listing's Booking.com property (and the room it is mapped to).
update_booking_listing_rooms_request = Repull::UpdateBookingListingRoomsRequest.new({rooms: [Repull::UpdateBookingListingRoomsRequestRoomsInner.new({room_type: 'bedroom', beds: [Repull::UpdateBookingListingRoomsRequestRoomsInnerBedsInner.new({quantity: 37})]})]}) # UpdateBookingListingRoomsRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (`409 ambiguous_booking_mapping`).
}

begin
  # Set the Booking.com rooms
  result = api_instance.update_booking_listing_rooms(id, update_booking_listing_rooms_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_listing_rooms: #{e}"
end
```

#### Using the update_booking_listing_rooms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateBookingListingRooms200Response>, Integer, Hash)> update_booking_listing_rooms_with_http_info(id, update_booking_listing_rooms_request, opts)

```ruby
begin
  # Set the Booking.com rooms
  data, status_code, headers = api_instance.update_booking_listing_rooms_with_http_info(id, update_booking_listing_rooms_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateBookingListingRooms200Response>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->update_booking_listing_rooms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. The listing&#39;s Booking.com property (and the room it is mapped to). |  |
| **update_booking_listing_rooms_request** | [**UpdateBookingListingRoomsRequest**](UpdateBookingListingRoomsRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. Reads use the oldest mapping without it; writes refuse to guess (&#x60;409 ambiguous_booking_mapping&#x60;). | [optional] |

### Return type

[**UpdateBookingListingRooms200Response**](UpdateBookingListingRooms200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## upload_booking_host_photo

> <BookingHostPhotoResponse> upload_booking_host_photo(id, upload_booking_host_photo_request, opts)

Upload a Booking.com host photo or company logo

Set the host photo (or company logo) on one Booking.com property's host profile. Send the image's URL: Repull downloads it and uploads it to Booking.com, replacing the current photo. JPEG or PNG at a public URL, up to 15 MB; Booking.com refuses images that are too small (`422 booking_rejected`, \"image pixel size too small\"). For a file on your machine, get a URL first with `POST /v1/listings/{id}/photos/upload-url`.  `photoUrl` in the answer is Booking.com's own copy, resized by Booking.com.  The same can be done with `photoUrl` on `PUT …/host-profile`, or for many properties with `PUT /v1/channels/booking/host-profile`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::BookingComApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.
upload_booking_host_photo_request = Repull::UploadBookingHostPhotoRequest.new({url: 'https://example.com/host.jpg'}) # UploadBookingHostPhotoRequest | 
opts = {
  hotel_id: 'hotel_id_example' # String | Booking.com hotel id, when the listing is published under more than one property.
}

begin
  # Upload a Booking.com host photo or company logo
  result = api_instance.upload_booking_host_photo(id, upload_booking_host_photo_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->upload_booking_host_photo: #{e}"
end
```

#### Using the upload_booking_host_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingHostPhotoResponse>, Integer, Hash)> upload_booking_host_photo_with_http_info(id, upload_booking_host_photo_request, opts)

```ruby
begin
  # Upload a Booking.com host photo or company logo
  data, status_code, headers = api_instance.upload_booking_host_photo_with_http_info(id, upload_booking_host_photo_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingHostPhotoResponse>
rescue Repull::ApiError => e
  puts "Error when calling BookingComApi->upload_booking_host_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |
| **upload_booking_host_photo_request** | [**UploadBookingHostPhotoRequest**](UploadBookingHostPhotoRequest.md) |  |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one property. | [optional] |

### Return type

[**BookingHostPhotoResponse**](BookingHostPhotoResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json

