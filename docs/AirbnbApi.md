# Repull::AirbnbApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**accept_airbnb_alteration**](AirbnbApi.md#accept_airbnb_alteration) | **POST** /v1/channels/airbnb/alterations/{id}/accept | Accept Airbnb alteration |
| [**add_airbnb_property_photos**](AirbnbApi.md#add_airbnb_property_photos) | **POST** /v1/channels/airbnb/properties/{id}/photos | Add photos to an Airbnb property |
| [**airbnb_listing_action**](AirbnbApi.md#airbnb_listing_action) | **POST** /v1/channels/airbnb/listings/{id} | Listing action (delete/push/publish/unlist/relist/set_sync_category) |
| [**airbnb_reservation_action**](AirbnbApi.md#airbnb_reservation_action) | **POST** /v1/channels/airbnb/reservations/{code} | Accept, decline or cancel an Airbnb reservation |
| [**airbnb_setup**](AirbnbApi.md#airbnb_setup) | **POST** /v1/channels/airbnb/setup | Airbnb multi-unit property setup actions |
| [**bulk_decide_airbnb_optimize_opportunities**](AirbnbApi.md#bulk_decide_airbnb_optimize_opportunities) | **POST** /v1/channels/airbnb/optimize/bulk | Opt in or out of many Optimize for Airbnb opportunities |
| [**cancel_airbnb_alteration**](AirbnbApi.md#cancel_airbnb_alteration) | **POST** /v1/channels/airbnb/alterations/{id}/cancel | Cancel Airbnb alteration |
| [**create_airbnb_alteration**](AirbnbApi.md#create_airbnb_alteration) | **POST** /v1/channels/airbnb/alterations | Create Airbnb alteration |
| [**create_airbnb_listing_room**](AirbnbApi.md#create_airbnb_listing_room) | **POST** /v1/channels/airbnb/listings/{id}/rooms | Create an Airbnb room |
| [**create_airbnb_offer**](AirbnbApi.md#create_airbnb_offer) | **POST** /v1/channels/airbnb/offers | Create Airbnb special offer or pre-approval |
| [**decide_airbnb_optimize_opportunity**](AirbnbApi.md#decide_airbnb_optimize_opportunity) | **POST** /v1/channels/airbnb/listings/{id}/optimize/{opportunityId} | Opt in or out of an Optimize for Airbnb opportunity |
| [**decline_airbnb_alteration**](AirbnbApi.md#decline_airbnb_alteration) | **POST** /v1/channels/airbnb/alterations/{id}/decline | Decline Airbnb alteration |
| [**delete_airbnb_listing_contract**](AirbnbApi.md#delete_airbnb_listing_contract) | **DELETE** /v1/channels/airbnb/listings/{id}/contracts/{locale} | Delete Airbnb listing contract file |
| [**delete_airbnb_listing_photo**](AirbnbApi.md#delete_airbnb_listing_photo) | **DELETE** /v1/channels/airbnb/listings/{id}/photos | Delete an Airbnb photo |
| [**delete_airbnb_listing_room**](AirbnbApi.md#delete_airbnb_listing_room) | **DELETE** /v1/channels/airbnb/listings/{id}/rooms | Delete an Airbnb room |
| [**delete_airbnb_property_photo**](AirbnbApi.md#delete_airbnb_property_photo) | **DELETE** /v1/channels/airbnb/properties/{id}/photos | Delete an Airbnb property photo |
| [**disable_airbnb_listing_seamless_entry**](AirbnbApi.md#disable_airbnb_listing_seamless_entry) | **DELETE** /v1/channels/airbnb/listings/{id}/seamless-entry | Turn Airbnb Seamless Entry off |
| [**edit_airbnb_review**](AirbnbApi.md#edit_airbnb_review) | **PUT** /v1/channels/airbnb/reviews/{id} | Submit your review of a guest (publishes, final) |
| [**get_airbnb_alteration**](AirbnbApi.md#get_airbnb_alteration) | **GET** /v1/channels/airbnb/alterations/{id} | Get Airbnb alteration |
| [**get_airbnb_booking_settings**](AirbnbApi.md#get_airbnb_booking_settings) | **GET** /v1/channels/airbnb/listings/{id}/booking-settings | Get Airbnb booking settings |
| [**get_airbnb_checkin_guide**](AirbnbApi.md#get_airbnb_checkin_guide) | **GET** /v1/channels/airbnb/listings/{id}/checkin-guide | Get Airbnb check-in guide |
| [**get_airbnb_checkout_guide**](AirbnbApi.md#get_airbnb_checkout_guide) | **GET** /v1/channels/airbnb/listings/{id}/checkout-guide | Get Airbnb checkout guide |
| [**get_airbnb_connection**](AirbnbApi.md#get_airbnb_connection) | **GET** /v1/channels/airbnb/connection | Get Airbnb connection state |
| [**get_airbnb_content_reviews**](AirbnbApi.md#get_airbnb_content_reviews) | **GET** /v1/channels/airbnb/listings/{id}/content-reviews | Get Airbnb content review |
| [**get_airbnb_house_rules**](AirbnbApi.md#get_airbnb_house_rules) | **GET** /v1/channels/airbnb/listings/{id}/house-rules | Get Airbnb house rules |
| [**get_airbnb_listing**](AirbnbApi.md#get_airbnb_listing) | **GET** /v1/channels/airbnb/listings/{id} | Get Airbnb listing |
| [**get_airbnb_listing_availability**](AirbnbApi.md#get_airbnb_listing_availability) | **GET** /v1/channels/airbnb/listings/{id}/availability | Get Airbnb availability |
| [**get_airbnb_listing_cancellation**](AirbnbApi.md#get_airbnb_listing_cancellation) | **GET** /v1/channels/airbnb/listings/{id}/cancellation | Get the Airbnb cancellation policy |
| [**get_airbnb_listing_contract**](AirbnbApi.md#get_airbnb_listing_contract) | **GET** /v1/channels/airbnb/listings/{id}/contracts | Get Airbnb listing contract |
| [**get_airbnb_listing_details**](AirbnbApi.md#get_airbnb_listing_details) | **GET** /v1/channels/airbnb/listings/{id}/details | Get Airbnb listing details |
| [**get_airbnb_listing_fees**](AirbnbApi.md#get_airbnb_listing_fees) | **GET** /v1/channels/airbnb/listings/{id}/fees | Get Airbnb fees |
| [**get_airbnb_listing_optimize**](AirbnbApi.md#get_airbnb_listing_optimize) | **GET** /v1/channels/airbnb/listings/{id}/optimize | Get Optimize for Airbnb for a listing |
| [**get_airbnb_listing_pricing**](AirbnbApi.md#get_airbnb_listing_pricing) | **GET** /v1/channels/airbnb/listings/{id}/pricing | Get Airbnb pricing |
| [**get_airbnb_listing_quality**](AirbnbApi.md#get_airbnb_listing_quality) | **GET** /v1/channels/airbnb/listings/{id}/quality | Get Airbnb listing quality |
| [**get_airbnb_listing_seamless_entry**](AirbnbApi.md#get_airbnb_listing_seamless_entry) | **GET** /v1/channels/airbnb/listings/{id}/seamless-entry | Get Airbnb Seamless Entry for a listing |
| [**get_airbnb_listing_settings**](AirbnbApi.md#get_airbnb_listing_settings) | **GET** /v1/channels/airbnb/listings/{id}/settings | Get Airbnb listing settings |
| [**get_airbnb_listing_taxes**](AirbnbApi.md#get_airbnb_listing_taxes) | **GET** /v1/channels/airbnb/listings/{id}/taxes | Get Airbnb taxes |
| [**get_airbnb_location**](AirbnbApi.md#get_airbnb_location) | **GET** /v1/channels/airbnb/listings/{id}/location | Get the Airbnb location |
| [**get_airbnb_offer**](AirbnbApi.md#get_airbnb_offer) | **GET** /v1/channels/airbnb/offers | Get Airbnb special offer |
| [**get_airbnb_property**](AirbnbApi.md#get_airbnb_property) | **GET** /v1/channels/airbnb/properties/{id} | Get an Airbnb multi-unit property |
| [**get_airbnb_reservation**](AirbnbApi.md#get_airbnb_reservation) | **GET** /v1/channels/airbnb/reservations/{code} | Get Airbnb reservation |
| [**get_airbnb_thread**](AirbnbApi.md#get_airbnb_thread) | **GET** /v1/channels/airbnb/messaging/{threadId} | Get Airbnb thread |
| [**list_airbnb_alterations**](AirbnbApi.md#list_airbnb_alterations) | **GET** /v1/channels/airbnb/alterations | List Airbnb alterations |
| [**list_airbnb_listing_amenities**](AirbnbApi.md#list_airbnb_listing_amenities) | **GET** /v1/channels/airbnb/listings/{id}/amenities | List Airbnb amenities |
| [**list_airbnb_listing_descriptions**](AirbnbApi.md#list_airbnb_listing_descriptions) | **GET** /v1/channels/airbnb/listings/{id}/descriptions | List Airbnb descriptions |
| [**list_airbnb_listing_permits**](AirbnbApi.md#list_airbnb_listing_permits) | **GET** /v1/channels/airbnb/listings/{id}/permits | List Airbnb permits and licences |
| [**list_airbnb_listing_photos**](AirbnbApi.md#list_airbnb_listing_photos) | **GET** /v1/channels/airbnb/listings/{id}/photos | List Airbnb photos |
| [**list_airbnb_listing_rooms**](AirbnbApi.md#list_airbnb_listing_rooms) | **GET** /v1/channels/airbnb/listings/{id}/rooms | List Airbnb rooms |
| [**list_airbnb_listing_safety_disclosures**](AirbnbApi.md#list_airbnb_listing_safety_disclosures) | **GET** /v1/channels/airbnb/listings/{id}/safety-disclosures | List guest-safety disclosures |
| [**list_airbnb_listings**](AirbnbApi.md#list_airbnb_listings) | **GET** /v1/channels/airbnb/listings | List Airbnb listings |
| [**list_airbnb_optimize_opportunities**](AirbnbApi.md#list_airbnb_optimize_opportunities) | **GET** /v1/channels/airbnb/optimize | List Optimize for Airbnb opportunities across the workspace |
| [**list_airbnb_property_photos**](AirbnbApi.md#list_airbnb_property_photos) | **GET** /v1/channels/airbnb/properties/{id}/photos | List an Airbnb property&#39;s photos |
| [**list_airbnb_reservations**](AirbnbApi.md#list_airbnb_reservations) | **GET** /v1/channels/airbnb/reservations | List Airbnb reservations |
| [**list_airbnb_reviews**](AirbnbApi.md#list_airbnb_reviews) | **GET** /v1/channels/airbnb/reviews | List Airbnb reviews |
| [**list_airbnb_thread_messages**](AirbnbApi.md#list_airbnb_thread_messages) | **GET** /v1/channels/airbnb/messaging/{threadId}/messages | Get Airbnb messages |
| [**list_airbnb_threads**](AirbnbApi.md#list_airbnb_threads) | **GET** /v1/channels/airbnb/messaging | List Airbnb message threads |
| [**list_airbnb_transactions**](AirbnbApi.md#list_airbnb_transactions) | **GET** /v1/channels/airbnb/transactions | List Airbnb transactions (settlement ledger) |
| [**map_airbnb_listing**](AirbnbApi.md#map_airbnb_listing) | **POST** /v1/channels/airbnb/listings/map | Map an Airbnb listing to a Repull listing |
| [**reorder_airbnb_listing_photos**](AirbnbApi.md#reorder_airbnb_listing_photos) | **PUT** /v1/channels/airbnb/listings/{id}/photos/order | Reorder the Airbnb photo tour |
| [**respond_airbnb_review**](AirbnbApi.md#respond_airbnb_review) | **POST** /v1/channels/airbnb/reviews/{id}/respond | Respond to Airbnb review |
| [**respond_airbnb_review_legacy**](AirbnbApi.md#respond_airbnb_review_legacy) | **POST** /v1/channels/airbnb/reviews | Respond to / submit Airbnb review (legacy) |
| [**send_airbnb_message**](AirbnbApi.md#send_airbnb_message) | **POST** /v1/channels/airbnb/messaging/{threadId}/messages | Send Airbnb message |
| [**set_airbnb_listing_contract_reasons**](AirbnbApi.md#set_airbnb_listing_contract_reasons) | **PUT** /v1/channels/airbnb/listings/{id}/contracts | Set Airbnb listing contract reasons |
| [**set_airbnb_listing_cover_photo**](AirbnbApi.md#set_airbnb_listing_cover_photo) | **PUT** /v1/channels/airbnb/listings/{id}/photos/cover | Set the Airbnb cover photo |
| [**sync_airbnb_transactions**](AirbnbApi.md#sync_airbnb_transactions) | **POST** /v1/channels/airbnb/transactions | Refresh Airbnb transactions |
| [**update_airbnb_booking_settings**](AirbnbApi.md#update_airbnb_booking_settings) | **PUT** /v1/channels/airbnb/listings/{id}/booking-settings | Update Airbnb booking settings |
| [**update_airbnb_checkin_guide**](AirbnbApi.md#update_airbnb_checkin_guide) | **PUT** /v1/channels/airbnb/listings/{id}/checkin-guide | Replace the steps of an Airbnb check-in guide |
| [**update_airbnb_checkout_guide**](AirbnbApi.md#update_airbnb_checkout_guide) | **PUT** /v1/channels/airbnb/listings/{id}/checkout-guide | Update the Airbnb checkout requests |
| [**update_airbnb_house_rules**](AirbnbApi.md#update_airbnb_house_rules) | **PUT** /v1/channels/airbnb/listings/{id}/house-rules | Update Airbnb house rules |
| [**update_airbnb_listing_amenities**](AirbnbApi.md#update_airbnb_listing_amenities) | **PUT** /v1/channels/airbnb/listings/{id}/amenities | Update Airbnb amenities |
| [**update_airbnb_listing_availability**](AirbnbApi.md#update_airbnb_listing_availability) | **PUT** /v1/channels/airbnb/listings/{id}/availability | Update Airbnb availability |
| [**update_airbnb_listing_cancellation**](AirbnbApi.md#update_airbnb_listing_cancellation) | **PUT** /v1/channels/airbnb/listings/{id}/cancellation | Update the Airbnb cancellation policy |
| [**update_airbnb_listing_description**](AirbnbApi.md#update_airbnb_listing_description) | **PUT** /v1/channels/airbnb/listings/{id}/descriptions | Update an Airbnb description for one locale |
| [**update_airbnb_listing_details**](AirbnbApi.md#update_airbnb_listing_details) | **PUT** /v1/channels/airbnb/listings/{id}/details | Update property type, quiet hours, check-in method, capacity, bedrooms, beds, bathrooms, house manual, directions, Wi-Fi or nickname |
| [**update_airbnb_listing_fees**](AirbnbApi.md#update_airbnb_listing_fees) | **PUT** /v1/channels/airbnb/listings/{id}/fees | Update Airbnb fees |
| [**update_airbnb_listing_permits**](AirbnbApi.md#update_airbnb_listing_permits) | **PUT** /v1/channels/airbnb/listings/{id}/permits | Answer Airbnb permit questions |
| [**update_airbnb_listing_photo**](AirbnbApi.md#update_airbnb_listing_photo) | **PATCH** /v1/channels/airbnb/listings/{id}/photos | Update an Airbnb photo |
| [**update_airbnb_listing_pricing**](AirbnbApi.md#update_airbnb_listing_pricing) | **PUT** /v1/channels/airbnb/listings/{id}/pricing | Update Airbnb pricing |
| [**update_airbnb_listing_room**](AirbnbApi.md#update_airbnb_listing_room) | **PUT** /v1/channels/airbnb/listings/{id}/rooms | Update an Airbnb room |
| [**update_airbnb_listing_safety_disclosures**](AirbnbApi.md#update_airbnb_listing_safety_disclosures) | **PUT** /v1/channels/airbnb/listings/{id}/safety-disclosures | Update guest-safety disclosures |
| [**update_airbnb_listing_seamless_entry**](AirbnbApi.md#update_airbnb_listing_seamless_entry) | **PUT** /v1/channels/airbnb/listings/{id}/seamless-entry | Turn Airbnb Seamless Entry on or off, or set the backup instruction |
| [**update_airbnb_message**](AirbnbApi.md#update_airbnb_message) | **PATCH** /v1/channels/airbnb/messaging/{threadId}/messages/{messageId} | Edit / react to / mark an Airbnb message |
| [**update_airbnb_property**](AirbnbApi.md#update_airbnb_property) | **PUT** /v1/channels/airbnb/properties/{id} | Update an Airbnb multi-unit property |
| [**update_airbnb_property_photo**](AirbnbApi.md#update_airbnb_property_photo) | **PATCH** /v1/channels/airbnb/properties/{id}/photos | Update an Airbnb property photo |
| [**upload_airbnb_listing_contract**](AirbnbApi.md#upload_airbnb_listing_contract) | **PUT** /v1/channels/airbnb/listings/{id}/contracts/{locale} | Upload Airbnb listing contract file |
| [**upload_airbnb_listing_photos**](AirbnbApi.md#upload_airbnb_listing_photos) | **POST** /v1/channels/airbnb/listings/{id}/photos | Upload photos to Airbnb |
| [**withdraw_airbnb_offer**](AirbnbApi.md#withdraw_airbnb_offer) | **DELETE** /v1/channels/airbnb/offers | Withdraw Airbnb special offer |


## accept_airbnb_alteration

> <AcceptAirbnbAlteration200Response> accept_airbnb_alteration(id, opts)

Accept Airbnb alteration

Accept a pending Airbnb reservation alteration. **Write-side** — calls Airbnb upstream (`respondToAlteration`) to approve the proposed date / guest-count / price change. Requires a connected Airbnb host for the workspace (else `404 no_connection`) and that the alteration id belongs to a reservation in your workspace (else `404 not_found`). No request body is required. The reservation, its tasks and `reservation.*` webhooks move once, and the alteration reads back answered right away.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Airbnb alteration id (the `alterationId` from a `GET /v1/channels/airbnb/alterations` row).
opts = {
  body: { ... } # Object | 
}

begin
  # Accept Airbnb alteration
  result = api_instance.accept_airbnb_alteration(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->accept_airbnb_alteration: #{e}"
end
```

#### Using the accept_airbnb_alteration_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AcceptAirbnbAlteration200Response>, Integer, Hash)> accept_airbnb_alteration_with_http_info(id, opts)

```ruby
begin
  # Accept Airbnb alteration
  data, status_code, headers = api_instance.accept_airbnb_alteration_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AcceptAirbnbAlteration200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->accept_airbnb_alteration_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Airbnb alteration id (the &#x60;alterationId&#x60; from a &#x60;GET /v1/channels/airbnb/alterations&#x60; row). |  |
| **body** | **Object** |  | [optional] |

### Return type

[**AcceptAirbnbAlteration200Response**](AcceptAirbnbAlteration200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## add_airbnb_property_photos

> <AddAirbnbPropertyPhotos201Response> add_airbnb_property_photos(id, add_airbnb_property_photos_request)

Add photos to an Airbnb property

The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (`/v1/channels/airbnb/listings/{id}/photos`), and a room needs its own photos even when the property has a full set.  Add photos by public `https://` url (Airbnb fetches them). Each goes to the end of its `collection` (`additional` unless you name `overview`). Up to 20 per request. Returns every photo of the property afterwards. Needs Full access.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = '1516536547027629608' # String | The Airbnb property id, or `airbnb:<propertyId>`.
add_airbnb_property_photos_request = Repull::AddAirbnbPropertyPhotosRequest.new({photos: [Repull::AddAirbnbPropertyPhotosRequestPhotosInner.new({url: 'url_example'})]}) # AddAirbnbPropertyPhotosRequest | 

begin
  # Add photos to an Airbnb property
  result = api_instance.add_airbnb_property_photos(id, add_airbnb_property_photos_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->add_airbnb_property_photos: #{e}"
end
```

#### Using the add_airbnb_property_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AddAirbnbPropertyPhotos201Response>, Integer, Hash)> add_airbnb_property_photos_with_http_info(id, add_airbnb_property_photos_request)

```ruby
begin
  # Add photos to an Airbnb property
  data, status_code, headers = api_instance.add_airbnb_property_photos_with_http_info(id, add_airbnb_property_photos_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AddAirbnbPropertyPhotos201Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->add_airbnb_property_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;. |  |
| **add_airbnb_property_photos_request** | [**AddAirbnbPropertyPhotosRequest**](AddAirbnbPropertyPhotosRequest.md) |  |  |

### Return type

[**AddAirbnbPropertyPhotos201Response**](AddAirbnbPropertyPhotos201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## airbnb_listing_action

> <AirbnbListingAction200Response> airbnb_listing_action(id, opts)

Listing action (delete/push/publish/unlist/relist/set_sync_category)

Apply a state action to a listing by id. The path `id` is the canonical Repull listing id.  **`delete` here never touches Airbnb. Read this before you call it.**  | | `action: \"delete\"` (this endpoint) | `action: \"unlist\"` (this endpoint) | |---|---|---| | What it changes | The Repull record | The live Airbnb listing | | Calls Airbnb | **No. Never.** | Yes | | The guest-facing listing | Stays live and keeps taking bookings | **Goes down** and stops taking bookings | | Billing and plan limits | No longer billed, no longer counts toward the cap | Unchanged | | API access to the listing | `403 listing_inactive` until reactivated | Unchanged — you can still read and write it | | Reverse it with | `PATCH /v1/listings/{id}` `{ \"active\": true }` | `action: \"relist\"` | | Data kept | Yes; activating imports anything missing, including the calendar | Yes |  Neither one deletes anything on Airbnb. **There is no endpoint on this API that deletes an Airbnb listing** — the word `delete` on this route means \"deactivate the Repull record\" and nothing else.  `delete` is idempotent. To take a listing off the market on every channel at once — Airbnb and Booking.com together — use `POST /v1/listings/{id}/offline`.  `unlist` calls Airbnb and **takes the live listing down**: it is deactivated with a valid deactivation reason and then READ BACK, so \"Airbnb accepted the call but the listing is still live\" is reported as a failure rather than a success. Requires `airbnbConnectionId` — a listing can be connected to more than one Airbnb listing, and taking down the wrong one is not undoable through this API. `relist` puts it back up (re-enables sync and makes the listing available again); it does not push content.  `relist` goes through the channel-publish billing gate and `unlist` does not, so on a workspace whose subscription has lapsed a listing can be taken down and not put back until billing is sorted out. That refusal comes back as `402` with the action that fixes it — never as an Airbnb error, because retrying and reconnecting Airbnb do nothing for it.  `push` / `publish` push the listing's content to Airbnb via the same host-side sync orchestrator as `POST /v1/listings/{id}/publish/airbnb` — pass `airbnbConnectionId` to update an already-mapped Airbnb listing, or `hostId` to create + publish a new one under that host. `force` re-pushes every field, ignoring dirty-field tracking. The result is per-section: see `AirbnbPublishResult`.  `set_sync_category` switches what Airbnb lets Repull manage on the listing: `{ \"action\": \"set_sync_category\", \"syncCategory\": \"sync_all\" }` (content, rates and availability) or `\"sync_rates_and_availability\"` (rates and availability only; the host edits content on Airbnb). Airbnb may refuse `sync_rates_and_availability`: on a tested listing it answered `synchronization_category must be one of [sync_all, none]`, returned as `422 airbnb_rejected`, and the listing kept its category; `sync_all` is the switch that works. `none` is not offered: it would stop API management of the listing. Repull sends the switch to Airbnb, reads the listing back, and returns and stores the category Airbnb reports, so `GET /v1/channels/airbnb/listings/{id}` shows it right away. If Airbnb accepts the call but the read-back still shows the old category, the answer is `422 airbnb_rejected`. `none` (disconnect) is not offered: a listing in `none` refuses every API write. `airbnbConnectionId` is optional (defaults to the primary connection). Needs a Full access Airbnb connection: Read only and Messaging & reviews connections get `403 insufficient_access` and nothing is sent. Some listings accept only `sync_all`; Airbnb refusing the value is `422 airbnb_rejected` with its reason, and the listing keeps its category.  Any other action (e.g. `pull`) returns a structured 422 naming the supported actions.  Returns `403 listing_inactive` for `push`/`publish`/`unlist`/`relist`/`set_sync_category` when the listing is inactive. `delete` (deactivation) is always accepted.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  airbnb_listing_action_request: Repull::AirbnbListingActionRequest.new({action: 'action_example'}) # AirbnbListingActionRequest | 
}

begin
  # Listing action (delete/push/publish/unlist/relist/set_sync_category)
  result = api_instance.airbnb_listing_action(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->airbnb_listing_action: #{e}"
end
```

#### Using the airbnb_listing_action_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbListingAction200Response>, Integer, Hash)> airbnb_listing_action_with_http_info(id, opts)

```ruby
begin
  # Listing action (delete/push/publish/unlist/relist/set_sync_category)
  data, status_code, headers = api_instance.airbnb_listing_action_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbListingAction200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->airbnb_listing_action_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **airbnb_listing_action_request** | [**AirbnbListingActionRequest**](AirbnbListingActionRequest.md) |  | [optional] |

### Return type

[**AirbnbListingAction200Response**](AirbnbListingAction200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## airbnb_reservation_action

> <AirbnbReservationAction200Response> airbnb_reservation_action(code, airbnb_reservation_action_request, opts)

Accept, decline or cancel an Airbnb reservation

Act on an Airbnb reservation by its Airbnb confirmation code. **Write-side** — calls Airbnb upstream, as the Airbnb account that owns the booking.  - `accept` — accept a pending booking request. - `decline` — decline a pending booking request. Requires `reason` (one of Airbnb's decline reasons) and `message` (sent to the guest, at most 500 characters). - `cancel` — **deprecated: use `POST /v1/reservations/{id}/cancel` with `reasonCode`** (and `dryRun` to preview). This action now runs that same path and answers in its shape. Requires `reason` (one of Airbnb's host-cancellation reasons). **Host cancellations carry Airbnb penalties.**  The body is validated before anything reaches Airbnb; unknown fields are refused. There is no `pre-approve` action: a pre-approval answers an inquiry, which has no confirmation code — use `POST /v1/conversations/{id}/pre-approval`. For accept/decline, `POST /v1/reservations/{id}/accept` and `/decline` do the same by Repull id and keep the reservation in Repull in sync.  Airbnb refusals are mapped rather than returned as a 500: a request that already moved on is `409 request_no_longer_pending` (do not retry), an expired one `409 request_expired`, any other refusal `422 airbnb_rejected` with Airbnb's reason.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Send `Idempotency-Key` to make a retry safe.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
code = 'code_example' # String | Airbnb confirmation code, e.g. `HMEXAMPLE2`.
airbnb_reservation_action_request = Repull::AirbnbReservationActionRequest.new({action: 'accept'}) # AirbnbReservationActionRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Accept, decline or cancel an Airbnb reservation
  result = api_instance.airbnb_reservation_action(code, airbnb_reservation_action_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->airbnb_reservation_action: #{e}"
end
```

#### Using the airbnb_reservation_action_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbReservationAction200Response>, Integer, Hash)> airbnb_reservation_action_with_http_info(code, airbnb_reservation_action_request, opts)

```ruby
begin
  # Accept, decline or cancel an Airbnb reservation
  data, status_code, headers = api_instance.airbnb_reservation_action_with_http_info(code, airbnb_reservation_action_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbReservationAction200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->airbnb_reservation_action_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** | Airbnb confirmation code, e.g. &#x60;HMEXAMPLE2&#x60;. |  |
| **airbnb_reservation_action_request** | [**AirbnbReservationActionRequest**](AirbnbReservationActionRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**AirbnbReservationAction200Response**](AirbnbReservationAction200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## airbnb_setup

> Hash&lt;String, Object&gt; airbnb_setup(airbnb_setup_request, opts)

Airbnb multi-unit property setup actions

Build and manage an Airbnb **multi-unit property**: one building (a B&B, a serviced-apartment block) whose bookable rooms are listings. The property owns the settings every room shares — address, check-in/out, house rules (pets, events, commercial photography, lock-up), Instant Book, the cancellation policy, directions and the house manual — and its own photos and spaces. Each room keeps its name, texts, photos, amenities, price, calendar and units. A property is listed in `GET /v1/hotels` as `airbnb:<propertyId>`; `GET /v1/channels/airbnb/properties/{id}` shows it in full.  Select the step with `action`. Every action needs a **Full access** Airbnb connection (`403 forbidden` otherwise; nothing is changed).  ## Building a property  - `create-property` — create a property (`type`: `BNB` or `SERVICED_APARTMENT`; optional `name`). When the workspace has several Airbnb accounts, send `host_id`. Send `listing_id` to copy that Airbnb listing's address, check-in/out, pets/events rules and cancellation policy to the new property (`seeded` names what was copied). The property starts `in_progress`, not visible to guests. Send an `Idempotency-Key`: a retry with the same key returns the same property instead of creating a second one. Returns 201. - `add-room` — create a Repull listing on Airbnb as a NEW room inside the property (`property_id`, `listing_id`). The room takes the property's shared settings, so the listing needs no address of its own. Returns 201 with `pricingReadyAfter`: Airbnb can refuse prices for a new room for up to 24 hours; prices it refused are sent again after that, automatically. - `link-listing` — move an EXISTING Airbnb listing into the property (`property_id`, `listing_id`). **Linking replaces the listing's shared settings with the property's**, and its name and summary become the room's; send `replace_settings: true` to accept that (`422 confirmation_required` otherwise). `replacedFromProperty` names what the property now sets. Repull pulls the room again; each change arrives as a `listing.updated` webhook. - `unlink-listing` — take a linked listing out of the property (`property_id`, `listing_id`). Airbnb restores only its title, not the settings linking replaced. A room created inside the property cannot be unlinked (`409 airbnb_room_cannot_unlink`). - `activate` — activate the property (`property_id`). **One-way.** The property turns `published` by itself once one of its rooms is published. - `delete-property` — delete the property AND every room in it (`property_id`, plus `confirm` equal to the property id). Refused with `409 property_has_upcoming_reservations` while any room has an upcoming stay. Cannot be undone.  ## Limits  A property holds at most **30 rooms**, or **5** for a B&B in France. `add-room` and `link-listing` check Airbnb's live count first and answer `409 airbnb_property_full`. Property ids are 19 digits: always send and store them as **strings**.  ## Instant Book  Instant Book is the property's setting. A property with rooms connected through an API can stay on Instant Book even when asked to turn it off, unless the connection is allowed Request to Book by Airbnb; Repull reads it back and says so in `warnings` (`instant_book_required_for_api_rooms`).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
airbnb_setup_request = Repull::AirbnbSetupRequest.new({action: 'create-property'}) # AirbnbSetupRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Airbnb multi-unit property setup actions
  result = api_instance.airbnb_setup(airbnb_setup_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->airbnb_setup: #{e}"
end
```

#### Using the airbnb_setup_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(Hash&lt;String, Object&gt;, Integer, Hash)> airbnb_setup_with_http_info(airbnb_setup_request, opts)

```ruby
begin
  # Airbnb multi-unit property setup actions
  data, status_code, headers = api_instance.airbnb_setup_with_http_info(airbnb_setup_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => Hash&lt;String, Object&gt;
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->airbnb_setup_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb_setup_request** | [**AirbnbSetupRequest**](AirbnbSetupRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

**Hash&lt;String, Object&gt;**

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## bulk_decide_airbnb_optimize_opportunities

> <AirbnbOptimizeBulkResponse> bulk_decide_airbnb_optimize_opportunities(airbnb_optimize_bulk_request)

Opt in or out of many Optimize for Airbnb opportunities

Opt up to 100 opportunities in (`activated: true`) or out (`activated: false`) in one call. Each item works like `POST /v1/channels/airbnb/listings/{id}/optimize/{opportunityId}` and gets its own result — `ok`, the `status` the single call would answer and, on failure, `error.code` (the same `optimize_*` codes) — so one refusal doesn't stop the rest. An item with `status: 202` was accepted by Airbnb while its nights are still being closed on the other channels.  Items not reached within the call, or skipped after Airbnb refused the feature for the whole app, come back in `deferred`: send them again. Any inactive listing refuses the whole request with `403 listing_inactive`, naming every one.  Guide: https://repull.dev/docs/channels/airbnb-optimize

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
airbnb_optimize_bulk_request = Repull::AirbnbOptimizeBulkRequest.new({activated: false, items: [Repull::AirbnbOptimizeBulkRequestItemsInner.new({listing_id: 12345, opportunity_id: 'opportunity_id_example'})]}) # AirbnbOptimizeBulkRequest | 

begin
  # Opt in or out of many Optimize for Airbnb opportunities
  result = api_instance.bulk_decide_airbnb_optimize_opportunities(airbnb_optimize_bulk_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->bulk_decide_airbnb_optimize_opportunities: #{e}"
end
```

#### Using the bulk_decide_airbnb_optimize_opportunities_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbOptimizeBulkResponse>, Integer, Hash)> bulk_decide_airbnb_optimize_opportunities_with_http_info(airbnb_optimize_bulk_request)

```ruby
begin
  # Opt in or out of many Optimize for Airbnb opportunities
  data, status_code, headers = api_instance.bulk_decide_airbnb_optimize_opportunities_with_http_info(airbnb_optimize_bulk_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbOptimizeBulkResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->bulk_decide_airbnb_optimize_opportunities_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb_optimize_bulk_request** | [**AirbnbOptimizeBulkRequest**](AirbnbOptimizeBulkRequest.md) |  |  |

### Return type

[**AirbnbOptimizeBulkResponse**](AirbnbOptimizeBulkResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## cancel_airbnb_alteration

> <CancelAirbnbAlteration200Response> cancel_airbnb_alteration(id, opts)

Cancel Airbnb alteration

Withdraw an alteration you proposed, before the other side has answered it. **Write-side** — calls Airbnb upstream (`respondToAlteration` with status `canceled`). Use this when you sent the wrong dates, guest count, price or listing: the alteration stops being pending instead of sitting there until the guest acts on it.  This is the third of Airbnb's three answers to a pending alteration, alongside `accept` and `decline`, and behaves identically to them: requires a connected Airbnb host for the workspace (else `404 no_connection`) and that the alteration id belongs to a reservation in your workspace (else `404 not_found`). No request body is required. The reservation, its tasks and `reservation.*` webhooks move once, and the alteration reads back answered right away.  Only an alteration you proposed can be withdrawn: one the guest proposed is refused before Airbnb (`422 airbnb_rejected`, `reason: not_host_proposal`) — decline it instead. One already answered is `422 airbnb_rejected` with `reason: alteration_not_pending`. Otherwise Airbnb decides, and its own reason comes back in `message`.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Airbnb alteration id (the `alterationId` from a `GET /v1/channels/airbnb/alterations` row).
opts = {
  body: { ... } # Object | 
}

begin
  # Cancel Airbnb alteration
  result = api_instance.cancel_airbnb_alteration(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->cancel_airbnb_alteration: #{e}"
end
```

#### Using the cancel_airbnb_alteration_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CancelAirbnbAlteration200Response>, Integer, Hash)> cancel_airbnb_alteration_with_http_info(id, opts)

```ruby
begin
  # Cancel Airbnb alteration
  data, status_code, headers = api_instance.cancel_airbnb_alteration_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CancelAirbnbAlteration200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->cancel_airbnb_alteration_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Airbnb alteration id (the &#x60;alterationId&#x60; from a &#x60;GET /v1/channels/airbnb/alterations&#x60; row). |  |
| **body** | **Object** |  | [optional] |

### Return type

[**CancelAirbnbAlteration200Response**](CancelAirbnbAlteration200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_airbnb_alteration

> <AirbnbAlteration> create_airbnb_alteration(airbnb_alteration_create_request)

Create Airbnb alteration

Propose a change to an existing Airbnb reservation: new dates, a new guest count, a new total price, or a move to a different listing. **Write-side** — calls Airbnb upstream. Requires a connected Airbnb host for the workspace, else `404 no_connection`.  The body is validated before anything reaches Airbnb. `confirmation_code` is required and **at least one** of `check_in`, `check_out`, `number_of_guests`, `total_price` or `listing_id` must be sent with it — an alteration that changes nothing is `422 invalid_params`, not a request Airbnb is asked to act on. Unknown fields are refused rather than ignored, so a misspelling can never look like a successful write.  **Listing transfer.** `listing_id` moves the reservation to another listing in your workspace. Send the **Repull** listing id (the `id` from `GET /v1/properties`); Repull checks you own it, that it is active and connected to Airbnb, translates it to the Airbnb listing id and sends it upstream. Callers who hold the Airbnb-side id instead may send `airbnb_listing_id`. **Airbnb decides** whether to honour a listing change on an alteration — Repull sends it and reports Airbnb’s answer; a refusal comes back as `422 airbnb_rejected` carrying Airbnb’s own message.  Returns `403 listing_inactive` when the reservation’s listing, or the listing it is being moved to, is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
airbnb_alteration_create_request = Repull::AirbnbAlterationCreateRequest.new({confirmation_code: 'HMEXAMPLE1'}) # AirbnbAlterationCreateRequest | 

begin
  # Create Airbnb alteration
  result = api_instance.create_airbnb_alteration(airbnb_alteration_create_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->create_airbnb_alteration: #{e}"
end
```

#### Using the create_airbnb_alteration_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbAlteration>, Integer, Hash)> create_airbnb_alteration_with_http_info(airbnb_alteration_create_request)

```ruby
begin
  # Create Airbnb alteration
  data, status_code, headers = api_instance.create_airbnb_alteration_with_http_info(airbnb_alteration_create_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbAlteration>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->create_airbnb_alteration_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **airbnb_alteration_create_request** | [**AirbnbAlterationCreateRequest**](AirbnbAlterationCreateRequest.md) |  |  |

### Return type

[**AirbnbAlteration**](AirbnbAlteration.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_airbnb_listing_room

> create_airbnb_listing_room(id, create_airbnb_listing_room_request)

Create an Airbnb room

Create a new room on an Airbnb listing, with its sleeping arrangement. **Write-side** — calls Airbnb upstream. Requires a connected Airbnb host, else `404 no_connection`.  The response is the room object as Airbnb returned it. The new room is also seeded into our own copy, so the very next `GET /rooms` shows it rather than waiting for the sync.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
create_airbnb_listing_room_request = Repull::CreateAirbnbListingRoomRequest.new({room_number: 37, room_type: 'bedroom'}) # CreateAirbnbListingRoomRequest | 

begin
  # Create an Airbnb room
  api_instance.create_airbnb_listing_room(id, create_airbnb_listing_room_request)
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->create_airbnb_listing_room: #{e}"
end
```

#### Using the create_airbnb_listing_room_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> create_airbnb_listing_room_with_http_info(id, create_airbnb_listing_room_request)

```ruby
begin
  # Create an Airbnb room
  data, status_code, headers = api_instance.create_airbnb_listing_room_with_http_info(id, create_airbnb_listing_room_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->create_airbnb_listing_room_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **create_airbnb_listing_room_request** | [**CreateAirbnbListingRoomRequest**](CreateAirbnbListingRoomRequest.md) |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_airbnb_offer

> <GetAirbnbOffer200Response> create_airbnb_offer(create_airbnb_offer_request, opts)

Create Airbnb special offer or pre-approval

Create a pre-approval or a special offer on an Airbnb thread, addressed by **Airbnb** ids. **Write-side** — calls Airbnb upstream. The Repull-id equivalents, which also update the inquiry in Repull, are `POST /v1/conversations/{id}/pre-approval` and `POST /v1/conversations/{id}/special-offers` — prefer those unless you only hold Airbnb ids.  - `type: \"preapproval\"` — let the guest book the dates and price they asked about. Requires `thread_id`; optional `block_instant_booking`. - `type: \"offer\"` — your own terms. Requires `thread_id`, `listing_id` (the **Airbnb** listing id, as a string), `start_date`, `nights`, `total_price` (whole stay, listing currency) and `guest_details` with `number_of_guests` (or `number_of_adults`; Airbnb counts adults + children).  The body is validated before anything reaches Airbnb (a `422 invalid_params` names the field), and unknown fields are refused. The legacy spellings `threadId` and `blockInstantBooking` still work. The request is sent as the Airbnb account that owns the thread or listing.  Airbnb refusals are mapped rather than returned as a 500: `409 inquiry_no_longer_open` / `inquiry_expired` when the inquiry moved on, `422 airbnb_rejected` with Airbnb’s reason otherwise, `403 connection_reauth_required` when the grant does not allow it.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Send `Idempotency-Key`: a repeat with the same key replays the first response instead of acting twice (a `409 idempotency_key_in_use` while the first is still running). A 5xx, a `429 airbnb_rate_limited` or a `403 connection_reauth_required` is not stored — nothing was done — so retrying with the same key reaches Airbnb again.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
create_airbnb_offer_request = Repull::CreateAirbnbOfferRequest.new({type: 'offer', thread_id: '2675957479'}) # CreateAirbnbOfferRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Create Airbnb special offer or pre-approval
  result = api_instance.create_airbnb_offer(create_airbnb_offer_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->create_airbnb_offer: #{e}"
end
```

#### Using the create_airbnb_offer_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbOffer200Response>, Integer, Hash)> create_airbnb_offer_with_http_info(create_airbnb_offer_request, opts)

```ruby
begin
  # Create Airbnb special offer or pre-approval
  data, status_code, headers = api_instance.create_airbnb_offer_with_http_info(create_airbnb_offer_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbOffer200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->create_airbnb_offer_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **create_airbnb_offer_request** | [**CreateAirbnbOfferRequest**](CreateAirbnbOfferRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**GetAirbnbOffer200Response**](GetAirbnbOffer200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## decide_airbnb_optimize_opportunity

> <AirbnbOptimizeDecisionResponse> decide_airbnb_optimize_opportunity(id, opportunity_id, airbnb_optimize_decision_request)

Opt in or out of an Optimize for Airbnb opportunity

Opt one Optimize for Airbnb opportunity in (`activated: true`) or out (`activated: false`).  **Opt-in:** Repull checks every stay night. Nights that are free are sent to Airbnb and held for Airbnb: while the booking period runs they are closed on every other connected channel, and when it ends the ones still free reopen. Booked, blocked or excluded nights are not held and come back in `declinedNights` with a reason. Pass `exclusions` (date ranges inside `stayPeriod`) to keep some nights open on your other channels.  **Opt-out:** possible at any time; the holds are released and the free nights reopen at once.  Answers `202` with a `warning` when Airbnb has the opt-in but the nights are not closed on every other channel yet — Repull keeps trying every hour (see `holds[].channels[].state`).  Errors: `404 optimize_opportunity_not_found`, `404 optimize_no_airbnb_link`, `409 optimize_opportunity_gone`, `409 optimize_booking_period_over`, `409 optimize_not_enabled` (Airbnb has not switched the feature on for this Airbnb account yet), `409 optimize_read_only_connection`, `422 optimize_invalid_exclusions`, `422 optimize_no_candidate_nights` (with `error.declinedNights`), `502 optimize_airbnb_failed`, `502 optimize_holds_failed` (the opt-in was withdrawn on Airbnb; retry).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-optimize

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 56 # Integer | Listing ID
opportunity_id = 'opportunity_id_example' # String | The opportunity's `id` from `GET /v1/channels/airbnb/listings/{id}/optimize`.
airbnb_optimize_decision_request = Repull::AirbnbOptimizeDecisionRequest.new({activated: false}) # AirbnbOptimizeDecisionRequest | 

begin
  # Opt in or out of an Optimize for Airbnb opportunity
  result = api_instance.decide_airbnb_optimize_opportunity(id, opportunity_id, airbnb_optimize_decision_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->decide_airbnb_optimize_opportunity: #{e}"
end
```

#### Using the decide_airbnb_optimize_opportunity_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbOptimizeDecisionResponse>, Integer, Hash)> decide_airbnb_optimize_opportunity_with_http_info(id, opportunity_id, airbnb_optimize_decision_request)

```ruby
begin
  # Opt in or out of an Optimize for Airbnb opportunity
  data, status_code, headers = api_instance.decide_airbnb_optimize_opportunity_with_http_info(id, opportunity_id, airbnb_optimize_decision_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbOptimizeDecisionResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->decide_airbnb_optimize_opportunity_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |
| **opportunity_id** | **String** | The opportunity&#39;s &#x60;id&#x60; from &#x60;GET /v1/channels/airbnb/listings/{id}/optimize&#x60;. |  |
| **airbnb_optimize_decision_request** | [**AirbnbOptimizeDecisionRequest**](AirbnbOptimizeDecisionRequest.md) |  |  |

### Return type

[**AirbnbOptimizeDecisionResponse**](AirbnbOptimizeDecisionResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## decline_airbnb_alteration

> <DeclineAirbnbAlteration200Response> decline_airbnb_alteration(id, opts)

Decline Airbnb alteration

Decline a pending Airbnb reservation alteration. **Write-side** — calls Airbnb upstream (`respondToAlteration`) to reject the proposed change. Requires a connected Airbnb host for the workspace (else `404 no_connection`) and that the alteration id belongs to a reservation in your workspace (else `404 not_found`). No request body is required. The reservation, its tasks and `reservation.*` webhooks move once, and the alteration reads back answered right away.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Airbnb alteration id (the `alterationId` from a `GET /v1/channels/airbnb/alterations` row).
opts = {
  body: { ... } # Object | 
}

begin
  # Decline Airbnb alteration
  result = api_instance.decline_airbnb_alteration(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->decline_airbnb_alteration: #{e}"
end
```

#### Using the decline_airbnb_alteration_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<DeclineAirbnbAlteration200Response>, Integer, Hash)> decline_airbnb_alteration_with_http_info(id, opts)

```ruby
begin
  # Decline Airbnb alteration
  data, status_code, headers = api_instance.decline_airbnb_alteration_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <DeclineAirbnbAlteration200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->decline_airbnb_alteration_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Airbnb alteration id (the &#x60;alterationId&#x60; from a &#x60;GET /v1/channels/airbnb/alterations&#x60; row). |  |
| **body** | **Object** |  | [optional] |

### Return type

[**DeclineAirbnbAlteration200Response**](DeclineAirbnbAlteration200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## delete_airbnb_listing_contract

> <DeleteAirbnbListingContract200Response> delete_airbnb_listing_contract(id, locale)

Delete Airbnb listing contract file

Remove one language's file. Deleting the last file deletes the whole contract (`contractDeleted: true`), reasons included. Sends `listing.contract.status_changed` with `status: \"deleted\"`. Needs Full access.  Guide: https://repull.dev/docs/channels/airbnb/contracts#delete-a-language.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.
locale = 'en' # String | The language of the file: `en`, `fr`, `de`, `pt-BR`… One file per language; guests see the one in their language.

begin
  # Delete Airbnb listing contract file
  result = api_instance.delete_airbnb_listing_contract(id, locale)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->delete_airbnb_listing_contract: #{e}"
end
```

#### Using the delete_airbnb_listing_contract_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<DeleteAirbnbListingContract200Response>, Integer, Hash)> delete_airbnb_listing_contract_with_http_info(id, locale)

```ruby
begin
  # Delete Airbnb listing contract file
  data, status_code, headers = api_instance.delete_airbnb_listing_contract_with_http_info(id, locale)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <DeleteAirbnbListingContract200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->delete_airbnb_listing_contract_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |
| **locale** | **String** | The language of the file: &#x60;en&#x60;, &#x60;fr&#x60;, &#x60;de&#x60;, &#x60;pt-BR&#x60;… One file per language; guests see the one in their language. |  |

### Return type

[**DeleteAirbnbListingContract200Response**](DeleteAirbnbListingContract200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## delete_airbnb_listing_photo

> <DeleteAirbnbListingPhoto200Response> delete_airbnb_listing_photo(id, photo_id)

Delete an Airbnb photo

Remove a single photo from an Airbnb listing. Pass the Airbnb-side photo id as `?photoId=`. **Write-side** — calls Airbnb upstream.  The photo is proven to belong to the listing named in the path first; a photo from another listing returns `404`. Airbnb refuses to delete a listing's last photo. Both stored copies drop the photo on success — `stored` reports whether that succeeded.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | 
photo_id = 'photo_id_example' # String | Airbnb-side photo id to delete.

begin
  # Delete an Airbnb photo
  result = api_instance.delete_airbnb_listing_photo(id, photo_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->delete_airbnb_listing_photo: #{e}"
end
```

#### Using the delete_airbnb_listing_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<DeleteAirbnbListingPhoto200Response>, Integer, Hash)> delete_airbnb_listing_photo_with_http_info(id, photo_id)

```ruby
begin
  # Delete an Airbnb photo
  data, status_code, headers = api_instance.delete_airbnb_listing_photo_with_http_info(id, photo_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <DeleteAirbnbListingPhoto200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->delete_airbnb_listing_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |
| **photo_id** | **String** | Airbnb-side photo id to delete. |  |

### Return type

[**DeleteAirbnbListingPhoto200Response**](DeleteAirbnbListingPhoto200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## delete_airbnb_listing_room

> <DeleteAirbnbListingRoom200Response> delete_airbnb_listing_room(id, room_id)

Delete an Airbnb room

Delete a room from an Airbnb listing, and its beds with it. **Write-side** — calls Airbnb upstream. Pass the Airbnb-side room id as `?roomId=`. Requires a connected Airbnb host, else `404 no_connection`.  The room is proven to belong to the listing named in the path first; a room from another listing returns `404`. Both stored copies drop the room on success — `stored` reports whether that succeeded.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
room_id = 'room_id_example' # String | Airbnb-side room id to delete.

begin
  # Delete an Airbnb room
  result = api_instance.delete_airbnb_listing_room(id, room_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->delete_airbnb_listing_room: #{e}"
end
```

#### Using the delete_airbnb_listing_room_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<DeleteAirbnbListingRoom200Response>, Integer, Hash)> delete_airbnb_listing_room_with_http_info(id, room_id)

```ruby
begin
  # Delete an Airbnb room
  data, status_code, headers = api_instance.delete_airbnb_listing_room_with_http_info(id, room_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <DeleteAirbnbListingRoom200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->delete_airbnb_listing_room_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **room_id** | **String** | Airbnb-side room id to delete. |  |

### Return type

[**DeleteAirbnbListingRoom200Response**](DeleteAirbnbListingRoom200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## delete_airbnb_property_photo

> <AddAirbnbPropertyPhotos201Response> delete_airbnb_property_photo(id, opts)

Delete an Airbnb property photo

The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (`/v1/channels/airbnb/listings/{id}/photos`), and a room needs its own photos even when the property has a full set.  Remove one photo (`?photo_id=`, or `{\"photo_id\": \"…\"}` in the body). Returns every photo left. Needs Full access.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = '1516536547027629608' # String | The Airbnb property id, or `airbnb:<propertyId>`.
opts = {
  photo_id: 'photo_id_example' # String | `photoId` from `GET /photos`.
}

begin
  # Delete an Airbnb property photo
  result = api_instance.delete_airbnb_property_photo(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->delete_airbnb_property_photo: #{e}"
end
```

#### Using the delete_airbnb_property_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AddAirbnbPropertyPhotos201Response>, Integer, Hash)> delete_airbnb_property_photo_with_http_info(id, opts)

```ruby
begin
  # Delete an Airbnb property photo
  data, status_code, headers = api_instance.delete_airbnb_property_photo_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AddAirbnbPropertyPhotos201Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->delete_airbnb_property_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;. |  |
| **photo_id** | **String** | &#x60;photoId&#x60; from &#x60;GET /photos&#x60;. | [optional] |

### Return type

[**AddAirbnbPropertyPhotos201Response**](AddAirbnbPropertyPhotos201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## disable_airbnb_listing_seamless_entry

> <AirbnbSeamlessEntryResponse> disable_airbnb_listing_seamless_entry(id)

Turn Airbnb Seamless Entry off

Turn Airbnb Seamless Entry off for one listing: the lock setup is removed on Airbnb and Repull stops sending stays' access windows to Airbnb. Guests keep their door codes. The same as `PUT` with `{ \"enabled\": false }`. Answers the listing's Seamless Entry state.  **Airbnb must enable it first.** Airbnb enables Seamless Entry per partner app and per host. Until it has, every change answers `409 seamless_entry_not_enabled` and `status` stays `not_enabled` or `disabled` — nothing is sent to Airbnb.  Errors: `404 seamless_entry_no_airbnb_link`, `409 seamless_entry_not_enabled`, `502 seamless_entry_airbnb_failed`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-seamless-entry

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 56 # Integer | Listing ID

begin
  # Turn Airbnb Seamless Entry off
  result = api_instance.disable_airbnb_listing_seamless_entry(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->disable_airbnb_listing_seamless_entry: #{e}"
end
```

#### Using the disable_airbnb_listing_seamless_entry_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbSeamlessEntryResponse>, Integer, Hash)> disable_airbnb_listing_seamless_entry_with_http_info(id)

```ruby
begin
  # Turn Airbnb Seamless Entry off
  data, status_code, headers = api_instance.disable_airbnb_listing_seamless_entry_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbSeamlessEntryResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->disable_airbnb_listing_seamless_entry_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |

### Return type

[**AirbnbSeamlessEntryResponse**](AirbnbSeamlessEntryResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## edit_airbnb_review

> <AirbnbReview> edit_airbnb_review(id, airbnb_host_review_submit)

Submit your review of a guest (publishes, final)

Submit your review of a guest — the review with `reviewerRole: \"host\"`. **Submitting publishes it and is final:** Airbnb has no draft and does not allow edits; a second submission is `409 review_already_submitted`. Airbnb accepts it up to 14 days after checkout (`expiresAt`).  Required: `publicReview`, `isRevieweeRecommended` (whether you would host the guest again), and a 1–5 rating for **each** of `cleanliness`, `communication` and `respect_house_rules` — send `rating` to use one score for all three, `categoryRatings` to score them individually, or both (`rating` fills any category you did not rate). Optional: `privateFeedback`, a note to the guest that is not published. A request missing a required piece is refused with `422 invalid_params` naming it, before anything is sent to Airbnb.  ```json {   \"publicReview\": \"Joanne was a great guest.\",   \"rating\": 5,   \"privateFeedback\": \"Thanks for leaving the place so tidy!\",   \"isRevieweeRecommended\": true } ```  A guest's review of you (`reviewerRole: \"guest\"`) cannot be written here — `409 not_host_review`; reply to it with `POST /v1/reviews/{id}/reply`. After the window closes: `409 review_window_closed`.  The same submission is available channel-neutrally as `POST /v1/reviews/{id}/guest-review`. Guide: https://repull.dev/docs/reviews#review-a-guest

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | The review's `id` or `externalReviewId`, both as returned by `GET /v1/reviews`.
airbnb_host_review_submit = Repull::AirbnbHostReviewSubmit.new({public_review: 'Joanne was a great guest. The space was kept clean and communication was clear.', is_reviewee_recommended: false}) # AirbnbHostReviewSubmit | 

begin
  # Submit your review of a guest (publishes, final)
  result = api_instance.edit_airbnb_review(id, airbnb_host_review_submit)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->edit_airbnb_review: #{e}"
end
```

#### Using the edit_airbnb_review_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbReview>, Integer, Hash)> edit_airbnb_review_with_http_info(id, airbnb_host_review_submit)

```ruby
begin
  # Submit your review of a guest (publishes, final)
  data, status_code, headers = api_instance.edit_airbnb_review_with_http_info(id, airbnb_host_review_submit)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbReview>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->edit_airbnb_review_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The review&#39;s &#x60;id&#x60; or &#x60;externalReviewId&#x60;, both as returned by &#x60;GET /v1/reviews&#x60;. |  |
| **airbnb_host_review_submit** | [**AirbnbHostReviewSubmit**](AirbnbHostReviewSubmit.md) |  |  |

### Return type

[**AirbnbReview**](AirbnbReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## get_airbnb_alteration

> <GetAirbnbAlteration200Response> get_airbnb_alteration(id)

Get Airbnb alteration

Fetch a single Airbnb reservation alteration by its Airbnb alteration id. **Pure DB read**, workspace-scoped via the reservations join. Returns `404 not_found` when no alteration matches the id in your workspace.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Airbnb alteration id.

begin
  # Get Airbnb alteration
  result = api_instance.get_airbnb_alteration(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_alteration: #{e}"
end
```

#### Using the get_airbnb_alteration_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbAlteration200Response>, Integer, Hash)> get_airbnb_alteration_with_http_info(id)

```ruby
begin
  # Get Airbnb alteration
  data, status_code, headers = api_instance.get_airbnb_alteration_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbAlteration200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_alteration_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Airbnb alteration id. |  |

### Return type

[**GetAirbnbAlteration200Response**](GetAirbnbAlteration200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_booking_settings

> <GetAirbnbBookingSettings200Response> get_airbnb_booking_settings(id)

Get Airbnb booking settings

Read how an Airbnb listing takes bookings and what happens when a guest cancels: booking mode, Instant Book state, the good-track-record requirement, check-in/check-out times, advance notice, preparation time, booking window, the short-stay and long-stay cancellation policies with the policies Airbnb lets the listing use (`cancellation.eligiblePolicies`), the non-refundable option, and the guest controls (children, infants, pets, smoking, events).  **Cancellation policies by Airbnb id.** `cancellation.shortStayPolicyId` is Airbnb's id (`CANCEL_FIRM_14`) and `shortStayPolicy` Repull's short name for it. Airbnb's Limited is `limited` (CANCEL_FIRM_14) and its Firm is `firm` (CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD).  **This is Repull's stored copy, not a live call to Airbnb.** Values come from the local Airbnb mirror that the sync workers fill, so the response always carries `dataFreshness` — check `dataFreshness.stale` (and `dataFreshness.accounts[]` when the workspace has several Airbnb accounts) before treating a value as current.  **Not exposed by Airbnb.** The pre-reservation message and automatic stay extension have no field on Airbnb's `booking_settings` resource, so neither can be read or written here; set the pre-reservation message in the Airbnb host dashboard, and handle extensions through `/v1/channels/airbnb/alterations`. The same-day cutoff is Airbnb's advance-notice hours counted back from 11:59 PM on the check-in day: read it as `advanceNotice.sameDayCutoff` (e.g. `23:00`) or `advanceNotice.hours` (e.g. `1`), and write either one.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive — an inactive listing's data is kept, but it cannot be read or changed through the API until it is activated, and activating it imports anything it is missing, including its calendar.  **Grouped listings (Airbnb properties).** For a listing Airbnb has grouped into a property (`airbnbPropertyId`), check-in/out, Instant Book and the cancellation settings (policies and the non-refundable option) are read live from the property — what guests actually see — and listed in `propertyFields`; everything else is Repull's stored copy.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.

begin
  # Get Airbnb booking settings
  result = api_instance.get_airbnb_booking_settings(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_booking_settings: #{e}"
end
```

#### Using the get_airbnb_booking_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbBookingSettings200Response>, Integer, Hash)> get_airbnb_booking_settings_with_http_info(id)

```ruby
begin
  # Get Airbnb booking settings
  data, status_code, headers = api_instance.get_airbnb_booking_settings_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbBookingSettings200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_booking_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |

### Return type

[**GetAirbnbBookingSettings200Response**](GetAirbnbBookingSettings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_checkin_guide

> <GetAirbnbCheckinGuide200Response> get_airbnb_checkin_guide(id, opts)

Get Airbnb check-in guide

Return every published locale variant of an Airbnb listing's check-in guide. **Pure DB read** from `listings_airbnb_check_in_guides`. Pass `?locale=en` to filter to one locale (prefix match). Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
opts = {
  locale: 'en' # String | Filter to a single locale (prefix match, case-insensitive).
}

begin
  # Get Airbnb check-in guide
  result = api_instance.get_airbnb_checkin_guide(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_checkin_guide: #{e}"
end
```

#### Using the get_airbnb_checkin_guide_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbCheckinGuide200Response>, Integer, Hash)> get_airbnb_checkin_guide_with_http_info(id, opts)

```ruby
begin
  # Get Airbnb check-in guide
  data, status_code, headers = api_instance.get_airbnb_checkin_guide_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbCheckinGuide200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_checkin_guide_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **locale** | **String** | Filter to a single locale (prefix match, case-insensitive). | [optional] |

### Return type

[**GetAirbnbCheckinGuide200Response**](GetAirbnbCheckinGuide200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_checkout_guide

> <GetAirbnbCheckoutGuide200Response> get_airbnb_checkout_guide(id, opts)

Get Airbnb checkout guide

Return the checkout tasks an Airbnb listing shows guests at departure, in the order Airbnb shows them, with the host's note for each (`instructions`, `null` when the task has none). Read from Repull's synced copy of the listing; no call to Airbnb. `taskType` uses the same values as `checkoutTasks[].taskType` on `PUT /v1/listings/{id}/content`. `data` is empty when the listing has no checkout tasks. Returns `404` when the listing has no Airbnb connection in this workspace.  The requests Airbnb keeps on the listing itself are at the top level: `requestsBeforeCheckout` (what the guest is asked to do before leaving, as one text) and `lockUp` (`{ enabled, detail }`). On Airbnb's current API these replace the structured tasks: `data` keeps the older task list as synced, and `requestsBeforeCheckout` / `lockUp` are what Airbnb shows guests now. `?source=live` reads them from Airbnb now.  `contentReview` is Airbnb's review of the checkout additional requests: what it flagged and how to fix it (`null` until Airbnb reviews them; full detail at `GET …/content-reviews`).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
opts = {
  source: 'live' # String | `live` reads the request fields from Airbnb now (and updates Repull's copy); default is Repull's stored copy.
}

begin
  # Get Airbnb checkout guide
  result = api_instance.get_airbnb_checkout_guide(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_checkout_guide: #{e}"
end
```

#### Using the get_airbnb_checkout_guide_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbCheckoutGuide200Response>, Integer, Hash)> get_airbnb_checkout_guide_with_http_info(id, opts)

```ruby
begin
  # Get Airbnb checkout guide
  data, status_code, headers = api_instance.get_airbnb_checkout_guide_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbCheckoutGuide200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_checkout_guide_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **source** | **String** | &#x60;live&#x60; reads the request fields from Airbnb now (and updates Repull&#39;s copy); default is Repull&#39;s stored copy. | [optional][default to &#39;stored&#39;] |

### Return type

[**GetAirbnbCheckoutGuide200Response**](GetAirbnbCheckoutGuide200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_connection

> <AirbnbConnectionResponse> get_airbnb_connection

Get Airbnb connection state

Returns the workspace's Airbnb host connection state in one envelope. Use this instead of inferring connection health from per-listing 401s on `GET /v1/channels/airbnb/listings` — that's noisy (every per-listing call has to fail before you know) and ambiguous (a single 5xx looks identical to a deauth).  Pure DB read — does NOT touch Airbnb's API, so it's cheap to poll from a status-page surface.  The response includes one row per Airbnb host the workspace has linked. Each row carries `isConnected`, `lastSyncedAt`, `deactivatedAt`, and `lastDisconnectReason` (most recent non-backfill row in `airbnb_host_events`).  A self-serve `fixUrl` is included whenever `status` is anything other than `connected` — points at the dashboard where the host re-authorizes (or initiates the first OAuth flow for `never_connected` workspaces).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new

begin
  # Get Airbnb connection state
  result = api_instance.get_airbnb_connection
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_connection: #{e}"
end
```

#### Using the get_airbnb_connection_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbConnectionResponse>, Integer, Hash)> get_airbnb_connection_with_http_info

```ruby
begin
  # Get Airbnb connection state
  data, status_code, headers = api_instance.get_airbnb_connection_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbConnectionResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_connection_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**AirbnbConnectionResponse**](AirbnbConnectionResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_content_reviews

> <GetAirbnbContentReviews200Response> get_airbnb_content_reviews(id, opts)

Get Airbnb content review

What Airbnb flagged in the text the host writes for guests — the house rules (`requests_during_stay`) and the checkout requests (`requests_before_checkout`) — with the exact flagged text, the issue type and how to fix it. A confirmed issue can lead to enforcement on the listing.  By default this is **Repull's stored copy**, kept current by Airbnb's notifications and Repull's listing sync. `source=live` asks Airbnb now (and stores the answer). Works on Read only connections.  `listing.content_review.status_changed` tells you when a review changes. Guide: https://repull.dev/docs/channels/airbnb/content-review.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.
opts = {
  field_types: 'requests_during_stay', # String | Comma-separated: `requests_during_stay`, `requests_before_checkout`. Both when left out.
  source: 'stored' # String | `live` reads Airbnb now instead of the stored copy.
}

begin
  # Get Airbnb content review
  result = api_instance.get_airbnb_content_reviews(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_content_reviews: #{e}"
end
```

#### Using the get_airbnb_content_reviews_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbContentReviews200Response>, Integer, Hash)> get_airbnb_content_reviews_with_http_info(id, opts)

```ruby
begin
  # Get Airbnb content review
  data, status_code, headers = api_instance.get_airbnb_content_reviews_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbContentReviews200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_content_reviews_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |
| **field_types** | **String** | Comma-separated: &#x60;requests_during_stay&#x60;, &#x60;requests_before_checkout&#x60;. Both when left out. | [optional] |
| **source** | **String** | &#x60;live&#x60; reads Airbnb now instead of the stored copy. | [optional][default to &#39;stored&#39;] |

### Return type

[**GetAirbnbContentReviews200Response**](GetAirbnbContentReviews200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_house_rules

> <GetAirbnbHouseRules200Response> get_airbnb_house_rules(id, opts)

Get Airbnb house rules

The listing's house rules under the names Vrbo's `GET /v1/channels/vrbo/listings/{id}/house-rules` uses: check-in and check-out times, guest capacity, whether children, infants, pets, smoking and events are allowed, Airbnb's \"things to know\" (`expectations`), and the written rules per language. It also has the rules Airbnb keeps on the listing itself: the requests during the stay (`requestsDuringStay`), local rules from a homeowners association or the local government (`localRules`) and quiet hours (`quietHours`). `contentReview` is Airbnb's review of the written rules — what it flagged and how to fix it (`GET …/content-reviews` has the full detail). **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb. `?source=live` reads the request fields from Airbnb now.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.  **Grouped listings:** when Airbnb has grouped the listing into a property (`airbnbPropertyId`), the fields the property owns are read live from it and named in `propertyFields`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.
opts = {
  source: 'live' # String | `live` reads the request fields from Airbnb now (and updates Repull's copy); default is Repull's stored copy.
}

begin
  # Get Airbnb house rules
  result = api_instance.get_airbnb_house_rules(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_house_rules: #{e}"
end
```

#### Using the get_airbnb_house_rules_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbHouseRules200Response>, Integer, Hash)> get_airbnb_house_rules_with_http_info(id, opts)

```ruby
begin
  # Get Airbnb house rules
  data, status_code, headers = api_instance.get_airbnb_house_rules_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbHouseRules200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_house_rules_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |
| **source** | **String** | &#x60;live&#x60; reads the request fields from Airbnb now (and updates Repull&#39;s copy); default is Repull&#39;s stored copy. | [optional][default to &#39;stored&#39;] |

### Return type

[**GetAirbnbHouseRules200Response**](GetAirbnbHouseRules200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing

> <GetAirbnbListing200Response> get_airbnb_listing(id, opts)

Get Airbnb listing

Fetch all Airbnb connection rows for a single Repull listing id. A property may be linked from multiple Airbnb hosts — every match is returned. Pass `?include=amenities` to enrich each row with its current Airbnb amenities.  Each row carries `syncCategory` — Airbnb's own per-listing API sync decision (`sync_all`, `sync_rates_and_availability`, or `none`) — and `writable`, which is `false` exactly when that category is `none`, meaning Airbnb refuses every write to the listing and Repull returns `403 listing_not_api_connected` without sending anything. `GET /v1/channels/airbnb/listings` reports both fields for the whole portfolio in one call.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | 
opts = {
  include: 'amenities' # String | Comma-separated expansions. Currently supported: `amenities`.
}

begin
  # Get Airbnb listing
  result = api_instance.get_airbnb_listing(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing: #{e}"
end
```

#### Using the get_airbnb_listing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbListing200Response>, Integer, Hash)> get_airbnb_listing_with_http_info(id, opts)

```ruby
begin
  # Get Airbnb listing
  data, status_code, headers = api_instance.get_airbnb_listing_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbListing200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |
| **include** | **String** | Comma-separated expansions. Currently supported: &#x60;amenities&#x60;. | [optional] |

### Return type

[**GetAirbnbListing200Response**](GetAirbnbListing200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_availability

> get_airbnb_listing_availability(id)

Get Airbnb availability

**Deprecated** — use `GET /v1/availability/{id} (with dates), or GET /v1/listings/{id}/calendar-settings (without dates)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-availability). It is removed only once no one calls it.  Read the per-day availability calendar for an Airbnb listing. Returns one row per day including price overrides, min-stay, and blocked status.  `model` is the listing's Airbnb pricing-and-availability model as Repull last stored it: `{ modelType, inModelTransition, updatedAt }`, or `null` when none is stored yet (`GET .../pricing` reads it from Airbnb on a Full access connection).  The calendar is served from Repull's stored copy, refreshed by the periodic sync. A successful calendar write through `PUT .../availability` or `PUT .../pricing` (`type: \"calendar\"`) updates the stored days immediately, so reading back right after a write returns the values you published. Changes made directly on Airbnb appear after the next sync (`dataFreshness.lastSyncedAt`). When the listing's calendar was never imported from Airbnb (for example, it was connected while unlisted), `dataFreshness` reads `stale: true`, `reason: never_synced`, `lastSyncedAt: null`; activating the listing, or `POST /v1/connections/{id}/imports` with `scope: \"listings\"`, imports the missing nights.  **Coverage:** with `start_date` + `end_date`, `data.coverage` gives `{ from, to }`, the first and last stored date for the listing (the sync keeps about 12 months ahead). A date outside that window is not stored, so a missing date there means \"not covered\", not \"nothing set\". Request it again once `coverage.to` reaches it.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | 

begin
  # Get Airbnb availability
  api_instance.get_airbnb_listing_availability(id)
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_availability: #{e}"
end
```

#### Using the get_airbnb_listing_availability_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> get_airbnb_listing_availability_with_http_info(id)

```ruby
begin
  # Get Airbnb availability
  data, status_code, headers = api_instance.get_airbnb_listing_availability_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_cancellation

> <GetAirbnbListingCancellation200Response> get_airbnb_listing_cancellation(id)

Get the Airbnb cancellation policy

The short-stay and long-stay cancellation policies, the non-refundable option, and the policies Airbnb lets this listing use (`eligiblePolicies`) — the same section as `GET /v1/channels/vrbo/listings/{id}/cancellation`, and the `cancellation` of `GET …/booking-settings`. **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.

begin
  # Get the Airbnb cancellation policy
  result = api_instance.get_airbnb_listing_cancellation(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_cancellation: #{e}"
end
```

#### Using the get_airbnb_listing_cancellation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbListingCancellation200Response>, Integer, Hash)> get_airbnb_listing_cancellation_with_http_info(id)

```ruby
begin
  # Get the Airbnb cancellation policy
  data, status_code, headers = api_instance.get_airbnb_listing_cancellation_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbListingCancellation200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_cancellation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |

### Return type

[**GetAirbnbListingCancellation200Response**](GetAirbnbListingCancellation200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_contract

> <GetAirbnbListingContract200Response> get_airbnb_listing_contract(id)

Get Airbnb listing contract

The rental agreement guests read and download on Airbnb before they book: the reasons, one file per language with Airbnb's status, the reasons this listing can use, and the uploads Airbnb is still checking. Read live from Airbnb. Works on any connection.  Guide: https://repull.dev/docs/channels/airbnb/contracts.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.

begin
  # Get Airbnb listing contract
  result = api_instance.get_airbnb_listing_contract(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_contract: #{e}"
end
```

#### Using the get_airbnb_listing_contract_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbListingContract200Response>, Integer, Hash)> get_airbnb_listing_contract_with_http_info(id)

```ruby
begin
  # Get Airbnb listing contract
  data, status_code, headers = api_instance.get_airbnb_listing_contract_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbListingContract200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_contract_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |

### Return type

[**GetAirbnbListingContract200Response**](GetAirbnbListingContract200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_details

> <GetAirbnbListingDetails200Response> get_airbnb_listing_details(id)

Get Airbnb listing details

What kind of property Airbnb thinks this is — property type group and category, room type, capacity, bedrooms, beds, bathrooms — plus the check-in method (`checkInOption`), the Wi-Fi network and password guests see (`wifiNetwork`, `wifiPassword`), the house manual (`houseManual`), the host-only internal name (`listingNickname`), whether the listing is live (`hasAvailability`), and **`lockedFields`: the attributes Airbnb has locked from API updates on this listing**.  **Pure DB read** from the local mirror, one entry per Airbnb connection.  Read `lockedFields` before a content write. Airbnb does not refuse a write to a locked attribute: it returns 200, reports the attribute as locked, and applies nothing — which is why a write can look successful and change nothing. Airbnb locks an attribute when the host edits it on Airbnb. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).

begin
  # Get Airbnb listing details
  result = api_instance.get_airbnb_listing_details(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_details: #{e}"
end
```

#### Using the get_airbnb_listing_details_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbListingDetails200Response>, Integer, Hash)> get_airbnb_listing_details_with_http_info(id)

```ruby
begin
  # Get Airbnb listing details
  data, status_code, headers = api_instance.get_airbnb_listing_details_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbListingDetails200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_details_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |

### Return type

[**GetAirbnbListingDetails200Response**](GetAirbnbListingDetails200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_fees

> <GetAirbnbListingFees200Response> get_airbnb_listing_fees(id)

Get Airbnb fees

The listing's Airbnb fees (cleaning, pets, extra guests, management, linens, …) — the same section as `GET /v1/channels/vrbo/listings/{id}/fees`, and the `fees` of `GET …/pricing`. **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.

begin
  # Get Airbnb fees
  result = api_instance.get_airbnb_listing_fees(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_fees: #{e}"
end
```

#### Using the get_airbnb_listing_fees_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbListingFees200Response>, Integer, Hash)> get_airbnb_listing_fees_with_http_info(id)

```ruby
begin
  # Get Airbnb fees
  data, status_code, headers = api_instance.get_airbnb_listing_fees_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbListingFees200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_fees_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |

### Return type

[**GetAirbnbListingFees200Response**](GetAirbnbListingFees200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_optimize

> <AirbnbOptimizeListingResponse> get_airbnb_listing_optimize(id)

Get Optimize for Airbnb for a listing

Optimize for Airbnb for one listing: whether Airbnb has switched it on for the listing's Airbnb account (`feature`), the opportunities Airbnb offers (nights it expects to sell well — a `stayPeriod`, offered during a `bookingPeriod`), the latest decision on each, and the listing's holds with what each other channel is doing.  Opt in or out with `POST /v1/channels/airbnb/listings/{id}/optimize/{opportunityId}`. While a hold is in force its nights sell on Airbnb only: Repull closes them on every other connected channel and reopens the free ones when the booking period ends. Airbnb's demand insight is not a guarantee of bookings.  Opportunities are refreshed when Airbnb announces a change and at least daily; `airbnb.optimize.opportunities_refreshed` fires when something new arrives.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-optimize

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 56 # Integer | Listing ID

begin
  # Get Optimize for Airbnb for a listing
  result = api_instance.get_airbnb_listing_optimize(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_optimize: #{e}"
end
```

#### Using the get_airbnb_listing_optimize_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbOptimizeListingResponse>, Integer, Hash)> get_airbnb_listing_optimize_with_http_info(id)

```ruby
begin
  # Get Optimize for Airbnb for a listing
  data, status_code, headers = api_instance.get_airbnb_listing_optimize_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbOptimizeListingResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_optimize_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |

### Return type

[**AirbnbOptimizeListingResponse**](AirbnbOptimizeListingResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_pricing

> <GetAirbnbListingPricing200Response> get_airbnb_listing_pricing(id)

Get Airbnb pricing

Repull's stored copy of the listing's Airbnb pricing: `model`, `pricing` (base and weekend price, guests included, extra-person price, service-fee split, `standardFees`, taxes and the default pricing rules: length of stay, last minute, early bird), and the same `fees` and `taxes` as `GET …/fees` and `GET …/taxes`. Every key is camelCase, like every Repull response. Check `dataFreshness`; `POST /v1/listings/{id}/pull/airbnb` refreshes the copy.  **Units:** prices (`defaultDailyPrice`, `weekendPrice`, `pricePerExtraPerson`) are decimal strings in plain units of `listingCurrency`. Fees: Airbnb's units, unchanged by Repull: with `amountType` / `amount_type` `flat` the amount is in **micro-units of the listing currency** (amount × 1,000,000, so `180000000` is 180.00 in `listingCurrency`); with `percent` it is a whole percent (`10` = 10%). Writes (`PUT …/pricing` `type: \"fees\"`, `PUT …/fees`) take the same units.  `model` is the listing's Airbnb pricing-and-availability model: `{ modelType, inModelTransition, updatedAt }`, where `modelType` is `STANDARD`, `LOS_RECORD` or `RATE_PLAN` (null when Airbnb has none set) and `inModelTransition` is true while Airbnb moves the listing between models. It is kept current by `PUT .../pricing` `type: \"model\"`, by `POST /v1/listings/{id}/pull/airbnb` and by the Airbnb import. When Repull has not stored it yet, a Full access connection reads it from Airbnb once; `model` is `null` when the model is not known.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | 

begin
  # Get Airbnb pricing
  result = api_instance.get_airbnb_listing_pricing(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_pricing: #{e}"
end
```

#### Using the get_airbnb_listing_pricing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbListingPricing200Response>, Integer, Hash)> get_airbnb_listing_pricing_with_http_info(id)

```ruby
begin
  # Get Airbnb pricing
  data, status_code, headers = api_instance.get_airbnb_listing_pricing_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbListingPricing200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_pricing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |

### Return type

[**GetAirbnbListingPricing200Response**](GetAirbnbListingPricing200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_quality

> <GetAirbnbListingQuality200Response> get_airbnb_listing_quality(id, opts)

Get Airbnb listing quality

Return an Airbnb listing's quality signals — standards, reservation issues, and monthly quality stats. **Pure DB read** from the local quality mirrors. Scope the response with `?type=all|standards|issues|stats` (default `all`, which returns `{ standards, issues }`). With `type=stats` and `type=all` the answer also carries `host`: monthly quality statistics for the Airbnb host account the listing is connected through (`airbnbHostId`, `source`, `monthly`): Airbnb's own host numbers when Repull has them (`source: \"airbnb\"`), otherwise the counts summed from that host's listings in your workspace with the rates `null` (`source: \"listings_aggregate\"`). Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
opts = {
  type: 'all' # String | Which quality slice to return. `all` returns `{ standards, issues }` plus `host`; `stats` returns the listing's monthly stats plus `host`.
}

begin
  # Get Airbnb listing quality
  result = api_instance.get_airbnb_listing_quality(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_quality: #{e}"
end
```

#### Using the get_airbnb_listing_quality_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbListingQuality200Response>, Integer, Hash)> get_airbnb_listing_quality_with_http_info(id, opts)

```ruby
begin
  # Get Airbnb listing quality
  data, status_code, headers = api_instance.get_airbnb_listing_quality_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbListingQuality200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_quality_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **type** | **String** | Which quality slice to return. &#x60;all&#x60; returns &#x60;{ standards, issues }&#x60; plus &#x60;host&#x60;; &#x60;stats&#x60; returns the listing&#39;s monthly stats plus &#x60;host&#x60;. | [optional][default to &#39;all&#39;] |

### Return type

[**GetAirbnbListingQuality200Response**](GetAirbnbListingQuality200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_seamless_entry

> <AirbnbSeamlessEntryResponse> get_airbnb_listing_seamless_entry(id)

Get Airbnb Seamless Entry for a listing

Airbnb Seamless Entry for one listing: whether it is on, its `status`, the lock Repull sends to Airbnb (`lockPreview`), the backup entry instruction, and `blockers` — anything that stops it from being turned on right now. Makes no call to Airbnb, and never returns a door code.  With Seamless Entry on, Airbnb shows each guest their door code and how to use the lock in the Airbnb app; Repull sends each stay's access window to Airbnb (see `channelDetails.airbnb.seamlessEntry` on the reservation).  **Airbnb must enable it first.** Airbnb enables Seamless Entry per partner app and per host. Until it has, every change answers `409 seamless_entry_not_enabled` and `status` stays `not_enabled` or `disabled` — nothing is sent to Airbnb.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-seamless-entry

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 56 # Integer | Listing ID

begin
  # Get Airbnb Seamless Entry for a listing
  result = api_instance.get_airbnb_listing_seamless_entry(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_seamless_entry: #{e}"
end
```

#### Using the get_airbnb_listing_seamless_entry_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbSeamlessEntryResponse>, Integer, Hash)> get_airbnb_listing_seamless_entry_with_http_info(id)

```ruby
begin
  # Get Airbnb Seamless Entry for a listing
  data, status_code, headers = api_instance.get_airbnb_listing_seamless_entry_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbSeamlessEntryResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_seamless_entry_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |

### Return type

[**AirbnbSeamlessEntryResponse**](AirbnbSeamlessEntryResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_settings

> <GetAirbnbListingSettings200Response> get_airbnb_listing_settings(id, opts)

Get Airbnb listing settings

Return an Airbnb listing's host roles, published locales, and regulatory permits. **Pure DB read** — host roles from `listings_airbnb_details.host_roles`, locales from distinct `listings_airbnb_descriptions.locale`, permits from `listings_airbnb_permits`. Scope with `?type=all|hosts|permits|locales` (default `all`, which returns `{ hosts, locales }`). Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
opts = {
  type: 'all' # String | Which settings slice to return. `all` returns `{ hosts, locales }`.
}

begin
  # Get Airbnb listing settings
  result = api_instance.get_airbnb_listing_settings(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_settings: #{e}"
end
```

#### Using the get_airbnb_listing_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbListingSettings200Response>, Integer, Hash)> get_airbnb_listing_settings_with_http_info(id, opts)

```ruby
begin
  # Get Airbnb listing settings
  data, status_code, headers = api_instance.get_airbnb_listing_settings_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbListingSettings200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **type** | **String** | Which settings slice to return. &#x60;all&#x60; returns &#x60;{ hosts, locales }&#x60;. | [optional][default to &#39;all&#39;] |

### Return type

[**GetAirbnbListingSettings200Response**](GetAirbnbListingSettings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_listing_taxes

> <GetAirbnbListingTaxes200Response> get_airbnb_listing_taxes(id)

Get Airbnb taxes

The listing's taxes — host-remitted pass-through taxes and the taxes Airbnb collects itself, each with `source` (`pass_through` | `airbnb_collected`) — the same section as `GET /v1/channels/vrbo/listings/{id}/taxes`, and the `taxes` of `GET …/pricing`. Read-only here: Airbnb's pass-through taxes are part of its pricing settings (`PUT …/pricing` `{ \"type\": \"standard\" }`). **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.

begin
  # Get Airbnb taxes
  result = api_instance.get_airbnb_listing_taxes(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_taxes: #{e}"
end
```

#### Using the get_airbnb_listing_taxes_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbListingTaxes200Response>, Integer, Hash)> get_airbnb_listing_taxes_with_http_info(id)

```ruby
begin
  # Get Airbnb taxes
  data, status_code, headers = api_instance.get_airbnb_listing_taxes_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbListingTaxes200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_listing_taxes_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |

### Return type

[**GetAirbnbListingTaxes200Response**](GetAirbnbListingTaxes200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_location

> <GetAirbnbLocation200Response> get_airbnb_location(id)

Get the Airbnb location

The listing's address, map pin, directions and whether guests see the exact location — the same section as `GET /v1/channels/vrbo/listings/{id}/location`. Read-only: Airbnb changes a listed address only in its own flow in the host app (`addressEditable: false`). **Repull's stored copy**, like every Airbnb read: check `dataFreshness` before treating a value as current. `POST /v1/listings/{id}/pull/airbnb` refreshes it from Airbnb.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.  **Grouped listings:** when Airbnb has grouped the listing into a property (`airbnbPropertyId`), the fields the property owns are read live from it and named in `propertyFields`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.

begin
  # Get the Airbnb location
  result = api_instance.get_airbnb_location(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_location: #{e}"
end
```

#### Using the get_airbnb_location_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbLocation200Response>, Integer, Hash)> get_airbnb_location_with_http_info(id)

```ruby
begin
  # Get the Airbnb location
  data, status_code, headers = api_instance.get_airbnb_location_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbLocation200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_location_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |

### Return type

[**GetAirbnbLocation200Response**](GetAirbnbLocation200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_offer

> <GetAirbnbOffer200Response> get_airbnb_offer(offer_id)

Get Airbnb special offer

Read a pre-approval or special offer from Airbnb by its Airbnb id. **Live read** — calls Airbnb upstream. Pass the id as `?offerId=`. The Repull-id equivalent is `GET /v1/conversations/{id}/special-offers/{offerId}`, which also confirms the offer belongs to that conversation.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
offer_id = 'offer_id_example' # String | Airbnb special-offer id (the `id` Airbnb returned when the offer was created).

begin
  # Get Airbnb special offer
  result = api_instance.get_airbnb_offer(offer_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_offer: #{e}"
end
```

#### Using the get_airbnb_offer_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbOffer200Response>, Integer, Hash)> get_airbnb_offer_with_http_info(offer_id)

```ruby
begin
  # Get Airbnb special offer
  data, status_code, headers = api_instance.get_airbnb_offer_with_http_info(offer_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbOffer200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_offer_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **offer_id** | **String** | Airbnb special-offer id (the &#x60;id&#x60; Airbnb returned when the offer was created). |  |

### Return type

[**GetAirbnbOffer200Response**](GetAirbnbOffer200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_property

> <GetAirbnbProperty200Response> get_airbnb_property(id)

Get an Airbnb multi-unit property

One Airbnb multi-unit property, read live from Airbnb: its rooms (with their Repull listing ids), `status`, the room limit (`unitLimit`, 30 or 5 for a French B&B) and `unitsUsed`, the settings every room shares (`attributes`), the shared texts (`descriptions`) and `spaces`. Photos: `GET /v1/channels/airbnb/properties/{id}/photos`.  A property is in this workspace when it was created here or when one of the workspace's listings is grouped into it; any other id is `404 not_found`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = '1516536547027629608' # String | The Airbnb property id (`propertyId` from `create-property`), or the hotel id `airbnb:<propertyId>` from `GET /v1/hotels`.

begin
  # Get an Airbnb multi-unit property
  result = api_instance.get_airbnb_property(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_property: #{e}"
end
```

#### Using the get_airbnb_property_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbProperty200Response>, Integer, Hash)> get_airbnb_property_with_http_info(id)

```ruby
begin
  # Get an Airbnb multi-unit property
  data, status_code, headers = api_instance.get_airbnb_property_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbProperty200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_property_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The Airbnb property id (&#x60;propertyId&#x60; from &#x60;create-property&#x60;), or the hotel id &#x60;airbnb:&lt;propertyId&gt;&#x60; from &#x60;GET /v1/hotels&#x60;. |  |

### Return type

[**GetAirbnbProperty200Response**](GetAirbnbProperty200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_reservation

> <AirbnbReservationDetailResponse> get_airbnb_reservation(code)

Get Airbnb reservation

**Deprecated** — use `GET /v1/reservations/{code}?include=channel_data`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-reservations). It is removed only once no one calls it.  Fetch a single Airbnb reservation by Airbnb confirmation code (e.g. `HMABCDEF12`).  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
code = 'code_example' # String | 

begin
  # Get Airbnb reservation
  result = api_instance.get_airbnb_reservation(code)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_reservation: #{e}"
end
```

#### Using the get_airbnb_reservation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbReservationDetailResponse>, Integer, Hash)> get_airbnb_reservation_with_http_info(code)

```ruby
begin
  # Get Airbnb reservation
  data, status_code, headers = api_instance.get_airbnb_reservation_with_http_info(code)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbReservationDetailResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_reservation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** |  |  |

### Return type

[**AirbnbReservationDetailResponse**](AirbnbReservationDetailResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_airbnb_thread

> <GetAirbnbThread200Response> get_airbnb_thread(thread_id)

Get Airbnb thread

Fetch a single Airbnb message thread by its Airbnb thread id. **Pure DB read** from the local `message_threads` mirror, workspace-scoped. Returns `404 not_found` when no thread matches. For the messages within a thread use `GET /v1/channels/airbnb/messaging/{threadId}/messages`.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
thread_id = 'thread_id_example' # String | Airbnb thread id (matches the external thread id).

begin
  # Get Airbnb thread
  result = api_instance.get_airbnb_thread(thread_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_thread: #{e}"
end
```

#### Using the get_airbnb_thread_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbThread200Response>, Integer, Hash)> get_airbnb_thread_with_http_info(thread_id)

```ruby
begin
  # Get Airbnb thread
  data, status_code, headers = api_instance.get_airbnb_thread_with_http_info(thread_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbThread200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->get_airbnb_thread_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **thread_id** | **String** | Airbnb thread id (matches the external thread id). |  |

### Return type

[**GetAirbnbThread200Response**](GetAirbnbThread200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_alterations

> <ListAirbnbAlterations200Response> list_airbnb_alterations(opts)

List Airbnb alterations

List reservation alteration requests for Airbnb reservations in this workspace. **Pure DB read** from the local `reservation_alterations` mirror — never calls Airbnb upstream — scoped to your workspace via the reservations join.  Default returns only pending alterations; pass `?type=all` for the full history. Filter to a single reservation with `?reservation_code=<confirmation code>`. Every response carries the `dataFreshness` envelope.  Each row carries the proposed change in its `new*` fields. A **listing transfer** shows up as `newListingId` (Repull listing id) and `newAirbnbListingId` (Airbnb's own id); both are `null` when the alteration does not move the reservation.  Alterations of reservations on inactive listings are left out. Filtering by a reservation on an inactive listing (`reservation_code`) returns `403 listing_inactive`.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
opts = {
  account_id: '1772489413932732258', # String | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same `accounts[].externalAccountId` that `GET /v1/connect/airbnb` returns and `DELETE /v1/connect/airbnb?accountId=` accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account's rows (the default, unchanged). Every row carries `accountId` + `accountName` either way, so you can group without a second call.  An id that is not connected to THIS workspace returns `404 not_found` with your own ids in `valid_values` — we do not distinguish \"no such host\" from \"someone else's host\", because confirming the latter would leak another workspace's account.  Note this is NOT the `X-Account-Id` header, which carries a connection id and cannot tell two Airbnb hosts apart.
  type: 'pending', # String | Scope: `pending` (default) returns only alterations awaiting a decision; `all` returns every alteration.
  reservation_code: 'reservation_code_example' # String | Airbnb confirmation code — restricts results to a single reservation. Returns an empty array when no reservation matches within your workspace.
}

begin
  # List Airbnb alterations
  result = api_instance.list_airbnb_alterations(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_alterations: #{e}"
end
```

#### Using the list_airbnb_alterations_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListAirbnbAlterations200Response>, Integer, Hash)> list_airbnb_alterations_with_http_info(opts)

```ruby
begin
  # List Airbnb alterations
  data, status_code, headers = api_instance.list_airbnb_alterations_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListAirbnbAlterations200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_alterations_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **String** | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart. | [optional] |
| **type** | **String** | Scope: &#x60;pending&#x60; (default) returns only alterations awaiting a decision; &#x60;all&#x60; returns every alteration. | [optional][default to &#39;pending&#39;] |
| **reservation_code** | **String** | Airbnb confirmation code — restricts results to a single reservation. Returns an empty array when no reservation matches within your workspace. | [optional] |

### Return type

[**ListAirbnbAlterations200Response**](ListAirbnbAlterations200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_listing_amenities

> <ListAirbnbListingAmenities200Response> list_airbnb_listing_amenities(id)

List Airbnb amenities

List an Airbnb listing's amenities. **Pure DB read** from the local `listings_airbnb_amenities` cache — never calls Airbnb upstream. The response splits amenities into `amenities` (regular) and `accessibility_amenities` (step-free access, wide doorways, grab rails, disabled parking, wheelchair, accessible-height fixtures, hoists, etc). Both are arrays (`[]` when none). Consult `dataFreshness` to disambiguate \"never synced\" from \"fresh and genuinely empty\". Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).

begin
  # List Airbnb amenities
  result = api_instance.list_airbnb_listing_amenities(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_amenities: #{e}"
end
```

#### Using the list_airbnb_listing_amenities_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListAirbnbListingAmenities200Response>, Integer, Hash)> list_airbnb_listing_amenities_with_http_info(id)

```ruby
begin
  # List Airbnb amenities
  data, status_code, headers = api_instance.list_airbnb_listing_amenities_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListAirbnbListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_amenities_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |

### Return type

[**ListAirbnbListingAmenities200Response**](ListAirbnbListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_listing_descriptions

> <GetAirbnbCheckinGuide200Response> list_airbnb_listing_descriptions(id, opts)

List Airbnb descriptions

List an Airbnb listing's per-locale content (name, summary, house rules, etc). **Pure DB read** from `listings_airbnb_descriptions`. Filter to one locale with `?locale=en` (the legacy `?country=` param is accepted as a soft alias). Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
opts = {
  locale: 'en', # String | Filter to a single locale (prefix match, case-insensitive).
  country: 'country_example' # String | Legacy alias for `locale`. Prefer `locale`.
}

begin
  # List Airbnb descriptions
  result = api_instance.list_airbnb_listing_descriptions(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_descriptions: #{e}"
end
```

#### Using the list_airbnb_listing_descriptions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbCheckinGuide200Response>, Integer, Hash)> list_airbnb_listing_descriptions_with_http_info(id, opts)

```ruby
begin
  # List Airbnb descriptions
  data, status_code, headers = api_instance.list_airbnb_listing_descriptions_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbCheckinGuide200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_descriptions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **locale** | **String** | Filter to a single locale (prefix match, case-insensitive). | [optional] |
| **country** | **String** | Legacy alias for &#x60;locale&#x60;. Prefer &#x60;locale&#x60;. | [optional] |

### Return type

[**GetAirbnbCheckinGuide200Response**](GetAirbnbCheckinGuide200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_listing_permits

> <ListAirbnbListingPermits200Response> list_airbnb_listing_permits(id, opts)

List Airbnb permits and licences

The regulatory permits, licences and registration numbers attached to an Airbnb listing.  **DB-only by default.** `?source=cache` (the default) returns the permits as last mirrored by the sync worker — regulatory body, regulation type, status, permit number — with no upstream call.  **`?source=live` also returns the QUESTIONS.** The mirror stores the RESULT of a permit, not what Airbnb asks for it, so a caller that is about to write needs `?source=live` once: it returns each permit's `flows[]` with the `answer_key`, `type` and `choices` of every question, and the answers already on file. Airbnb refuses an `answer_key` it did not ask for on this listing, so this is not optional guesswork you can skip.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
opts = {
  source: 'cache' # String | `cache` (default) reads the local mirror only. `live` additionally asks Airbnb for the permit questions.
}

begin
  # List Airbnb permits and licences
  result = api_instance.list_airbnb_listing_permits(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_permits: #{e}"
end
```

#### Using the list_airbnb_listing_permits_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListAirbnbListingPermits200Response>, Integer, Hash)> list_airbnb_listing_permits_with_http_info(id, opts)

```ruby
begin
  # List Airbnb permits and licences
  data, status_code, headers = api_instance.list_airbnb_listing_permits_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListAirbnbListingPermits200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_permits_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **source** | **String** | &#x60;cache&#x60; (default) reads the local mirror only. &#x60;live&#x60; additionally asks Airbnb for the permit questions. | [optional][default to &#39;cache&#39;] |

### Return type

[**ListAirbnbListingPermits200Response**](ListAirbnbListingPermits200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_listing_photos

> list_airbnb_listing_photos(id)

List Airbnb photos

List photos attached to an Airbnb listing in display order. Returns the public CDN URL plus Airbnb-side metadata (id, caption, room).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | 

begin
  # List Airbnb photos
  api_instance.list_airbnb_listing_photos(id)
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_photos: #{e}"
end
```

#### Using the list_airbnb_listing_photos_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> list_airbnb_listing_photos_with_http_info(id)

```ruby
begin
  # List Airbnb photos
  data, status_code, headers = api_instance.list_airbnb_listing_photos_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_listing_rooms

> <ListAirbnbListingRooms200Response> list_airbnb_listing_rooms(id)

List Airbnb rooms

List the rooms configured on an Airbnb listing, in Airbnb's order and numbered within each room type (`roomNumber`), each with its sleeping arrangement in `beds`, its accessibility features in `roomAccessibilityFeatures` (as Airbnb returns them) and the fixtures written through Repull in `roomAmenities` (Airbnb does not return fixtures on its rooms read). Only the rooms of the Airbnb listing the connection is live on are returned. Bathrooms come as `full_bathroom` or `half_bathroom`, the outside of the home as `exterior`. **Pure DB read** of Repull's copy. Returns `404` when the listing has no Airbnb connection in this workspace.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).

begin
  # List Airbnb rooms
  result = api_instance.list_airbnb_listing_rooms(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_rooms: #{e}"
end
```

#### Using the list_airbnb_listing_rooms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListAirbnbListingRooms200Response>, Integer, Hash)> list_airbnb_listing_rooms_with_http_info(id)

```ruby
begin
  # List Airbnb rooms
  data, status_code, headers = api_instance.list_airbnb_listing_rooms_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListAirbnbListingRooms200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_rooms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |

### Return type

[**ListAirbnbListingRooms200Response**](ListAirbnbListingRooms200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_listing_safety_disclosures

> <ListAirbnbListingSafetyDisclosures200Response> list_airbnb_listing_safety_disclosures(id)

List guest-safety disclosures

What a guest is told about the property before they book — exterior security cameras, a decibel noise monitor, pets on the property, stairs, a pool with no fence, weapons, shared spaces, limited parking. Airbnb calls them `listing_expectations_for_guests` and shows them at booking time.  **Pure DB read** from the local mirror. EVERY supported disclosure type is returned, including the ones this listing has not declared (`value: false`), so \"does this property have cameras?\" has an answer rather than a missing key — `declared` tells you whether Airbnb holds an explicit answer. Types Airbnb returns that are not in the documented set are passed through rather than dropped.  Where a listing is connected to several Airbnb listings, a disclosure declared on any of them is reported as true of the property.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).

begin
  # List guest-safety disclosures
  result = api_instance.list_airbnb_listing_safety_disclosures(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_safety_disclosures: #{e}"
end
```

#### Using the list_airbnb_listing_safety_disclosures_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListAirbnbListingSafetyDisclosures200Response>, Integer, Hash)> list_airbnb_listing_safety_disclosures_with_http_info(id)

```ruby
begin
  # List guest-safety disclosures
  data, status_code, headers = api_instance.list_airbnb_listing_safety_disclosures_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListAirbnbListingSafetyDisclosures200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listing_safety_disclosures_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |

### Return type

[**ListAirbnbListingSafetyDisclosures200Response**](ListAirbnbListingSafetyDisclosures200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_listings

> <AirbnbListingListResponse> list_airbnb_listings(opts)

List Airbnb listings

List every Airbnb listing this workspace has access to via the connected Airbnb account. **Pure DB read — never calls Airbnb upstream.** The connect flow is what populates the local cache; the API serves what's already there. Customers with a disconnected host still see their last-synced data, with the top-level `dataFreshness` envelope flagging the staleness and pointing at the reconnect URL.  Pass `?include=amenities` to enrich each connection with its locally-cached amenity set. Returns `null` per connection when the cache is empty.  Pass `?include=thumbnail` to add `thumbnailUrl` to each listing — one extra column on the query that already runs, so a selection screen renders from a single request instead of one call per listing. `null` when the listing has no thumbnail stored. Combine comma-separated, e.g. `?include=amenities,thumbnail`.  **Can this listing be written to?** Every connection carries `syncCategory` — Airbnb's own per-listing API sync decision (`sync_all`, `sync_rates_and_availability`, or `none`) — and `writable`, which is `false` exactly when that category is `none`. Airbnb authorises sync one listing at a time, so a connected account can still hold listings Airbnb refuses every write to; a write to one of those returns `403 listing_not_api_connected` before anything is sent, until Repull switches the listing on: reconnect the account with Full access (the import that follows switches every listing on), or use the `relist` action on `POST /v1/channels/airbnb/listings/{id}` for one listing. There is no setting for it in Airbnb. Check `writable` here before a portfolio-wide push instead of discovering it one 403 at a time.  Inactive listings are left out unless `?status=inactive|all` asks for them; they then come back with identity fields only — `listingId`, `name`, `city`, `status`, `inactiveReason` (`plan_limit`, `unlisted_on_airbnb` or `deactivated`) and each connection's ids and account — so you can show the user what to activate. They keep syncing and are complete again once activated.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
opts = {
  status: 'active', # String | `active` (default) leaves inactive listings out. `inactive` returns only them and `all` returns both. An inactive listing comes back with identity fields only (ids, `name`, `city`, `status`, `inactiveReason`, its account), which is enough to show what can be activated. Every row carries `status`.
  account_id: '1772489413932732258', # String | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same `accounts[].externalAccountId` that `GET /v1/connect/airbnb` returns and `DELETE /v1/connect/airbnb?accountId=` accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account's rows (the default, unchanged). Every row carries `accountId` + `accountName` either way, so you can group without a second call.  An id that is not connected to THIS workspace returns `404 not_found` with your own ids in `valid_values` — we do not distinguish \"no such host\" from \"someone else's host\", because confirming the latter would leak another workspace's account.  Note this is NOT the `X-Account-Id` header, which carries a connection id and cannot tell two Airbnb hosts apart.
  include: 'amenities,thumbnail' # String | Comma-separated expansions. Currently supported: `amenities` (adds `amenities` and `accessibility_amenities` arrays to each connection, sourced from the local `listings_airbnb_amenities` cache) and `thumbnail` (adds `thumbnailUrl` to each listing). Unknown values return 422 with a `valid_values` envelope.
}

begin
  # List Airbnb listings
  result = api_instance.list_airbnb_listings(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listings: #{e}"
end
```

#### Using the list_airbnb_listings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbListingListResponse>, Integer, Hash)> list_airbnb_listings_with_http_info(opts)

```ruby
begin
  # List Airbnb listings
  data, status_code, headers = api_instance.list_airbnb_listings_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbListingListResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_listings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** | &#x60;active&#x60; (default) leaves inactive listings out. &#x60;inactive&#x60; returns only them and &#x60;all&#x60; returns both. An inactive listing comes back with identity fields only (ids, &#x60;name&#x60;, &#x60;city&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60;, its account), which is enough to show what can be activated. Every row carries &#x60;status&#x60;. | [optional][default to &#39;active&#39;] |
| **account_id** | **String** | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart. | [optional] |
| **include** | **String** | Comma-separated expansions. Currently supported: &#x60;amenities&#x60; (adds &#x60;amenities&#x60; and &#x60;accessibility_amenities&#x60; arrays to each connection, sourced from the local &#x60;listings_airbnb_amenities&#x60; cache) and &#x60;thumbnail&#x60; (adds &#x60;thumbnailUrl&#x60; to each listing). Unknown values return 422 with a &#x60;valid_values&#x60; envelope. | [optional] |

### Return type

[**AirbnbListingListResponse**](AirbnbListingListResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_optimize_opportunities

> <AirbnbOptimizeWorkspaceResponse> list_airbnb_optimize_opportunities(opts)

List Optimize for Airbnb opportunities across the workspace

Every listing with Optimize for Airbnb opportunities Airbnb still offers (withdrawn ones are left out), with each opportunity's state and latest decision, plus `feature`: how many of the workspace's Airbnb accounts Airbnb has switched the feature on for. Inactive listings are left out.  Opt several in or out at once with `POST /v1/channels/airbnb/optimize/bulk`. Airbnb's demand insight is not a guarantee of bookings.  Guide: https://repull.dev/docs/channels/airbnb-optimize

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
opts = {
  state: 'open', # String | Only opportunities in this state; listings left with none are left out.
  listing_id: 56, # Integer | Only this listing.
  limit: 56, # Integer | Listings per page.
  cursor: 'cursor_example', # String | `pagination.nextCursor` from the previous page.
  offset: 56, # Integer | Alternative to `cursor`: listings to skip.
  include_total: true # Boolean | Include `pagination.total`.
}

begin
  # List Optimize for Airbnb opportunities across the workspace
  result = api_instance.list_airbnb_optimize_opportunities(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_optimize_opportunities: #{e}"
end
```

#### Using the list_airbnb_optimize_opportunities_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbOptimizeWorkspaceResponse>, Integer, Hash)> list_airbnb_optimize_opportunities_with_http_info(opts)

```ruby
begin
  # List Optimize for Airbnb opportunities across the workspace
  data, status_code, headers = api_instance.list_airbnb_optimize_opportunities_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbOptimizeWorkspaceResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_optimize_opportunities_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **state** | **String** | Only opportunities in this state; listings left with none are left out. | [optional] |
| **listing_id** | **Integer** | Only this listing. | [optional] |
| **limit** | **Integer** | Listings per page. | [optional][default to 50] |
| **cursor** | **String** | &#x60;pagination.nextCursor&#x60; from the previous page. | [optional] |
| **offset** | **Integer** | Alternative to &#x60;cursor&#x60;: listings to skip. | [optional] |
| **include_total** | **Boolean** | Include &#x60;pagination.total&#x60;. | [optional][default to true] |

### Return type

[**AirbnbOptimizeWorkspaceResponse**](AirbnbOptimizeWorkspaceResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_property_photos

> <ListAirbnbPropertyPhotos200Response> list_airbnb_property_photos(id)

List an Airbnb property's photos

The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (`/v1/channels/airbnb/listings/{id}/photos`), and a room needs its own photos even when the property has a full set. The `overview` collection comes first; its first photo is the property's cover.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = '1516536547027629608' # String | The Airbnb property id, or `airbnb:<propertyId>`.

begin
  # List an Airbnb property's photos
  result = api_instance.list_airbnb_property_photos(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_property_photos: #{e}"
end
```

#### Using the list_airbnb_property_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListAirbnbPropertyPhotos200Response>, Integer, Hash)> list_airbnb_property_photos_with_http_info(id)

```ruby
begin
  # List an Airbnb property's photos
  data, status_code, headers = api_instance.list_airbnb_property_photos_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListAirbnbPropertyPhotos200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_property_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;. |  |

### Return type

[**ListAirbnbPropertyPhotos200Response**](ListAirbnbPropertyPhotos200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_reservations

> <AirbnbReservationListResponse> list_airbnb_reservations(opts)

List Airbnb reservations

**Deprecated** — use `GET /v1/reservations?platform=airbnb&include=channel_data (airbnb_listing_id, account, start_date / end_date, status)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-reservations). It is removed only once no one calls it.  Cursor-paginated list of reservations sourced directly from Airbnb. Use this when you need Airbnb-specific fields (guest payout split, cancellation policy snapshot) that the unified `/v1/reservations` endpoint flattens away.  Each row has the Airbnb `confirmationCode`, the `reservationId` of the same stay on `GET /v1/reservations/{id}`, the Repull `listingId` and Airbnb `airbnbListingId`, a normalised `status`, `checkIn`/`checkOut` dates, `totalPrice` + `currency` (what the guest paid) and `payout` + `payoutCurrency` (what the host receives). Airbnb's own record follows (`airbnbStatus`, `totalPaidAmount`, `expectedPayoutAmount`, …) for integrations already reading it.  **Real time.** Airbnb notifies Repull of every new booking, change and cancellation as it happens, on every access level (read-only included): it is here within seconds and fires `reservation.created` / `reservation.updated` / `reservation.cancelled` within about a minute. `dataFreshness.lastSyncedAt` is the last full re-read of the account, not the age of these rows.  Walk pages with `?cursor=<pagination.nextCursor>` until `pagination.hasMore` is `false`. The cursor is opaque — never construct or parse it client-side.  `?offset=` is also accepted as a first-class alias for shallow paging (0..10000) — see the `offset` parameter below. Mutually exclusive with `cursor`. Internally this walks upstream Airbnb cursor pages to skip rows, so deep offsets cost N/limit upstream round-trips; cursor remains the better choice for deep pagination.  When `status` is omitted, all statuses are returned (Airbnb defaults to `accepted` only on its own surface, but this endpoint normalises to \"all\"). Pass `?status=accepted` to scope.  Reservations on inactive listings are left out (counts and cursors included); they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (`listing_id`) returns `403 listing_inactive`.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
opts = {
  account_id: '1772489413932732258', # String | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same `accounts[].externalAccountId` that `GET /v1/connect/airbnb` returns and `DELETE /v1/connect/airbnb?accountId=` accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account's rows (the default, unchanged). Every row carries `accountId` + `accountName` either way, so you can group without a second call.  An id that is not connected to THIS workspace returns `404 not_found` with your own ids in `valid_values` — we do not distinguish \"no such host\" from \"someone else's host\", because confirming the latter would leak another workspace's account.  Note this is NOT the `X-Account-Id` header, which carries a connection id and cannot tell two Airbnb hosts apart.
  cursor: 'cursor_example', # String | Opaque cursor returned by the previous response's `pagination.nextCursor`. Omit to fetch the first page.
  offset: 56, # Integer | First-class alias for cursor-based pagination. Mutually exclusive with `cursor` — passing both returns 422. Accepts integers in `[0, 10000]`; deeper walks must use `cursor` (constant per-page cost). The response always includes `pagination.nextCursor` so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying.
  limit: 56, # Integer | Max items per page. Hard cap is 100.
  listing_id: 'listing_id_example', # String | Filter to one Airbnb listing id (numeric string).
  status: 'pending', # String | Filter by the normalised `status`. `completed` = accepted and already checked out. Airbnb's raw values (`accept`, `cancelled_by_guest`, …) are accepted too. Omit to receive all statuses; an unknown value returns `400 invalid_params`.
  start_date: Date.parse('2013-10-20'), # Date | ISO 8601 (YYYY-MM-DD) lower bound on Airbnb's date range filter.
  end_date: Date.parse('2013-10-20'), # Date | ISO 8601 (YYYY-MM-DD) upper bound on Airbnb's date range filter.
  include_total: true # Boolean | Whether to include `pagination.total`. Always populated when Airbnb returns a total count (effectively always); accepted for shape symmetry with the rest of the API.
}

begin
  # List Airbnb reservations
  result = api_instance.list_airbnb_reservations(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_reservations: #{e}"
end
```

#### Using the list_airbnb_reservations_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbReservationListResponse>, Integer, Hash)> list_airbnb_reservations_with_http_info(opts)

```ruby
begin
  # List Airbnb reservations
  data, status_code, headers = api_instance.list_airbnb_reservations_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbReservationListResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_reservations_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **String** | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart. | [optional] |
| **cursor** | **String** | Opaque cursor returned by the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page. | [optional] |
| **offset** | **Integer** | First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. | [optional][default to 0] |
| **limit** | **Integer** | Max items per page. Hard cap is 100. | [optional][default to 50] |
| **listing_id** | **String** | Filter to one Airbnb listing id (numeric string). | [optional] |
| **status** | **String** | Filter by the normalised &#x60;status&#x60;. &#x60;completed&#x60; &#x3D; accepted and already checked out. Airbnb&#39;s raw values (&#x60;accept&#x60;, &#x60;cancelled_by_guest&#x60;, …) are accepted too. Omit to receive all statuses; an unknown value returns &#x60;400 invalid_params&#x60;. | [optional] |
| **start_date** | **Date** | ISO 8601 (YYYY-MM-DD) lower bound on Airbnb&#39;s date range filter. | [optional] |
| **end_date** | **Date** | ISO 8601 (YYYY-MM-DD) upper bound on Airbnb&#39;s date range filter. | [optional] |
| **include_total** | **Boolean** | Whether to include &#x60;pagination.total&#x60;. Always populated when Airbnb returns a total count (effectively always); accepted for shape symmetry with the rest of the API. | [optional][default to true] |

### Return type

[**AirbnbReservationListResponse**](AirbnbReservationListResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_reviews

> <AirbnbReviewListResponse> list_airbnb_reviews(opts)

List Airbnb reviews

List reviews left by guests on Airbnb listings in this workspace. Includes both reviews of the host and reviews of the guest (where the host has not yet submitted theirs).  Newest first, with reviews not yet submitted ahead of them. Walk pages with `?cursor=<pagination.nextCursor>` until `pagination.hasMore` is `false`; `pagination.total` is the number of reviews matching the filters. The cursor is opaque — never construct or parse it client-side.  Reviews of inactive listings are left out; they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (`listing_id`) returns `403 listing_inactive`.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
opts = {
  account_id: '1772489413932732258', # String | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same `accounts[].externalAccountId` that `GET /v1/connect/airbnb` returns and `DELETE /v1/connect/airbnb?accountId=` accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account's rows (the default, unchanged). Every row carries `accountId` + `accountName` either way, so you can group without a second call.  An id that is not connected to THIS workspace returns `404 not_found` with your own ids in `valid_values` — we do not distinguish \"no such host\" from \"someone else's host\", because confirming the latter would leak another workspace's account.  Note this is NOT the `X-Account-Id` header, which carries a connection id and cannot tell two Airbnb hosts apart.
  cursor: 'cursor_example', # String | Opaque cursor returned by the previous response's `pagination.nextCursor`. Omit to fetch the first page.
  offset: 56, # Integer | First-class alias for cursor-based pagination. Mutually exclusive with `cursor` — passing both returns 422. Accepts integers in `[0, 10000]`; deeper walks must use `cursor` (constant per-page cost). The response always includes `pagination.nextCursor` so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying.
  limit: 56, # Integer | Max items per page — max 200 per page. A larger value returns 200 per page; follow `pagination.nextCursor` for the rest.
  listing_id: 'listing_id_example' # String | Filter to one listing: its Airbnb listing id (`airbnbListingId` on each review) or its Repull listing id.
}

begin
  # List Airbnb reviews
  result = api_instance.list_airbnb_reviews(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_reviews: #{e}"
end
```

#### Using the list_airbnb_reviews_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbReviewListResponse>, Integer, Hash)> list_airbnb_reviews_with_http_info(opts)

```ruby
begin
  # List Airbnb reviews
  data, status_code, headers = api_instance.list_airbnb_reviews_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbReviewListResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_reviews_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **String** | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart. | [optional] |
| **cursor** | **String** | Opaque cursor returned by the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page. | [optional] |
| **offset** | **Integer** | First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. | [optional][default to 0] |
| **limit** | **Integer** | Max items per page — max 200 per page. A larger value returns 200 per page; follow &#x60;pagination.nextCursor&#x60; for the rest. | [optional][default to 200] |
| **listing_id** | **String** | Filter to one listing: its Airbnb listing id (&#x60;airbnbListingId&#x60; on each review) or its Repull listing id. | [optional] |

### Return type

[**AirbnbReviewListResponse**](AirbnbReviewListResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_thread_messages

> <ListAirbnbThreadMessages200Response> list_airbnb_thread_messages(thread_id, opts)

Get Airbnb messages

Messages stored for an Airbnb thread, as recorded rows (not the unified `Message` shape — use `GET /v1/conversations/{id}/messages` for that). By default returns 50 per page, newest first; walk older pages with `?cursor=` (the `pagination.nextCursor` of the previous page) until `pagination.hasMore` is `false`. `?all=true` returns up to 1000 rows oldest-first in one response, with no `pagination`.  Each row carries `attachments` — photos and other files on that message, inbound or outbound — in the same shape as the unified endpoint.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
thread_id = 'thread_id_example' # String | 
opts = {
  cursor: 'cursor_example', # String | `pagination.nextCursor` from the previous page.
  all: true # Boolean | `true` returns up to 1000 messages oldest-first in one response, without `pagination`.
}

begin
  # Get Airbnb messages
  result = api_instance.list_airbnb_thread_messages(thread_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_thread_messages: #{e}"
end
```

#### Using the list_airbnb_thread_messages_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListAirbnbThreadMessages200Response>, Integer, Hash)> list_airbnb_thread_messages_with_http_info(thread_id, opts)

```ruby
begin
  # Get Airbnb messages
  data, status_code, headers = api_instance.list_airbnb_thread_messages_with_http_info(thread_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListAirbnbThreadMessages200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_thread_messages_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **thread_id** | **String** |  |  |
| **cursor** | **String** | &#x60;pagination.nextCursor&#x60; from the previous page. | [optional] |
| **all** | **Boolean** | &#x60;true&#x60; returns up to 1000 messages oldest-first in one response, without &#x60;pagination&#x60;. | [optional] |

### Return type

[**ListAirbnbThreadMessages200Response**](ListAirbnbThreadMessages200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_threads

> <AirbnbThreadListResponse> list_airbnb_threads(opts)

List Airbnb message threads

List Airbnb message threads (one per guest conversation), newest activity first (up to 200). Only Airbnb threads: conversations from other channels are on their own channel routes (`GET /v1/channels/vrbo/messaging`) or `GET /v1/conversations`.  Threads on inactive listings are left out; they keep syncing and reappear once the listing is activated. Filtering by an inactive listing (`listing_id`) returns `403 listing_inactive`.  **Several Airbnb accounts?** A workspace can connect more than one. By default this returns every connected account's rows; pass `?account_id=<airbnb host id>` to scope to one. Every row carries `accountId` + `accountName` either way, and `dataFreshness.accounts[]` reports each account's freshness separately, so one disconnected host no longer marks the whole response stale.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
opts = {
  account_id: '1772489413932732258' # String | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same `accounts[].externalAccountId` that `GET /v1/connect/airbnb` returns and `DELETE /v1/connect/airbnb?accountId=` accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account's rows (the default, unchanged). Every row carries `accountId` + `accountName` either way, so you can group without a second call.  An id that is not connected to THIS workspace returns `404 not_found` with your own ids in `valid_values` — we do not distinguish \"no such host\" from \"someone else's host\", because confirming the latter would leak another workspace's account.  Note this is NOT the `X-Account-Id` header, which carries a connection id and cannot tell two Airbnb hosts apart.
}

begin
  # List Airbnb message threads
  result = api_instance.list_airbnb_threads(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_threads: #{e}"
end
```

#### Using the list_airbnb_threads_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbThreadListResponse>, Integer, Hash)> list_airbnb_threads_with_http_info(opts)

```ruby
begin
  # List Airbnb message threads
  data, status_code, headers = api_instance.list_airbnb_threads_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbThreadListResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_threads_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **String** | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart. | [optional] |

### Return type

[**AirbnbThreadListResponse**](AirbnbThreadListResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_airbnb_transactions

> <ListAirbnbTransactions200Response> list_airbnb_transactions(opts)

List Airbnb transactions (settlement ledger)

**Deprecated** — use `GET /v1/transactions?platform=airbnb (account_id, start_date, end_date, status, type, payout_id, confirmation_code; Airbnb fields in `details.airbnb`)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-transactions). It is removed only once no one calls it.  The Airbnb settlement ledger for this workspace: every payout Airbnb sent to the host, each followed by the lines it paid — reservations and their installments, adjustments, resolution payouts and adjustments, cancellation fees. A payout's lines' signed `amount`s sum to its `payout.paidOutAmount` exactly, negative lines included (an adjustment offset against a later payout appears under that payout). Lines not paid out yet belong to no payout: `status: RELEASED` lines were released by Airbnb (their date has passed) and are waiting for a payout — a held payout, or one accumulating toward the host's payout threshold or schedule; `status: UPCOMING` lines are not released yet. When a line is paid it appears as `COMPLETED` under its payout and its unpaid line goes away.  **Ids are stable.** Airbnb sends no line id and no payout id on lines, so Repull derives them deterministically: a Payout row's id is Airbnb's payout id; a line's is `<payoutId>:<type>:<confirmationCode>:<n>`. The same line has the same id on every refresh and every page, so you can upsert on `transactionId`. A payout that nets to $0.00 has no Airbnb id; it gets a derived `Z-<date>-<hash>` id with `payout.payoutIdSynthetic: true`.  **Order:** newest first by the payout's date; each Payout row is followed by its lines in Airbnb's order (`payout.lineIndex`).  **Dates:** `start_date` / `end_date` match the payout's date for settled lines (a line can be dated the day before its payout, and is still returned with it) and the line's own date for UPCOMING lines.  **Pure DB read** — never calls Airbnb. Refresh with `POST` on this path. `dataFreshness` reports when each account's ledger was last refreshed.  Nothing about a listing that is inactive in Repull (not billed) is served — no lines, no counts, no totals: its lines are left out, paid or not; a payout whose lines are all on inactive listings is left out; a payout that also paid active listings shows only those lines, and its `amount` / `payout.paidOutAmount` are their sum, not the bank transfer. A line tied to no listing (an account-level adjustment) is served only when its account has an active listing; a line on an Airbnb listing not in Repull at all is served. Activate the listings to see each line. Lines Repull cannot match to a reservation keep `reservationId: null`.  **Not in Airbnb's transaction history** (listed in `unavailableFields`): taxes Airbnb collects and remits itself, and the guest-paid total (see the reservation's financial breakdown); pass-through occupancy tax paid to the host does appear, as its own `Pass Through Tot` lines, the original line a refund or reversal reverses (it names the stay and the resolution), and currency-conversion amounts (only the payout currency is reported).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
opts = {
  account_id: '1772489413932732258', # String | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same `accounts[].externalAccountId` that `GET /v1/connect/airbnb` returns and `DELETE /v1/connect/airbnb?accountId=` accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account's rows (the default, unchanged). Every row carries `accountId` + `accountName` either way, so you can group without a second call.  An id that is not connected to THIS workspace returns `404 not_found` with your own ids in `valid_values` — we do not distinguish \"no such host\" from \"someone else's host\", because confirming the latter would leak another workspace's account.  Note this is NOT the `X-Account-Id` header, which carries a connection id and cannot tell two Airbnb hosts apart.
  start_date: Date.parse('2013-10-20'), # Date | Inclusive lower bound on the payout's date (the line's own date for unpaid `RELEASED` / `UPCOMING` lines). YYYY-MM-DD.
  end_date: Date.parse('2013-10-20'), # Date | Inclusive upper bound, as `start_date`.
  status: 'COMPLETED', # String | `COMPLETED` (paid out), `RELEASED` (released by Airbnb, not paid out yet) or `UPCOMING` (not released yet).
  type: 'type_example', # String | Airbnb's line type, exact match ignoring case — e.g. `Payout`, `Reservation`, `Adjustment`, `Resolution Payout`.
  payout_id: 'payout_id_example', # String | One payout: its Payout row and all its lines.
  confirmation_code: 'confirmation_code_example', # String | Every line for one reservation — each installment, adjustment and resolution.
  limit: 56, # Integer | Lines per page. Hard cap is 500.
  cursor: 'cursor_example' # String | Opaque cursor returned by the previous response's `pagination.nextCursor`. Omit to fetch the first page.
}

begin
  # List Airbnb transactions (settlement ledger)
  result = api_instance.list_airbnb_transactions(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_transactions: #{e}"
end
```

#### Using the list_airbnb_transactions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListAirbnbTransactions200Response>, Integer, Hash)> list_airbnb_transactions_with_http_info(opts)

```ruby
begin
  # List Airbnb transactions (settlement ledger)
  data, status_code, headers = api_instance.list_airbnb_transactions_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListAirbnbTransactions200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->list_airbnb_transactions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **String** | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart. | [optional] |
| **start_date** | **Date** | Inclusive lower bound on the payout&#39;s date (the line&#39;s own date for unpaid &#x60;RELEASED&#x60; / &#x60;UPCOMING&#x60; lines). YYYY-MM-DD. | [optional] |
| **end_date** | **Date** | Inclusive upper bound, as &#x60;start_date&#x60;. | [optional] |
| **status** | **String** | &#x60;COMPLETED&#x60; (paid out), &#x60;RELEASED&#x60; (released by Airbnb, not paid out yet) or &#x60;UPCOMING&#x60; (not released yet). | [optional] |
| **type** | **String** | Airbnb&#39;s line type, exact match ignoring case — e.g. &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Adjustment&#x60;, &#x60;Resolution Payout&#x60;. | [optional] |
| **payout_id** | **String** | One payout: its Payout row and all its lines. | [optional] |
| **confirmation_code** | **String** | Every line for one reservation — each installment, adjustment and resolution. | [optional] |
| **limit** | **Integer** | Lines per page. Hard cap is 500. | [optional][default to 100] |
| **cursor** | **String** | Opaque cursor returned by the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page. | [optional] |

### Return type

[**ListAirbnbTransactions200Response**](ListAirbnbTransactions200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## map_airbnb_listing

> <MapAirbnbListingResponse> map_airbnb_listing(map_airbnb_listing_request)

Map an Airbnb listing to a Repull listing

Link an existing Airbnb listing to a canonical Repull listing/property. **API-key-scoped** (unlike the Booking room mapping, which is Connect-session-scoped).  Discover the `airbnbId` (+ `hostId`) via `GET /v1/channels/airbnb/listings`, then re-point it at the `listingId` of your choice — the dedup / consolidation case where the Airbnb sync auto-created its own listing but you want the inventory under an existing property.  Repoints both the Airbnb record and its platform link to the target listing in one transaction. Idempotent — re-mapping to the same listing is a 200 no-op (`alreadyMapped: true`). Scope is enforced against your workspace on both the target listing and the existing Airbnb record; a listing that already links a different Airbnb listing returns 409.  Returns `403 listing_inactive` when the target listing, or the listing the Airbnb listing is mapped to now, is inactive; nothing is changed.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
map_airbnb_listing_request = Repull::MapAirbnbListingRequest.new({airbnb_id: 'airbnb_id_example', listing_id: 37}) # MapAirbnbListingRequest | 

begin
  # Map an Airbnb listing to a Repull listing
  result = api_instance.map_airbnb_listing(map_airbnb_listing_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->map_airbnb_listing: #{e}"
end
```

#### Using the map_airbnb_listing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<MapAirbnbListingResponse>, Integer, Hash)> map_airbnb_listing_with_http_info(map_airbnb_listing_request)

```ruby
begin
  # Map an Airbnb listing to a Repull listing
  data, status_code, headers = api_instance.map_airbnb_listing_with_http_info(map_airbnb_listing_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <MapAirbnbListingResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->map_airbnb_listing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **map_airbnb_listing_request** | [**MapAirbnbListingRequest**](MapAirbnbListingRequest.md) |  |  |

### Return type

[**MapAirbnbListingResponse**](MapAirbnbListingResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## reorder_airbnb_listing_photos

> <ReorderAirbnbListingPhotos200Response> reorder_airbnb_listing_photos(id, reorder_airbnb_listing_photos_request)

Reorder the Airbnb photo tour

Set the order of a listing's photo tour in one call. **Write-side** — calls Airbnb upstream.  Send the photo ids in the order you want them shown, first photo first. Ids you leave out keep their current relative order behind the ones you list, so moving one photo to the front is `{\"photo_ids\": [\"<id>\"]}`. Positions are then written as a dense run starting at 1.  Airbnb has no bulk photo endpoint — order is one `sort_order` per photo — so this saves a loop of up to 200 requests against your rate limit and makes the partial-failure case reportable. How much is atomic:  - Everything is validated before anything is written. A duplicate id, an id that is not on this listing, an inactive listing or a missing connection all fail with **zero** upstream writes. - Only photos whose position actually changes are written; re-sending the order you already have writes nothing. - On the first upstream failure the run stops — nothing after it is attempted. The error carries `applied`, `failed_photo_id` and `not_attempted`, uses Airbnb's own status (`422` rejected / `403` reauth / `429` / `502`), and the operation is idempotent: re-send the identical body to finish the run. - Our stored copy records what actually landed, never the intent.  Validation is against our cached copy of the tour, so a listing whose photos have never synced returns `404` — use `PATCH /photos` (which needs no cache) until the first sync lands.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
reorder_airbnb_listing_photos_request = Repull::ReorderAirbnbListingPhotosRequest.new({photo_ids: ['photo_ids_example']}) # ReorderAirbnbListingPhotosRequest | 

begin
  # Reorder the Airbnb photo tour
  result = api_instance.reorder_airbnb_listing_photos(id, reorder_airbnb_listing_photos_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->reorder_airbnb_listing_photos: #{e}"
end
```

#### Using the reorder_airbnb_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReorderAirbnbListingPhotos200Response>, Integer, Hash)> reorder_airbnb_listing_photos_with_http_info(id, reorder_airbnb_listing_photos_request)

```ruby
begin
  # Reorder the Airbnb photo tour
  data, status_code, headers = api_instance.reorder_airbnb_listing_photos_with_http_info(id, reorder_airbnb_listing_photos_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReorderAirbnbListingPhotos200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->reorder_airbnb_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **reorder_airbnb_listing_photos_request** | [**ReorderAirbnbListingPhotosRequest**](ReorderAirbnbListingPhotosRequest.md) |  |  |

### Return type

[**ReorderAirbnbListingPhotos200Response**](ReorderAirbnbListingPhotos200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## respond_airbnb_review

> <AirbnbReview> respond_airbnb_review(id, respond_airbnb_review_request)

Respond to Airbnb review

**Deprecated — use `POST /v1/reviews/{id}/reply`**, which replies to a review from any channel. This route keeps working unchanged.  Post a public host response to a guest review. Airbnb allows one response per review — repeated POSTs return 409. Response text is capped at 1000 characters.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Airbnb review id.
respond_airbnb_review_request = Repull::RespondAirbnbReviewRequest.new({response: 'response_example'}) # RespondAirbnbReviewRequest | 

begin
  # Respond to Airbnb review
  result = api_instance.respond_airbnb_review(id, respond_airbnb_review_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->respond_airbnb_review: #{e}"
end
```

#### Using the respond_airbnb_review_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbReview>, Integer, Hash)> respond_airbnb_review_with_http_info(id, respond_airbnb_review_request)

```ruby
begin
  # Respond to Airbnb review
  data, status_code, headers = api_instance.respond_airbnb_review_with_http_info(id, respond_airbnb_review_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbReview>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->respond_airbnb_review_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Airbnb review id. |  |
| **respond_airbnb_review_request** | [**RespondAirbnbReviewRequest**](RespondAirbnbReviewRequest.md) |  |  |

### Return type

[**AirbnbReview**](AirbnbReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## respond_airbnb_review_legacy

> respond_airbnb_review_legacy

Respond to / submit Airbnb review (legacy)

Legacy action-based shape. Body `{ action: \"respond\"|\"submit\", reviewId, response?, review? }`. Kept for backwards compatibility — prefer `POST /v1/reviews/{id}/guest-review` (review a guest) and `POST /v1/reviews/{id}/reply` (reply) for new integrations.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new

begin
  # Respond to / submit Airbnb review (legacy)
  api_instance.respond_airbnb_review_legacy
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->respond_airbnb_review_legacy: #{e}"
end
```

#### Using the respond_airbnb_review_legacy_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> respond_airbnb_review_legacy_with_http_info

```ruby
begin
  # Respond to / submit Airbnb review (legacy)
  data, status_code, headers = api_instance.respond_airbnb_review_legacy_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->respond_airbnb_review_legacy_with_http_info: #{e}"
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


## send_airbnb_message

> <SendAirbnbMessage201Response> send_airbnb_message(thread_id, send_airbnb_message_request)

Send Airbnb message

Send a message in an Airbnb thread as the host. Airbnb enforces content rules (no off-platform contact info, no external URLs) — violating messages are rejected upstream and surface as `422 airbnb_rejected` carrying Airbnb's own reason. Resending the same text is refused again; edit it first. `502 airbnb_error` is the other answer and means something else entirely: Airbnb did not complete the send, so retry it unchanged.  ### Sending a photo or video (`mediaUrl`)  Airbnb only accepts media uploaded to a signed URL it issues, one file per message and no text on the same message. With `mediaUrl`, Repull downloads the file (public `https://` only, 10 MB max), reads its real type from the bytes (JPEG, PNG, GIF, WebP — converted to JPEG — or MP4/QuickTime), uploads it to Airbnb and sends it; `message`, if given, follows as a separate message. This is the same flow as `POST /v1/conversations/{id}/messages` with `attachments` — prefer that endpoint, which also takes several files per request. The response is a `SendMessageResponse`, the send is recorded in the conversation, and failures are the 422 codes documented there (`attachment_type_not_supported`, `attachment_too_large`, `message_not_sent` for a pre-booking thread, …). The thread must already be synced to Repull (`GET /v1/conversations` lists them), otherwise `404`.  Text-only sends (no `mediaUrl`) go straight to Airbnb and return Airbnb's message object.  The `{threadId}` is the Airbnb thread id — the `externalThreadId` field on a unified `Conversation` (`GET /v1/conversations`).  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
thread_id = 'thread_id_example' # String | Airbnb thread id (the `externalThreadId` on a unified `Conversation`).
send_airbnb_message_request = Repull::SendAirbnbMessageRequest.new # SendAirbnbMessageRequest | 

begin
  # Send Airbnb message
  result = api_instance.send_airbnb_message(thread_id, send_airbnb_message_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->send_airbnb_message: #{e}"
end
```

#### Using the send_airbnb_message_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SendAirbnbMessage201Response>, Integer, Hash)> send_airbnb_message_with_http_info(thread_id, send_airbnb_message_request)

```ruby
begin
  # Send Airbnb message
  data, status_code, headers = api_instance.send_airbnb_message_with_http_info(thread_id, send_airbnb_message_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SendAirbnbMessage201Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->send_airbnb_message_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **thread_id** | **String** | Airbnb thread id (the &#x60;externalThreadId&#x60; on a unified &#x60;Conversation&#x60;). |  |
| **send_airbnb_message_request** | [**SendAirbnbMessageRequest**](SendAirbnbMessageRequest.md) |  |  |

### Return type

[**SendAirbnbMessage201Response**](SendAirbnbMessage201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_airbnb_listing_contract_reasons

> <SetAirbnbListingContractReasons200Response> set_airbnb_listing_contract_reasons(id, set_airbnb_listing_contract_reasons_request)

Set Airbnb listing contract reasons

Replace the reasons for the listing's contract (why the host needs guests to read it). Needs Full access. The first file's upload sets the reasons too; use this to change them later.  Guide: https://repull.dev/docs/channels/airbnb/contracts#reasons.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.
set_airbnb_listing_contract_reasons_request = Repull::SetAirbnbListingContractReasonsRequest.new({reasons: [Repull::SetAirbnbListingContractReasonsRequestReasonsInner.new({type: 'required_by_law_or_hoa'})]}) # SetAirbnbListingContractReasonsRequest | 

begin
  # Set Airbnb listing contract reasons
  result = api_instance.set_airbnb_listing_contract_reasons(id, set_airbnb_listing_contract_reasons_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->set_airbnb_listing_contract_reasons: #{e}"
end
```

#### Using the set_airbnb_listing_contract_reasons_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SetAirbnbListingContractReasons200Response>, Integer, Hash)> set_airbnb_listing_contract_reasons_with_http_info(id, set_airbnb_listing_contract_reasons_request)

```ruby
begin
  # Set Airbnb listing contract reasons
  data, status_code, headers = api_instance.set_airbnb_listing_contract_reasons_with_http_info(id, set_airbnb_listing_contract_reasons_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SetAirbnbListingContractReasons200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->set_airbnb_listing_contract_reasons_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |
| **set_airbnb_listing_contract_reasons_request** | [**SetAirbnbListingContractReasonsRequest**](SetAirbnbListingContractReasonsRequest.md) |  |  |

### Return type

[**SetAirbnbListingContractReasons200Response**](SetAirbnbListingContractReasons200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_airbnb_listing_cover_photo

> <SetAirbnbListingCoverPhoto200Response> set_airbnb_listing_cover_photo(id, set_airbnb_listing_cover_photo_request)

Set the Airbnb cover photo

Choose which photo leads the listing. **Write-side** — calls Airbnb upstream.  Airbnb has no \"cover\" field: the cover is the first photo of the tour, so this is a position write. Usually it is a single upstream request — the chosen photo takes a position below the current first one and nothing else moves. When the tour already starts at position 1 and there is no room below it, the tour is renumbered instead, one request per photo whose position actually changes, with the same stop-at-first-failure reporting as `PUT /photos/order` (`applied`, `failed_photo_id`, `not_attempted`; re-send the identical body to finish).  The listing thumbnail — what every list view renders — is repointed at the new cover, so the change is not visible only inside the photo tour.  The photo must already be in our cached copy of the tour; one uploaded since the last sync returns `404`, and `PATCH /photos` can set its position in the meantime.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
set_airbnb_listing_cover_photo_request = Repull::SetAirbnbListingCoverPhotoRequest.new({photo_id: 'photo_id_example'}) # SetAirbnbListingCoverPhotoRequest | 

begin
  # Set the Airbnb cover photo
  result = api_instance.set_airbnb_listing_cover_photo(id, set_airbnb_listing_cover_photo_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->set_airbnb_listing_cover_photo: #{e}"
end
```

#### Using the set_airbnb_listing_cover_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SetAirbnbListingCoverPhoto200Response>, Integer, Hash)> set_airbnb_listing_cover_photo_with_http_info(id, set_airbnb_listing_cover_photo_request)

```ruby
begin
  # Set the Airbnb cover photo
  data, status_code, headers = api_instance.set_airbnb_listing_cover_photo_with_http_info(id, set_airbnb_listing_cover_photo_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SetAirbnbListingCoverPhoto200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->set_airbnb_listing_cover_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **set_airbnb_listing_cover_photo_request** | [**SetAirbnbListingCoverPhotoRequest**](SetAirbnbListingCoverPhotoRequest.md) |  |  |

### Return type

[**SetAirbnbListingCoverPhoto200Response**](SetAirbnbListingCoverPhoto200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## sync_airbnb_transactions

> <SyncAirbnbTransactions200Response> sync_airbnb_transactions(opts)

Refresh Airbnb transactions

**Deprecated** — use `POST /v1/transactions/refresh with `platform: \"airbnb\"``, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-transactions). It is removed only once no one calls it.  Pull the transaction history from Airbnb into the ledger `GET` serves. Every connected Airbnb account is refreshed, or only `?account_id=`. Without dates: settled lines from the last 12 months, and every line not paid out yet from 12 months back to 12 months ahead — released lines that are held or accumulating keep their past release date, so the window reaches back for them. Safe to repeat: settled lines are upserted on their stable ids, never duplicated or removed; the unpaid lines inside the fetched window are replaced, so a line that has since been paid out moves to its payout. Each account reports its own outcome in `accounts[]`: one account Airbnb refuses (a revoked host, a listing Airbnb no longer serves) is reported there with Airbnb's reason and does not stop the others. When every account fails, the response is Airbnb's answer with its usual code.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
opts = {
  account_id: '1772489413932732258', # String | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same `accounts[].externalAccountId` that `GET /v1/connect/airbnb` returns and `DELETE /v1/connect/airbnb?accountId=` accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account's rows (the default, unchanged). Every row carries `accountId` + `accountName` either way, so you can group without a second call.  An id that is not connected to THIS workspace returns `404 not_found` with your own ids in `valid_values` — we do not distinguish \"no such host\" from \"someone else's host\", because confirming the latter would leak another workspace's account.  Note this is NOT the `X-Account-Id` header, which carries a connection id and cannot tell two Airbnb hosts apart.
  sync_airbnb_transactions_request: Repull::SyncAirbnbTransactionsRequest.new # SyncAirbnbTransactionsRequest | 
}

begin
  # Refresh Airbnb transactions
  result = api_instance.sync_airbnb_transactions(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->sync_airbnb_transactions: #{e}"
end
```

#### Using the sync_airbnb_transactions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SyncAirbnbTransactions200Response>, Integer, Hash)> sync_airbnb_transactions_with_http_info(opts)

```ruby
begin
  # Refresh Airbnb transactions
  data, status_code, headers = api_instance.sync_airbnb_transactions_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SyncAirbnbTransactions200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->sync_airbnb_transactions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **String** | Scope the response to ONE connected Airbnb account. The value is the Airbnb host id — the same &#x60;accounts[].externalAccountId&#x60; that &#x60;GET /v1/connect/airbnb&#x60; returns and &#x60;DELETE /v1/connect/airbnb?accountId&#x3D;&#x60; accepts.  A workspace can connect several Airbnb accounts. Omit this and you get every account&#39;s rows (the default, unchanged). Every row carries &#x60;accountId&#x60; + &#x60;accountName&#x60; either way, so you can group without a second call.  An id that is not connected to THIS workspace returns &#x60;404 not_found&#x60; with your own ids in &#x60;valid_values&#x60; — we do not distinguish \&quot;no such host\&quot; from \&quot;someone else&#39;s host\&quot;, because confirming the latter would leak another workspace&#39;s account.  Note this is NOT the &#x60;X-Account-Id&#x60; header, which carries a connection id and cannot tell two Airbnb hosts apart. | [optional] |
| **sync_airbnb_transactions_request** | [**SyncAirbnbTransactionsRequest**](SyncAirbnbTransactionsRequest.md) |  | [optional] |

### Return type

[**SyncAirbnbTransactions200Response**](SyncAirbnbTransactions200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_booking_settings

> <UpdateAirbnbBookingSettings200Response> update_airbnb_booking_settings(id, update_airbnb_booking_settings_request)

Update Airbnb booking settings

Set any subset of a listing's booking settings on Airbnb. Partial — a field you do not send is left as it is.  `{id}` is the **Repull listing id** (from `GET /v1/properties` or `GET /v1/channels/airbnb/listings`), not the Airbnb listing id; Repull translates it before calling Airbnb.  The body is validated before anything reaches Airbnb, so a bad value is a `422` naming the field rather than a failed upstream call. Unknown fields are refused rather than dropped.  **Two groups, applied in order.** Instant Book, check-in/out and the cancellation fields go to Airbnb's booking-settings resource. Advance notice, preparation time and booking window go to Airbnb's availability rules — Airbnb replaces that whole document, so Repull reads the current rules first and merges your change onto them, which is why setting a preparation time does not blank the listing's min/max nights. The response's `applied` array names the groups that were written.  **Grouped listings (Airbnb properties).** When Airbnb has grouped the listing into a property (`airbnbPropertyId` is set), Airbnb ignores a listing-level change of `instantBook`, `checkIn`, `checkOut` and `cancellation` (both policies and the non-refundable option), so Repull writes those to the property — **the change reaches every room of the property** — and the stay rules (`advanceNotice`, `preparationTime`, `bookingWindow`) to this listing. `appliedTo` says which went where. The property only accepts the cancellation policies it is eligible for: any other is a `422 invalid_params` with `valid_values`, and nothing is written.  **Cancellation policies.** `cancellation.shortStayPolicy` takes a short name (`flexible`, `moderate`, `limited`, `firm`, `strict`, `super_strict`) or Airbnb's id (`CANCEL_FIRM_14`). Before writing, Repull reads the policies Airbnb lets the listing use; any other policy is `422 invalid_params` with `field`, `valid_values` (the eligible ids) and a `fix` naming them, and nothing is written. `strict` and `super_strict` are deprecated by Airbnb and accepted only where the listing is still eligible for them. Before Dec 2026 Repull sent `firm` as CANCEL_FIRM_14, which is Airbnb's Limited; `firm` is now Airbnb's Firm, CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD.  **Guest controls.** `guestControls` sets whether the place suits children and infants and allows pets, smoking and events: `{\"guestControls\": {\"allowsPets\": true}}`. The ones you leave out keep their value.  **Non-refundable is a percentage here, a factor on Airbnb.** Send `cancellation.nonRefundable` `{ \"enabled\": true, \"discountPercent\": 10 }` (a whole percent, 1-30) and Repull switches on Airbnb's non-refundable option (CANCEL_TIERED_PRICING_NON_REFUNDABLE) with a price factor of 0.9, alongside the listing's cancellation policy. `enabled: false` (or `discountPercent: 0`) switches the option off. The response and `GET …/cancellation` report what Airbnb holds after the write, read back from Airbnb. The option is an add-on to the short-stay policy, so it is never listed in `eligiblePolicies`.  **Not exposed by Airbnb:** `preReservationMessage` and `automaticStayExtension`. Sending either returns a `422` explaining where to set it instead.  **Errors:** `403 connection_reauth_required` — Airbnb no longer accepts the connection for this listing (reconnect; retrying won't help). `403 listing_inactive` — the listing is inactive. `404 not_found` — no Airbnb-connected listing with this id in the workspace. `422 invalid_params` — the body is wrong; `field` names it. `422 airbnb_rejected` — Airbnb refused the change; `message` carries its reason. `429 airbnb_rate_limited` — back off. `502 airbnb_error` — Airbnb outage or timeout; retry.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.
update_airbnb_booking_settings_request = Repull::UpdateAirbnbBookingSettingsRequest.new # UpdateAirbnbBookingSettingsRequest | 

begin
  # Update Airbnb booking settings
  result = api_instance.update_airbnb_booking_settings(id, update_airbnb_booking_settings_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_booking_settings: #{e}"
end
```

#### Using the update_airbnb_booking_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbBookingSettings200Response>, Integer, Hash)> update_airbnb_booking_settings_with_http_info(id, update_airbnb_booking_settings_request)

```ruby
begin
  # Update Airbnb booking settings
  data, status_code, headers = api_instance.update_airbnb_booking_settings_with_http_info(id, update_airbnb_booking_settings_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbBookingSettings200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_booking_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |
| **update_airbnb_booking_settings_request** | [**UpdateAirbnbBookingSettingsRequest**](UpdateAirbnbBookingSettingsRequest.md) |  |  |

### Return type

[**UpdateAirbnbBookingSettings200Response**](UpdateAirbnbBookingSettings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_checkin_guide

> <UpdateAirbnbCheckinGuide200Response> update_airbnb_checkin_guide(id, update_airbnb_checkin_guide_request)

Replace the steps of an Airbnb check-in guide

Write the check-in guide guests see before arrival: an ordered list of text steps. **Replaces** every existing step, so send the whole guide; `{\"steps\": []}` removes them all. The response is the guide re-read from Airbnb after the write.  If the listing has no guide yet, one is created in `locale` (default: the existing guide's, else `en`).  Safe on failure: the new steps are created before the old ones are removed, and if a create fails the steps this call added are removed again, so the guide is never left emptier than it was.  Text steps only. Steps with photos need Airbnb's media upload and are not supported here yet. For the other arrival details use `PUT /v1/channels/airbnb/listings/{id}/details`: `check_in_option.instruction` (arrival instructions), `house_manual`, `directions`, `wifi_network`, `wifi_password`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
update_airbnb_checkin_guide_request = Repull::UpdateAirbnbCheckinGuideRequest.new({steps: [Repull::UpdateAirbnbCheckinGuideRequestStepsInner.new({notes: 'notes_example'})]}) # UpdateAirbnbCheckinGuideRequest | 

begin
  # Replace the steps of an Airbnb check-in guide
  result = api_instance.update_airbnb_checkin_guide(id, update_airbnb_checkin_guide_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_checkin_guide: #{e}"
end
```

#### Using the update_airbnb_checkin_guide_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbCheckinGuide200Response>, Integer, Hash)> update_airbnb_checkin_guide_with_http_info(id, update_airbnb_checkin_guide_request)

```ruby
begin
  # Replace the steps of an Airbnb check-in guide
  data, status_code, headers = api_instance.update_airbnb_checkin_guide_with_http_info(id, update_airbnb_checkin_guide_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbCheckinGuide200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_checkin_guide_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **update_airbnb_checkin_guide_request** | [**UpdateAirbnbCheckinGuideRequest**](UpdateAirbnbCheckinGuideRequest.md) |  |  |

### Return type

[**UpdateAirbnbCheckinGuide200Response**](UpdateAirbnbCheckinGuide200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_checkout_guide

> <UpdateAirbnbCheckoutGuide200Response> update_airbnb_checkout_guide(id, update_airbnb_checkout_guide_request)

Update the Airbnb checkout requests

Set what the guest is asked to do before leaving (`requestsBeforeCheckout`, one text) and the lock-up step (`lockUp: { enabled, detail }`) on the Airbnb listing. This is how checkout tasks reach Airbnb on its current API, and it needs no extra certification. Tasks such as returning keys, taking out the trash or turning things off go in `requestsBeforeCheckout` as text. The answer is what Airbnb holds after the write, read back.  Send only the fields to change; a field you leave out keeps its value. `null` (or `\"\"` for text) removes a field — Repull sends Airbnb the value that clears it. Turning lock-up off (`{ \"enabled\": false }` or `null`) removes its detail.  Airbnb allows 300 writes per minute that change the requests during the stay or before checkout, shared by every app user. Over it Airbnb rejects the **whole** update — no field in it is saved. Repull retries with backoff first; if it still fails you get `429 airbnb_rate_limited` saying so, and the same request can be sent again.  Airbnb reviews the requests text after saving it and never blocks the save: `contentReview` shows the result (webhook `listing.content_review.status_changed`).  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
update_airbnb_checkout_guide_request = Repull::UpdateAirbnbCheckoutGuideRequest.new # UpdateAirbnbCheckoutGuideRequest | 

begin
  # Update the Airbnb checkout requests
  result = api_instance.update_airbnb_checkout_guide(id, update_airbnb_checkout_guide_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_checkout_guide: #{e}"
end
```

#### Using the update_airbnb_checkout_guide_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbCheckoutGuide200Response>, Integer, Hash)> update_airbnb_checkout_guide_with_http_info(id, update_airbnb_checkout_guide_request)

```ruby
begin
  # Update the Airbnb checkout requests
  data, status_code, headers = api_instance.update_airbnb_checkout_guide_with_http_info(id, update_airbnb_checkout_guide_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbCheckoutGuide200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_checkout_guide_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **update_airbnb_checkout_guide_request** | [**UpdateAirbnbCheckoutGuideRequest**](UpdateAirbnbCheckoutGuideRequest.md) |  |  |

### Return type

[**UpdateAirbnbCheckoutGuide200Response**](UpdateAirbnbCheckoutGuide200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_house_rules

> <UpdateAirbnbHouseRules200Response> update_airbnb_house_rules(id, update_airbnb_house_rules_request)

Update Airbnb house rules

Two kinds of write, one per request:  **Listing-wide rules** — any of `requestsDuringStay` (the house rules as one text), `localRules` (`{ types, description }`, types `HOMEOWNERS_ASSOCIATION` / `LOCAL_GOVERNMENT`; rules that carry fines go here) and `quietHours` (`{ start, end }`, whole hours, one window that may not overlap 9:00–17:00). Written to the listing on Airbnb; the answer is what Airbnb holds after the write, read back. Send only the fields to change; a field you leave out keeps its value. `null` (or `\"\"` for text) removes a field — Repull sends Airbnb the value that clears it.  Airbnb allows 300 writes per minute that change the requests during the stay or before checkout, shared by every app user. Over it Airbnb rejects the **whole** update — no field in it is saved. Repull retries with backoff first; if it still fails you get `429 airbnb_rate_limited` saying so, and the same request can be sent again.  Airbnb reviews the requests text after saving it and never blocks the save: `contentReview` shows the result (webhook `listing.content_review.status_changed`).  **Written rules for one language** — `{ locale, houseRules }`, the same write as `PUT …/descriptions` `{ locale, description: { house_rules } }`, with the same answer (`written`, `blockedFields`).  On Airbnb the check-in and check-out times are booking settings: set them with `PUT …/booking-settings`. Whether children, infants, pets, smoking and events are allowed is set with `PUT …/booking-settings` and `guestControls` (e.g. `{\"guestControls\": {\"allowsPets\": true}}`); sending `pets` & co. here is a `422` that says so.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.
update_airbnb_house_rules_request = Repull::ListingWideRules.new # UpdateAirbnbHouseRulesRequest | 

begin
  # Update Airbnb house rules
  result = api_instance.update_airbnb_house_rules(id, update_airbnb_house_rules_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_house_rules: #{e}"
end
```

#### Using the update_airbnb_house_rules_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbHouseRules200Response>, Integer, Hash)> update_airbnb_house_rules_with_http_info(id, update_airbnb_house_rules_request)

```ruby
begin
  # Update Airbnb house rules
  data, status_code, headers = api_instance.update_airbnb_house_rules_with_http_info(id, update_airbnb_house_rules_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbHouseRules200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_house_rules_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |
| **update_airbnb_house_rules_request** | [**UpdateAirbnbHouseRulesRequest**](UpdateAirbnbHouseRulesRequest.md) |  |  |

### Return type

[**UpdateAirbnbHouseRules200Response**](UpdateAirbnbHouseRules200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_amenities

> <UpdateAirbnbListingAmenities200Response> update_airbnb_listing_amenities(id, update_airbnb_listing_amenities_request)

Update Airbnb amenities

Set amenities on an Airbnb listing. **Write-side** — calls Airbnb upstream.  **Partial by design**: only the amenities you name change, so turning one off is a one-line body and nothing else on the listing moves. Ids are the `id` values `GET /amenities` returns (e.g. `wireless_internet`, `ac`, `kitchen`); case is ignored. Airbnb refuses ids outside its vocabulary — that comes back as `422 airbnb_rejected` carrying Airbnb's own message.  `accessibility_amenities` go to Airbnb's separate accessibility resource, which has **no read side at all** — Airbnb offers no endpoint to fetch them back, and the combined amenities GET 404s on production listings. What you can read back is our own copy: this endpoint updates it on success, and `GET /amenities` returns it under `accessibilityAmenities`. Airbnb may also hold an accessibility claim for review until photo evidence is attached; pass `photo_ids` to supply it.  Our Airbnb copy is updated on success so a read straight after this write returns the new values. The platform-neutral copy behind `GET /v1/listings/{id}?include=amenities` uses a different amenity vocabulary and is refreshed by the next sync, except where an id happens to be identical in both.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
update_airbnb_listing_amenities_request = Repull::UpdateAirbnbListingAmenitiesRequest.new # UpdateAirbnbListingAmenitiesRequest | 

begin
  # Update Airbnb amenities
  result = api_instance.update_airbnb_listing_amenities(id, update_airbnb_listing_amenities_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_amenities: #{e}"
end
```

#### Using the update_airbnb_listing_amenities_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbListingAmenities200Response>, Integer, Hash)> update_airbnb_listing_amenities_with_http_info(id, update_airbnb_listing_amenities_request)

```ruby
begin
  # Update Airbnb amenities
  data, status_code, headers = api_instance.update_airbnb_listing_amenities_with_http_info(id, update_airbnb_listing_amenities_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_amenities_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **update_airbnb_listing_amenities_request** | [**UpdateAirbnbListingAmenitiesRequest**](UpdateAirbnbListingAmenitiesRequest.md) |  |  |

### Return type

[**UpdateAirbnbListingAmenities200Response**](UpdateAirbnbListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_availability

> <AirbnbCalendarWriteResult> update_airbnb_listing_availability(id, airbnb_availability_write_request)

Update Airbnb availability

**Deprecated** — use `PUT /v1/availability/{id} with channels [\"airbnb\"] (type calendar), or PATCH /v1/listings/{id}/calendar-settings (type rules)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#airbnb-availability). It is removed only once no one calls it.  Push availability + restrictions to Airbnb. `type: \"calendar\"` writes per-date restrictions — min/max nights, closed-to-arrival, closed-to-departure, and stop-sell (`availability: \"unavailable\"`) — via a batch of operations that each target either a date range or an explicit date list. `type: \"rules\"` writes listing-level availability rules (default min/max nights, booking lead time, turnover days, seasonal/day-of-week min nights). Restrictions never leak across channels — this endpoint writes only to Airbnb.  `{id}` is the **Repull listing id** (from `GET /v1/properties` or `GET /v1/channels/airbnb/listings`), not the Airbnb listing id — Repull translates it before calling Airbnb.  The body is validated before anything reaches Airbnb: a malformed body is `422 invalid_params` naming the `field`. Calendar operations accept only the documented fields.  **Blocking dates:** Airbnb requires a `busy_subtype` whenever `availability` is `\"unavailable\"`. If an operation leaves it out, Repull sends `busy_subtype: \"BLOCKED_BY_HOST\"`; send `\"OUTSIDE_RESERVATION\"` for dates held by a booking made on another channel.  **Errors:** `403 listing_not_api_connected` — Airbnb was never told to sync this listing (its `syncCategory` is `none`); reconnect the Airbnb account with Full access (the import that follows switches every listing on) or use the `relist` action on `POST /v1/channels/airbnb/listings/{id}`; there is no setting for it in Airbnb. `403 connection_reauth_required` — Airbnb no longer accepts the connection at all (reconnect; retrying won't help). `403 listing_inactive` — the listing is inactive. `404 not_found` — no Airbnb-connected listing with this id in the workspace. `422 airbnb_rejected` — Airbnb refused the change; `message` carries its reason. `422 airbnb_pricing_model_required` — Airbnb has no pricing model set for the listing; set one with `PUT /v1/channels/airbnb/listings/{id}/pricing` `{\"type\":\"model\",\"modelType\":\"STANDARD\"}` and retry. On Full access a `type: \"calendar\"` write sets STANDARD itself when Airbnb reports no model and retries once; the response then carries `pricingModelSet: \"STANDARD\"` and a `warning`. `429 airbnb_rate_limited` — back off. `502 airbnb_error` — Airbnb outage or timeout; retry.  **Nights a reservation holds.** Airbnb receives every operation as sent, but Repull's calendar never opens a night a reservation (from any channel) holds, so the next calendar push from Repull closes that night on Airbnb again. Each such night is listed in `keptClosed` with the reservation, and `warning` is set. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | 
airbnb_availability_write_request = Repull::AirbnbAvailabilityWriteRequest.new({type: 'type_example'}) # AirbnbAvailabilityWriteRequest | 

begin
  # Update Airbnb availability
  result = api_instance.update_airbnb_listing_availability(id, airbnb_availability_write_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_availability: #{e}"
end
```

#### Using the update_airbnb_listing_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbCalendarWriteResult>, Integer, Hash)> update_airbnb_listing_availability_with_http_info(id, airbnb_availability_write_request)

```ruby
begin
  # Update Airbnb availability
  data, status_code, headers = api_instance.update_airbnb_listing_availability_with_http_info(id, airbnb_availability_write_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbCalendarWriteResult>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |
| **airbnb_availability_write_request** | [**AirbnbAvailabilityWriteRequest**](AirbnbAvailabilityWriteRequest.md) |  |  |

### Return type

[**AirbnbCalendarWriteResult**](AirbnbCalendarWriteResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_cancellation

> <UpdateAirbnbListingCancellation200Response> update_airbnb_listing_cancellation(id, update_airbnb_listing_cancellation_request)

Update the Airbnb cancellation policy

Set any of `shortStayPolicy`, `longStayPolicy`, `nonRefundable` (`{ enabled, discountPercent }`, 0–30%). The same write as `PUT …/booking-settings` `{ \"cancellation\": … }`; the answer is the policy Airbnb holds after it.  `shortStayPolicy` takes a short name or Airbnb's id: `flexible`, `moderate`, `limited` (CANCEL_FIRM_14, Airbnb's Limited), `firm` (CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD, Airbnb's Firm), and the deprecated `strict` / `super_strict`. Repull first reads the policies Airbnb lets the listing use: any other is `422 invalid_params` with `valid_values` (the eligible ids) and nothing is written. Non-refundable (CANCEL_TIERED_PRICING_NON_REFUNDABLE) is the `nonRefundable` option, not a `shortStayPolicy`.  On a listing Airbnb has grouped into a property (`airbnbPropertyId`), the whole cancellation setting — both policies and the non-refundable option — is the property's: it is written there and applies to **every room** of it (`appliedTo.property`). Only policies the property is eligible for are accepted — any other is a `422 invalid_params` with `valid_values`, and nothing is written.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.
update_airbnb_listing_cancellation_request = Repull::UpdateAirbnbListingCancellationRequest.new # UpdateAirbnbListingCancellationRequest | 

begin
  # Update the Airbnb cancellation policy
  result = api_instance.update_airbnb_listing_cancellation(id, update_airbnb_listing_cancellation_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_cancellation: #{e}"
end
```

#### Using the update_airbnb_listing_cancellation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbListingCancellation200Response>, Integer, Hash)> update_airbnb_listing_cancellation_with_http_info(id, update_airbnb_listing_cancellation_request)

```ruby
begin
  # Update the Airbnb cancellation policy
  data, status_code, headers = api_instance.update_airbnb_listing_cancellation_with_http_info(id, update_airbnb_listing_cancellation_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbListingCancellation200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_cancellation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |
| **update_airbnb_listing_cancellation_request** | [**UpdateAirbnbListingCancellationRequest**](UpdateAirbnbListingCancellationRequest.md) |  |  |

### Return type

[**UpdateAirbnbListingCancellation200Response**](UpdateAirbnbListingCancellation200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_description

> <AirbnbContentWriteResponse> update_airbnb_listing_description(id, airbnb_description_write_request, opts)

Update an Airbnb description for one locale

Write one locale's copy to the live Airbnb listing.  Airbnb keeps a SEPARATE description per locale (`PUT /v2/listing_descriptions/{listingId}/{locale}`), which is why `locale` is part of the request and not a guess: a listing can carry twelve of them, and writing Italian copy into the English row is how a translation gets lost. Only the fields you send are written; Airbnb keeps the rest. `GET /v1/channels/airbnb/listings/{id}/settings?type=locales` lists the locales already synced for the listing.  `description` is not an accepted field: Airbnb composes the public description from the sections (`summary`, `space`, `access`, …) and ignores a directly-supplied one.  **A 200 does not by itself mean the change was applied.** Airbnb LOCKS a description field from API updates once the host edits it on Airbnb — the write returns 200, reports it as locked, and applies nothing for it. The response reports `blockedFields`: the fields YOU sent that Airbnb dropped. `blockedFields: []` is what a landed write looks like; a non-empty list is still a 200 (the other fields really were written) with a `message` naming what was not and a `fix`. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973. Reporting that as a clean success is the bug behind \"the description does not push to Airbnb\".  This writes to AIRBNB. To write Repull's own canonical copy — the content a later publish distributes — use `PUT /v1/listings/{id}/content` with `locale`.  Send `Idempotency-Key` to make a retry safe.  Returns `403 listing_inactive` when the listing is inactive.  **Grouped listings (Airbnb properties).** When Airbnb has grouped the listing into a property (`airbnbPropertyId` on `GET /v1/channels/airbnb/listings/{id}`), `neighborhood_overview` and `transit` belong to the property: Repull writes them there, so they apply to **every room** of it — the property keeps one copy, not one per `locale` — and writes `name`, `summary`, `space`, `access`, `interaction`, `notes` and `house_rules` to this listing in `locale`. `appliedTo` says which went where.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
airbnb_description_write_request = Repull::AirbnbDescriptionWriteRequest.new({locale: 'it', description: Repull::AirbnbDescriptionWriteRequestDescription.new}) # AirbnbDescriptionWriteRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Update an Airbnb description for one locale
  result = api_instance.update_airbnb_listing_description(id, airbnb_description_write_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_description: #{e}"
end
```

#### Using the update_airbnb_listing_description_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbContentWriteResponse>, Integer, Hash)> update_airbnb_listing_description_with_http_info(id, airbnb_description_write_request, opts)

```ruby
begin
  # Update an Airbnb description for one locale
  data, status_code, headers = api_instance.update_airbnb_listing_description_with_http_info(id, airbnb_description_write_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbContentWriteResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_description_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **airbnb_description_write_request** | [**AirbnbDescriptionWriteRequest**](AirbnbDescriptionWriteRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**AirbnbContentWriteResponse**](AirbnbContentWriteResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_details

> <AirbnbContentWriteResponse> update_airbnb_listing_details(id, airbnb_listing_details_write_request, opts)

Update property type, quiet hours, check-in method, capacity, bedrooms, beds, bathrooms, house manual, directions, Wi-Fi or nickname

Change what kind of property the Airbnb listing is, how many guests it sleeps (`person_capacity`) and its `bedrooms`, `beds` and `bathrooms` (in halves: 1.5), when its quiet hours are, how the guest gets in (`check_in_option.instruction` is the arrival instructions), the house manual, directions to the property, the Wi-Fi network and password, or the listing nickname (`listing_nickname`: the internal name only the host sees in Airbnb, never shown to guests; 1-40 characters). Partial: only the fields you send are written. At least one required; an unknown field is refused by name rather than dropped.  This is the UPDATE path for fields that previously had none. `POST /v1/listings` accepts a `propertyType` when a listing is CREATED and nothing could change it afterwards, so a listing mis-typed at import stayed mis-typed; the check-in method was mirrored and never exposed at all.  **A 200 does not by itself mean the change was applied.** `property_type_category`, `property_type_group`, `check_in_option`, `house_manual`, `directions`, `wifi_network` and `wifi_password` are among the attributes Airbnb locks on some listings: the write returns 200, and Airbnb applies nothing for the locked ones. The response reports `blockedFields` — the fields YOU sent that Airbnb dropped — and `blockedFields: []` is what a landed write looks like. `GET …/details` reports the same list as `lockedFields` so you can check first.  Canonical property type (the value Repull keeps and republishes) is set with `PUT /v1/listings/{id}/content` under `details`; this endpoint writes straight to Airbnb.  Send `Idempotency-Key` to make a retry safe.  Every field Airbnb accepted is also saved to Repull’s copy, as Airbnb reads it back, so `GET …/details` returns it straight away: `listingNickname`, `personCapacity`, `bedrooms`, `beds`, `bathrooms`, `wifiNetwork`, `wifiPassword`, `houseManual` and the property and room type.  **Grouped listings (Airbnb properties).** When Airbnb has grouped the listing into a property (`airbnbPropertyId`), `house_manual` and `directions` belong to the property: Repull writes them there, so they apply to **every room** of it, and the other fields to this listing. `appliedTo` says which went where.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
airbnb_listing_details_write_request = Repull::AirbnbListingDetailsWriteRequest.new # AirbnbListingDetailsWriteRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Update property type, quiet hours, check-in method, capacity, bedrooms, beds, bathrooms, house manual, directions, Wi-Fi or nickname
  result = api_instance.update_airbnb_listing_details(id, airbnb_listing_details_write_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_details: #{e}"
end
```

#### Using the update_airbnb_listing_details_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbContentWriteResponse>, Integer, Hash)> update_airbnb_listing_details_with_http_info(id, airbnb_listing_details_write_request, opts)

```ruby
begin
  # Update property type, quiet hours, check-in method, capacity, bedrooms, beds, bathrooms, house manual, directions, Wi-Fi or nickname
  data, status_code, headers = api_instance.update_airbnb_listing_details_with_http_info(id, airbnb_listing_details_write_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbContentWriteResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_details_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **airbnb_listing_details_write_request** | [**AirbnbListingDetailsWriteRequest**](AirbnbListingDetailsWriteRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**AirbnbContentWriteResponse**](AirbnbContentWriteResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_fees

> <UpdateAirbnbListingFees200Response> update_airbnb_listing_fees(id, update_airbnb_listing_fees_request)

Update Airbnb fees

Set Airbnb fees by type: each fee you send replaces that type, the others are kept. The same write as `PUT …/pricing` `{ \"type\": \"fees\", \"fees\": […] }`; `amount: null` removes a fee. `fee_type` is Airbnb's (`PASS_THROUGH_CLEANING_FEE`, `PASS_THROUGH_PET_FEE`, `PASS_THROUGH_SHORT_TERM_CLEANING_FEE`, …).  The body uses Airbnb's snake_case names (`fee_type`, `amount_type`, `charge_type`, `charge_period`); the read returns the same fields camelCased. **Units:** Airbnb's units, unchanged by Repull: with `amountType` / `amount_type` `flat` the amount is in **micro-units of the listing currency** (amount × 1,000,000, so `180000000` is 180.00 in `listingCurrency`); with `percent` it is a whole percent (`10` = 10%). A 90.00 cleaning fee is `{ \"fee_type\": \"PASS_THROUGH_CLEANING_FEE\", \"amount\": 90000000, \"amount_type\": \"flat\" }`.  Returns `404` when the listing has no Airbnb connection in this workspace, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.
update_airbnb_listing_fees_request = Repull::UpdateAirbnbListingFeesRequest.new({fees: [Repull::UpdateAirbnbListingFeesRequestFeesInner.new({fee_type: 'PASS_THROUGH_CLEANING_FEE', amount: 90000000})]}) # UpdateAirbnbListingFeesRequest | 

begin
  # Update Airbnb fees
  result = api_instance.update_airbnb_listing_fees(id, update_airbnb_listing_fees_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_fees: #{e}"
end
```

#### Using the update_airbnb_listing_fees_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbListingFees200Response>, Integer, Hash)> update_airbnb_listing_fees_with_http_info(id, update_airbnb_listing_fees_request)

```ruby
begin
  # Update Airbnb fees
  data, status_code, headers = api_instance.update_airbnb_listing_fees_with_http_info(id, update_airbnb_listing_fees_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbListingFees200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_fees_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |
| **update_airbnb_listing_fees_request** | [**UpdateAirbnbListingFeesRequest**](UpdateAirbnbListingFeesRequest.md) |  |  |

### Return type

[**UpdateAirbnbListingFees200Response**](UpdateAirbnbListingFees200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_permits

> <UpdateAirbnbListingPermits200Response> update_airbnb_listing_permits(id, airbnb_permits_write_request, opts)

Answer Airbnb permit questions

Answer the regulatory permit questions for a listing — the licence or registration number a city requires to keep the listing up.  Read the questions first with `GET …/permits?source=live`. For each permit, pick one of its `flows[]` and send its `slug` as `flow_slug`; key every answer by the question's `answer_key`, and let the question's `type` decide the value field — `<type>_value`: `text_value`, `attestation_value`, `radio_value`, `dropdown_value`, `email_value`, `future_date_value`, `file_upload_value`, and so on. Answers are forwarded verbatim — nothing is defaulted or inferred, because a wrong licence number can take a listing down in a regulated city.  Send `Idempotency-Key`: a timeout here leaves you unable to tell \"never arrived\" from \"arrived, response lost\", and this is a compliance filing.  Airbnb refusing the answers (an unknown `answer_key`, a malformed licence number) is `422 airbnb_rejected` carrying Airbnb's own reason. An expired or revoked Airbnb connection is `403 connection_reauth_required`.  **Changing and removing answers.** Airbnb has no call that deletes or withdraws a submitted registration, so neither does Repull, and at least one permit is required. To change an answer Airbnb marks `answer_editable`, submit the flow again with the new answers — the latest submission replaces the previous one. When a submission fails with status `failed_recoverable`, fix it and submit again; `failed` cannot be resubmitted. Hosts can also manage this at airbnb.com/verify-listing/{listing_id}.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
airbnb_permits_write_request = Repull::AirbnbPermitsWriteRequest.new({permits: [Repull::AirbnbPermitsWriteRequestPermitsInner.new({regulatory_body: 'regulatory_body_example', regulation_type: 'regulation_type_example', flow_slug: 'flow_slug_example', answers: { key: { key: 3.56}}})]}) # AirbnbPermitsWriteRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Answer Airbnb permit questions
  result = api_instance.update_airbnb_listing_permits(id, airbnb_permits_write_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_permits: #{e}"
end
```

#### Using the update_airbnb_listing_permits_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbListingPermits200Response>, Integer, Hash)> update_airbnb_listing_permits_with_http_info(id, airbnb_permits_write_request, opts)

```ruby
begin
  # Answer Airbnb permit questions
  data, status_code, headers = api_instance.update_airbnb_listing_permits_with_http_info(id, airbnb_permits_write_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbListingPermits200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_permits_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **airbnb_permits_write_request** | [**AirbnbPermitsWriteRequest**](AirbnbPermitsWriteRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**UpdateAirbnbListingPermits200Response**](UpdateAirbnbListingPermits200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_photo

> <UpdateAirbnbListingPhoto200Response> update_airbnb_listing_photo(id, update_airbnb_listing_photo_request)

Update an Airbnb photo

Change one photo's caption, its position in the tour, the room it is filed under, or its metadata. **Write-side** — calls Airbnb upstream.  Airbnb's photo endpoints are keyed by photo id alone, so the photo is proven to belong to the listing named in the path before anything is sent; a photo from another listing returns `404`, the same answer a photo that does not exist gets.  On success both stored copies are updated — the Airbnb mirror `GET /photos` serves AND the canonical photo tour behind `GET /v1/listings/{id}` — so a read straight after this write returns the new value instead of waiting for the next sync. `stored` says whether that succeeded; `false` means Airbnb accepted the change but our copy will only catch up at the next sync.  To move several photos at once use `PUT /photos/order`: it is one call instead of N, it validates the whole order before writing anything, and it reports exactly what landed if Airbnb refuses part-way.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
update_airbnb_listing_photo_request = Repull::UpdateAirbnbListingPhotoRequest.new({photo_id: 'photo_id_example'}) # UpdateAirbnbListingPhotoRequest | 

begin
  # Update an Airbnb photo
  result = api_instance.update_airbnb_listing_photo(id, update_airbnb_listing_photo_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_photo: #{e}"
end
```

#### Using the update_airbnb_listing_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbListingPhoto200Response>, Integer, Hash)> update_airbnb_listing_photo_with_http_info(id, update_airbnb_listing_photo_request)

```ruby
begin
  # Update an Airbnb photo
  data, status_code, headers = api_instance.update_airbnb_listing_photo_with_http_info(id, update_airbnb_listing_photo_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbListingPhoto200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **update_airbnb_listing_photo_request** | [**UpdateAirbnbListingPhotoRequest**](UpdateAirbnbListingPhotoRequest.md) |  |  |

### Return type

[**UpdateAirbnbListingPhoto200Response**](UpdateAirbnbListingPhoto200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_pricing

> <AirbnbCalendarWriteResult> update_airbnb_listing_pricing(id, airbnb_pricing_write_request)

Update Airbnb pricing

Push pricing changes to Airbnb. The `type` discriminator selects the sub-resource (model, standard settings, LOS, rate-plan, fees, currency, rule, or per-date `calendar`). `type: \"calendar\"` carries the full per-date restriction set — nightly price, min/max nights, closed-to-arrival, closed-to-departure, and stop-sell (`availability: \"unavailable\"`).   **`type: \"standard\"` changes only the fields you send.** `{\"type\":\"standard\",\"settings\":{\"guests_included\":2,\"price_per_extra_person\":10}}` sets those two and leaves every other setting as Airbnb holds it; there is no need to GET first. Airbnb's snake_case names and the camelCase names GET returns are both accepted, read-only fields (`host_fee_percent`, `guest_fee_percent`, `airbnb_collected_taxes`, ids, timestamps) are dropped, and a field equal to what GET returns is not re-sent. Lists inside it are sent whole: `default_pricing_rules` (early-bird `BOOKED_BEYOND_AT_LEAST_X_DAYS`, last-minute `BOOKED_WITHIN_AT_MOST_X_DAYS`, length of stay `STAYED_AT_LEAST_X_DAYS` with `threshold_one` 7 for weekly and 28 for monthly) and `pass_through_taxes` are what Airbnb keeps, so to change or delete one rule send the list with it changed or left out, and `[]` removes them all. The answer is Airbnb's, `{}` with 200 (`{\"updated\":false,\"unchanged\":true}` when nothing differed and nothing was sent); to see what Airbnb kept, `POST /v1/listings/{id}/pull/airbnb` and GET again. `type: \"fees\"` with `fees` merges by fee type (see the `fees` field); `type: \"rate-plan\"` replaces the whole rate-plan settings object.  **`type: \"calendar\"` is deprecated** — use `PUT /v1/availability/{id}` with `channels: [\"airbnb\"]` and `operations[]` (each with its own dates and values), which this type is now an alias of: same write, same answer. `availability: \"default\"` is still taken: the night is opened and the push applies the listing's own rules (booking window, advance notice). The settings types (`model`, `standard`, `los`, `rate-plan`, `fees`, `currency`, `rule`) are not deprecated.  `{id}` is the **Repull listing id** (from `GET /v1/properties` or `GET /v1/channels/airbnb/listings`), not the Airbnb listing id — Repull translates it before calling Airbnb.  The body is validated before anything reaches Airbnb: a malformed body is `422 invalid_params` naming the `field`. Calendar operations accept only the documented fields.  **Blocking dates:** Airbnb requires a `busy_subtype` whenever `availability` is `\"unavailable\"`. If an operation leaves it out, Repull sends `busy_subtype: \"BLOCKED_BY_HOST\"`; send `\"OUTSIDE_RESERVATION\"` for dates held by a booking made on another channel.  **Errors:** `403 listing_not_api_connected` — Airbnb was never told to sync this listing (its `syncCategory` is `none`); reconnect the Airbnb account with Full access (the import that follows switches every listing on) or use the `relist` action on `POST /v1/channels/airbnb/listings/{id}`; there is no setting for it in Airbnb. `403 connection_reauth_required` — Airbnb no longer accepts the connection at all (reconnect; retrying won't help). `403 listing_inactive` — the listing is inactive. `404 not_found` — no Airbnb-connected listing with this id in the workspace. `422 airbnb_rejected` — Airbnb refused the change; `message` carries its reason. `422 airbnb_pricing_model_required` — Airbnb has no pricing model set for the listing; set one with `PUT /v1/channels/airbnb/listings/{id}/pricing` `{\"type\":\"model\",\"modelType\":\"STANDARD\"}` and retry. On Full access a `type: \"calendar\"` write sets STANDARD itself when Airbnb reports no model and retries once; the response then carries `pricingModelSet: \"STANDARD\"` and a `warning`. `429 airbnb_rate_limited` — back off. `502 airbnb_error` — Airbnb outage or timeout; retry.  **Nights a reservation holds** (from any channel) are never opened, on Airbnb or in Repull's calendar: the rest of the operation (price, stay rules) is applied. Each such night is listed in `keptClosed` with the reservation, and `warning` is set. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | 
airbnb_pricing_write_request = Repull::AirbnbPricingWriteRequest.new({type: 'type_example'}) # AirbnbPricingWriteRequest | 

begin
  # Update Airbnb pricing
  result = api_instance.update_airbnb_listing_pricing(id, airbnb_pricing_write_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_pricing: #{e}"
end
```

#### Using the update_airbnb_listing_pricing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbCalendarWriteResult>, Integer, Hash)> update_airbnb_listing_pricing_with_http_info(id, airbnb_pricing_write_request)

```ruby
begin
  # Update Airbnb pricing
  data, status_code, headers = api_instance.update_airbnb_listing_pricing_with_http_info(id, airbnb_pricing_write_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbCalendarWriteResult>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_pricing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |
| **airbnb_pricing_write_request** | [**AirbnbPricingWriteRequest**](AirbnbPricingWriteRequest.md) |  |  |

### Return type

[**AirbnbCalendarWriteResult**](AirbnbCalendarWriteResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_room

> <UpdateAirbnbListingRoom200Response> update_airbnb_listing_room(id, room_id, update_airbnb_listing_room_request)

Update an Airbnb room

Change a room's type, number, privacy or sleeping arrangement. **Write-side** — calls Airbnb upstream. Pass the Airbnb-side room id as `?roomId=` and send only the fields you want to change.  `beds` REPLACES the room's whole arrangement — that is Airbnb's semantics for the field — so send every bed the room has, not just the changed one.  Airbnb's room endpoints are keyed by room id alone, so the room is proven to belong to the listing named in the path before anything is sent; a room from another listing returns `404`, the same answer a room that does not exist gets.  On success both stored copies are rebuilt to match, so a read straight after this write returns the new arrangement. `stored` says whether that succeeded.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
room_id = 'room_id_example' # String | Airbnb-side room id to update.
update_airbnb_listing_room_request = Repull::UpdateAirbnbListingRoomRequest.new # UpdateAirbnbListingRoomRequest | 

begin
  # Update an Airbnb room
  result = api_instance.update_airbnb_listing_room(id, room_id, update_airbnb_listing_room_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_room: #{e}"
end
```

#### Using the update_airbnb_listing_room_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbListingRoom200Response>, Integer, Hash)> update_airbnb_listing_room_with_http_info(id, room_id, update_airbnb_listing_room_request)

```ruby
begin
  # Update an Airbnb room
  data, status_code, headers = api_instance.update_airbnb_listing_room_with_http_info(id, room_id, update_airbnb_listing_room_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbListingRoom200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_room_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **room_id** | **String** | Airbnb-side room id to update. |  |
| **update_airbnb_listing_room_request** | [**UpdateAirbnbListingRoomRequest**](UpdateAirbnbListingRoomRequest.md) |  |  |

### Return type

[**UpdateAirbnbListingRoom200Response**](UpdateAirbnbListingRoom200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_safety_disclosures

> <UpdateAirbnbListingSafetyDisclosures200Response> update_airbnb_listing_safety_disclosures(id, airbnb_safety_disclosures_write_request, opts)

Update guest-safety disclosures

Declare or retract the guest-safety disclosures on the live Airbnb listing.  **This is a MERGE, not a replacement.** Airbnb keeps one value per disclosure type: a type you leave out keeps the value it has, and to retract one you send it with `value: false`. A full replacement would let a partial request silently un-declare a security camera — a guest-safety statement, not a preference.  Only the disclosures are sent upstream. The same Airbnb endpoint carries the cancellation policy and instant-book settings, and this endpoint never touches them.  Send `Idempotency-Key` to make a retry safe.  Airbnb refusing the change is `422 airbnb_rejected` with Airbnb's own reason; an expired or revoked connection is `403 connection_reauth_required`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string).
airbnb_safety_disclosures_write_request = Repull::AirbnbSafetyDisclosuresWriteRequest.new({disclosures: [Repull::AirbnbSafetyDisclosure.new({type: 'type_example', value: false})]}) # AirbnbSafetyDisclosuresWriteRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Update guest-safety disclosures
  result = api_instance.update_airbnb_listing_safety_disclosures(id, airbnb_safety_disclosures_write_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_safety_disclosures: #{e}"
end
```

#### Using the update_airbnb_listing_safety_disclosures_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbListingSafetyDisclosures200Response>, Integer, Hash)> update_airbnb_listing_safety_disclosures_with_http_info(id, airbnb_safety_disclosures_write_request, opts)

```ruby
begin
  # Update guest-safety disclosures
  data, status_code, headers = api_instance.update_airbnb_listing_safety_disclosures_with_http_info(id, airbnb_safety_disclosures_write_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbListingSafetyDisclosures200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_safety_disclosures_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **airbnb_safety_disclosures_write_request** | [**AirbnbSafetyDisclosuresWriteRequest**](AirbnbSafetyDisclosuresWriteRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**UpdateAirbnbListingSafetyDisclosures200Response**](UpdateAirbnbListingSafetyDisclosures200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_listing_seamless_entry

> <AirbnbSeamlessEntryResponse> update_airbnb_listing_seamless_entry(id, airbnb_seamless_entry_update_request)

Turn Airbnb Seamless Entry on or off, or set the backup instruction

Change Airbnb Seamless Entry for one listing. Send at least one of:  - `enabled`: `true` sends the lock setup and the backup entry instruction to Airbnb and reads it back (`status: synced`); `false` removes it on Airbnb (`status: disabled`). - `backupEntryInstruction`: how the guest gets in when the smart lock does not work. Airbnb requires one before Seamless Entry can be turned on. When Seamless Entry is on, the new instruction is sent to Airbnb right after.  When both are sent, the backup instruction is saved first. Answers the listing's Seamless Entry state, as `GET` does.  **Airbnb must enable it first.** Airbnb enables Seamless Entry per partner app and per host. Until it has, every change answers `409 seamless_entry_not_enabled` and `status` stays `not_enabled` or `disabled` — nothing is sent to Airbnb.  Errors: `404 seamless_entry_no_airbnb_link` (the listing is not connected to Airbnb), `409 seamless_entry_not_enabled` (Airbnb has not enabled Seamless Entry for this partner app and host yet), `409 seamless_entry_read_only_connection` (the Airbnb account is connected read-only), `422 seamless_entry_no_lock` (no smart lock is connected to the listing), `422 seamless_entry_backup_instruction_missing` (no backup entry instruction), `502 seamless_entry_airbnb_failed` (Airbnb did not accept the change; retry).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  Guide: https://repull.dev/docs/channels/airbnb-seamless-entry

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 56 # Integer | Listing ID
airbnb_seamless_entry_update_request = Repull::AirbnbSeamlessEntryUpdateRequest.new # AirbnbSeamlessEntryUpdateRequest | 

begin
  # Turn Airbnb Seamless Entry on or off, or set the backup instruction
  result = api_instance.update_airbnb_listing_seamless_entry(id, airbnb_seamless_entry_update_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_seamless_entry: #{e}"
end
```

#### Using the update_airbnb_listing_seamless_entry_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AirbnbSeamlessEntryResponse>, Integer, Hash)> update_airbnb_listing_seamless_entry_with_http_info(id, airbnb_seamless_entry_update_request)

```ruby
begin
  # Turn Airbnb Seamless Entry on or off, or set the backup instruction
  data, status_code, headers = api_instance.update_airbnb_listing_seamless_entry_with_http_info(id, airbnb_seamless_entry_update_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AirbnbSeamlessEntryResponse>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_listing_seamless_entry_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |
| **airbnb_seamless_entry_update_request** | [**AirbnbSeamlessEntryUpdateRequest**](AirbnbSeamlessEntryUpdateRequest.md) |  |  |

### Return type

[**AirbnbSeamlessEntryResponse**](AirbnbSeamlessEntryResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_message

> update_airbnb_message(thread_id, message_id, update_airbnb_message_request)

Edit / react to / mark an Airbnb message

Act on a single message in an Airbnb thread. **Write-side** — calls Airbnb upstream. The `action` discriminator selects the operation:  - `edit` — replace message text (requires `message`). - `unsend` — retract the message. - `read` — mark the message as read on Airbnb, as the host. Airbnb accepts it (it has been used in production); whether and when the guest sees it as read is up to Airbnb and is not confirmed yet. Your side's read state on each guest message is `hostReadAt` on `GET /v1/conversations/{id}/messages`. - `react` — add a reaction (requires `reaction`, e.g. `\"👍\"`). Airbnb decides which reactions it accepts: a refusal is `422 reaction_not_supported` naming the field, with Airbnb's reason. Removing a reaction is not available yet.  Reactions and read receipts from the guest's side arrive on each message (`reactions`, `readAt`) and as the `reservation.message.reaction` and `reservation.message.read` webhooks.  Requires a connected Airbnb host, else `404 no_connection`.  Returns `403 listing_inactive` when the listing this resolves to is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
thread_id = 'thread_id_example' # String | Airbnb thread id.
message_id = 'message_id_example' # String | Airbnb message id within the thread.
update_airbnb_message_request = Repull::UpdateAirbnbMessageRequest.new({action: 'edit'}) # UpdateAirbnbMessageRequest | 

begin
  # Edit / react to / mark an Airbnb message
  api_instance.update_airbnb_message(thread_id, message_id, update_airbnb_message_request)
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_message: #{e}"
end
```

#### Using the update_airbnb_message_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> update_airbnb_message_with_http_info(thread_id, message_id, update_airbnb_message_request)

```ruby
begin
  # Edit / react to / mark an Airbnb message
  data, status_code, headers = api_instance.update_airbnb_message_with_http_info(thread_id, message_id, update_airbnb_message_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_message_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **thread_id** | **String** | Airbnb thread id. |  |
| **message_id** | **String** | Airbnb message id within the thread. |  |
| **update_airbnb_message_request** | [**UpdateAirbnbMessageRequest**](UpdateAirbnbMessageRequest.md) |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_property

> <UpdateAirbnbProperty200Response> update_airbnb_property(id, update_airbnb_property_request)

Update an Airbnb multi-unit property

Partial update: only the fields you send change, and every room of the property takes the change. Fields: `name`, `checkIn`, `checkOut`, `instantBook`, `cancellation` (the same shapes as `PUT /v1/channels/airbnb/listings/{id}/booking-settings`), `houseRules`, `location`, `descriptions` and `spaces` (the whole list as it should be). The response carries `appliedTo.property` and the property read back.  A cancellation policy the property may not use is `422 invalid_params` with `valid_values` (see `attributes.cancellation.eligibleShortStayPolicies`); nothing is written.  **Room amenities are refused** (`422 room_amenity_on_property`): Airbnb stores amenities sent to a property as the building's. Set a room's amenities on the listing.  **Instant Book:** a property with rooms connected through an API can stay on Instant Book even when you turn it off, unless the connection is allowed Request to Book by Airbnb. Repull reads it back and adds `instant_book_required_for_api_rooms` to `warnings` when Airbnb kept it on.  Needs a Full access Airbnb connection.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = '1516536547027629608' # String | The Airbnb property id (`propertyId` from `create-property`), or the hotel id `airbnb:<propertyId>` from `GET /v1/hotels`.
update_airbnb_property_request = Repull::UpdateAirbnbPropertyRequest.new # UpdateAirbnbPropertyRequest | 

begin
  # Update an Airbnb multi-unit property
  result = api_instance.update_airbnb_property(id, update_airbnb_property_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_property: #{e}"
end
```

#### Using the update_airbnb_property_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAirbnbProperty200Response>, Integer, Hash)> update_airbnb_property_with_http_info(id, update_airbnb_property_request)

```ruby
begin
  # Update an Airbnb multi-unit property
  data, status_code, headers = api_instance.update_airbnb_property_with_http_info(id, update_airbnb_property_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAirbnbProperty200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_property_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The Airbnb property id (&#x60;propertyId&#x60; from &#x60;create-property&#x60;), or the hotel id &#x60;airbnb:&lt;propertyId&gt;&#x60; from &#x60;GET /v1/hotels&#x60;. |  |
| **update_airbnb_property_request** | [**UpdateAirbnbPropertyRequest**](UpdateAirbnbPropertyRequest.md) |  |  |

### Return type

[**UpdateAirbnbProperty200Response**](UpdateAirbnbProperty200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_airbnb_property_photo

> <AddAirbnbPropertyPhotos201Response> update_airbnb_property_photo(id, update_airbnb_property_photo_request)

Update an Airbnb property photo

The photos of the PROPERTY (the building, its shared spaces) — not of a room. Room photos stay on each listing (`/v1/channels/airbnb/listings/{id}/photos`), and a room needs its own photos even when the property has a full set.  Change one photo's `caption`, `collection` or `position` (1 = first; position 1 of `overview` is the cover). Returns every photo afterwards. Needs Full access.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = '1516536547027629608' # String | The Airbnb property id, or `airbnb:<propertyId>`.
update_airbnb_property_photo_request = Repull::UpdateAirbnbPropertyPhotoRequest.new({photo_id: 'photo_id_example'}) # UpdateAirbnbPropertyPhotoRequest | 

begin
  # Update an Airbnb property photo
  result = api_instance.update_airbnb_property_photo(id, update_airbnb_property_photo_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_property_photo: #{e}"
end
```

#### Using the update_airbnb_property_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AddAirbnbPropertyPhotos201Response>, Integer, Hash)> update_airbnb_property_photo_with_http_info(id, update_airbnb_property_photo_request)

```ruby
begin
  # Update an Airbnb property photo
  data, status_code, headers = api_instance.update_airbnb_property_photo_with_http_info(id, update_airbnb_property_photo_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AddAirbnbPropertyPhotos201Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->update_airbnb_property_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The Airbnb property id, or &#x60;airbnb:&lt;propertyId&gt;&#x60;. |  |
| **update_airbnb_property_photo_request** | [**UpdateAirbnbPropertyPhotoRequest**](UpdateAirbnbPropertyPhotoRequest.md) |  |  |

### Return type

[**AddAirbnbPropertyPhotos201Response**](AddAirbnbPropertyPhotos201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## upload_airbnb_listing_contract

> <UploadAirbnbListingContract202Response> upload_airbnb_listing_contract(id, locale, upload_airbnb_listing_contract_request)

Upload Airbnb listing contract file

Upload the rental agreement for one language. Repull downloads the PDF from `fileUrl` (public `https://`, 10 MB max, PDF only — read from the file itself), uploads it to Airbnb and answers `202` with `state: \"in_review\"`: Airbnb checks every file (about a minute) before guests see it. Repull follows the check and sends `listing.contract.status_changed` with `active`, `failed` or `check_timed_out`.  - **The listing's first file needs `reasons`.** Without them the request is refused before anything is sent to Airbnb. - **Another language** adds a file; reasons are optional (when sent, they replace the contract's reasons). - **The same language again** replaces the file: the current one stays live until the new one passes the check (`replacesActiveFile: true`). - The file must be a blank template: no guest names or other personal information.  Needs Full access. Send an `Idempotency-Key` to retry safely.  Guide: https://repull.dev/docs/channels/airbnb/contracts.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | Repull listing id (numeric string), not the Airbnb listing id.
locale = 'en' # String | The language of the file: `en`, `fr`, `de`, `pt-BR`… One file per language; guests see the one in their language.
upload_airbnb_listing_contract_request = Repull::UploadAirbnbListingContractRequest.new({file_url: 'https://example.com/agreement.pdf'}) # UploadAirbnbListingContractRequest | 

begin
  # Upload Airbnb listing contract file
  result = api_instance.upload_airbnb_listing_contract(id, locale, upload_airbnb_listing_contract_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->upload_airbnb_listing_contract: #{e}"
end
```

#### Using the upload_airbnb_listing_contract_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UploadAirbnbListingContract202Response>, Integer, Hash)> upload_airbnb_listing_contract_with_http_info(id, locale, upload_airbnb_listing_contract_request)

```ruby
begin
  # Upload Airbnb listing contract file
  data, status_code, headers = api_instance.upload_airbnb_listing_contract_with_http_info(id, locale, upload_airbnb_listing_contract_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UploadAirbnbListingContract202Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->upload_airbnb_listing_contract_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string), not the Airbnb listing id. |  |
| **locale** | **String** | The language of the file: &#x60;en&#x60;, &#x60;fr&#x60;, &#x60;de&#x60;, &#x60;pt-BR&#x60;… One file per language; guests see the one in their language. |  |
| **upload_airbnb_listing_contract_request** | [**UploadAirbnbListingContractRequest**](UploadAirbnbListingContractRequest.md) |  |  |

### Return type

[**UploadAirbnbListingContract202Response**](UploadAirbnbListingContract202Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## upload_airbnb_listing_photos

> <Array<UploadAirbnbListingPhotos201ResponseInner>> upload_airbnb_listing_photos(id, upload_airbnb_listing_photos_request)

Upload photos to Airbnb

Upload one or more photos to an Airbnb listing.  `image` is base64 image DATA, not a url — a `data:image/jpeg;base64,…` prefix is accepted and stripped, and the decoded image must be under 25 MB. (This operation previously documented public image urls that Airbnb would fetch. It never did: a url arrived at Airbnb as a ~60-byte image.)  The answer is `201` with one entry per uploaded photo, in the order sent, each carrying the new photo's `id` — the `photo_id` that `PATCH /photos`, `PUT /photos/order`, `PUT /photos/cover` and `DELETE /photos` take, and the `photoAirbnbId` that `GET /photos` shows. `room_id` (`roomId` from `GET /rooms`) files the photo under that room on upload; the answer shows it as `roomId`. `existing: true` means Airbnb already had this exact image on the listing, so no copy was made and `id` is that photo's. When a requested `sort_order` could not be set, the photo is still uploaded and its entry carries `sortOrderError` with Airbnb's reason. The uploaded photos appear in `GET /photos` after the next sync; caption, order and room can be changed straight away with `PATCH /photos`, `PUT /photos/order` and `PUT /photos/cover` using the returned `id`.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
id = 'id_example' # String | 
upload_airbnb_listing_photos_request = Repull::UploadAirbnbListingPhotosRequest.new({photos: [Repull::UploadAirbnbListingPhotosRequestPhotosInner.new({image: 'image_example'})]}) # UploadAirbnbListingPhotosRequest | 

begin
  # Upload photos to Airbnb
  result = api_instance.upload_airbnb_listing_photos(id, upload_airbnb_listing_photos_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->upload_airbnb_listing_photos: #{e}"
end
```

#### Using the upload_airbnb_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<Array<UploadAirbnbListingPhotos201ResponseInner>>, Integer, Hash)> upload_airbnb_listing_photos_with_http_info(id, upload_airbnb_listing_photos_request)

```ruby
begin
  # Upload photos to Airbnb
  data, status_code, headers = api_instance.upload_airbnb_listing_photos_with_http_info(id, upload_airbnb_listing_photos_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <Array<UploadAirbnbListingPhotos201ResponseInner>>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->upload_airbnb_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |
| **upload_airbnb_listing_photos_request** | [**UploadAirbnbListingPhotosRequest**](UploadAirbnbListingPhotosRequest.md) |  |  |

### Return type

[**Array&lt;UploadAirbnbListingPhotos201ResponseInner&gt;**](UploadAirbnbListingPhotos201ResponseInner.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## withdraw_airbnb_offer

> <GetAirbnbOffer200Response> withdraw_airbnb_offer(offer_id)

Withdraw Airbnb special offer

Withdraw a special offer the guest has not booked. **Write-side** — calls Airbnb upstream. Pass the Airbnb offer id as `?offerId=`. The Repull-id equivalent is `DELETE /v1/conversations/{id}/special-offers/{offerId}`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AirbnbApi.new
offer_id = 'offer_id_example' # String | Airbnb special-offer id (the `id` Airbnb returned when the offer was created).

begin
  # Withdraw Airbnb special offer
  result = api_instance.withdraw_airbnb_offer(offer_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->withdraw_airbnb_offer: #{e}"
end
```

#### Using the withdraw_airbnb_offer_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAirbnbOffer200Response>, Integer, Hash)> withdraw_airbnb_offer_with_http_info(offer_id)

```ruby
begin
  # Withdraw Airbnb special offer
  data, status_code, headers = api_instance.withdraw_airbnb_offer_with_http_info(offer_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAirbnbOffer200Response>
rescue Repull::ApiError => e
  puts "Error when calling AirbnbApi->withdraw_airbnb_offer_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **offer_id** | **String** | Airbnb special-offer id (the &#x60;id&#x60; Airbnb returned when the offer was created). |  |

### Return type

[**GetAirbnbOffer200Response**](GetAirbnbOffer200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json

