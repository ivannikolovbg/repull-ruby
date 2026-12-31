# Repull::ConnectApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**booking_connect_callback**](ConnectApi.md#booking_connect_callback) | **POST** /v1/connect/booking/callback | Booking.com connectivity callback |
| [**create_connect_session**](ConnectApi.md#create_connect_session) | **POST** /v1/connect | Create a multi-channel Connect picker session |
| [**create_connection**](ConnectApi.md#create_connection) | **POST** /v1/connect/{provider} | Connect to PMS/OTA provider |
| [**create_price_labs_key**](ConnectApi.md#create_price_labs_key) | **POST** /v1/connect/pricelabs/key | Create a PriceLabs key (headless) |
| [**delete_connection**](ConnectApi.md#delete_connection) | **DELETE** /v1/connect/{provider} | Disconnect provider |
| [**get_booking_extranet_login_config**](ConnectApi.md#get_booking_extranet_login_config) | **GET** /v1/connect/booking-extranet-login/session | Booking.com direct-login config |
| [**get_booking_extranet_login_status**](ConnectApi.md#get_booking_extranet_login_status) | **GET** /v1/connect/booking-extranet-login/status | Booking.com direct-login status |
| [**get_connect_status**](ConnectApi.md#get_connect_status) | **GET** /v1/connect/{provider} | Get connection status |
| [**get_connect_write_policy**](ConnectApi.md#get_connect_write_policy) | **GET** /v1/connect/{provider}/write-policy | Get what the app may change in a PMS |
| [**get_expedia_login_status**](ConnectApi.md#get_expedia_login_status) | **GET** /v1/connect/expedia-login/status | Expedia sign-in status |
| [**get_price_labs_session_status**](ConnectApi.md#get_price_labs_session_status) | **GET** /v1/connect/pricelabs/session | PriceLabs session status |
| [**get_vrbo_connect_import**](ConnectApi.md#get_vrbo_connect_import) | **GET** /v1/connect/vrbo-login/session | Import progress of the session&#39;s Vrbo account |
| [**invite_booking_extranet_user**](ConnectApi.md#invite_booking_extranet_user) | **POST** /v1/connect/booking-extranet-login/invite | Connect Booking.com by inviting a user |
| [**list_connect_booking_rooms**](ConnectApi.md#list_connect_booking_rooms) | **GET** /v1/connect/booking/rooms | List Booking.com rooms imported for a Connect session |
| [**list_connect_providers**](ConnectApi.md#list_connect_providers) | **GET** /v1/connect/providers | List Connect channels |
| [**list_connections**](ConnectApi.md#list_connections) | **GET** /v1/connect | List PMS/OTA connections |
| [**list_tiket_connect_rooms**](ConnectApi.md#list_tiket_connect_rooms) | **GET** /v1/connect/tiket/rooms | List the room types of the tiket.com property in a Connect session |
| [**map_connect_booking_rooms**](ConnectApi.md#map_connect_booking_rooms) | **POST** /v1/connect/booking/map-rooms | Submit room→listing mappings for a Booking.com Connect session |
| [**map_tiket_connect_rooms**](ConnectApi.md#map_tiket_connect_rooms) | **POST** /v1/connect/tiket/map-rooms | Map tiket.com room types to listings in a Connect session |
| [**recheck_booking_extranet_login**](ConnectApi.md#recheck_booking_extranet_login) | **POST** /v1/connect/booking-extranet-login/recheck | Re-check Booking.com direct-login permissions |
| [**rental_ready_connect_callback**](ConnectApi.md#rental_ready_connect_callback) | **GET** /v1/connect/rentalready/callback | RentalReady OAuth callback |
| [**resume_connect**](ConnectApi.md#resume_connect) | **GET** /v1/connect/resume | Open a connection&#39;s fix link |
| [**search_connect_session_listing_options**](ConnectApi.md#search_connect_session_listing_options) | **GET** /v1/connect/sessions/{sessionId}/listing-options | Search listings for a Connect mapping picker |
| [**select_connect_provider**](ConnectApi.md#select_connect_provider) | **POST** /v1/connect/sessions/{sessionId}/select-provider | Bind a picker session to a provider |
| [**start_booking_extranet_login**](ConnectApi.md#start_booking_extranet_login) | **POST** /v1/connect/booking-extranet-login/session | Sign in with a Booking.com Extranet user |
| [**start_expedia_login**](ConnectApi.md#start_expedia_login) | **POST** /v1/connect/expedia-login/session | Sign in with an Expedia Partner Central login |
| [**submit_beds24_credentials**](ConnectApi.md#submit_beds24_credentials) | **POST** /v1/connect/beds24/credentials | Submit Beds24 credentials for a Connect session |
| [**submit_bookingsync_credentials**](ConnectApi.md#submit_bookingsync_credentials) | **POST** /v1/connect/bookingsync/credentials | Submit BookingSync credentials for a Connect session |
| [**submit_ciirus_credentials**](ConnectApi.md#submit_ciirus_credentials) | **POST** /v1/connect/ciirus/credentials | Submit CiiRUS credentials for a Connect session |
| [**submit_cloudbeds_credentials**](ConnectApi.md#submit_cloudbeds_credentials) | **POST** /v1/connect/cloudbeds/credentials | Submit Cloudbeds credentials for a Connect session |
| [**submit_expedia_login_code**](ConnectApi.md#submit_expedia_login_code) | **POST** /v1/connect/expedia-login/code | Submit the code Expedia sent |
| [**submit_guesty_credentials**](ConnectApi.md#submit_guesty_credentials) | **POST** /v1/connect/guesty/credentials | Submit Guesty credentials for a Connect session |
| [**submit_hospitable_credentials**](ConnectApi.md#submit_hospitable_credentials) | **POST** /v1/connect/hospitable/credentials | Submit Hospitable credentials for a Connect session |
| [**submit_hostaway_credentials**](ConnectApi.md#submit_hostaway_credentials) | **POST** /v1/connect/hostaway/credentials | Submit Hostaway credentials for a Connect session |
| [**submit_igms_credentials**](ConnectApi.md#submit_igms_credentials) | **POST** /v1/connect/igms/credentials | Submit iGMS credentials for a Connect session |
| [**submit_lodgify_credentials**](ConnectApi.md#submit_lodgify_credentials) | **POST** /v1/connect/lodgify/credentials | Submit Lodgify credentials for a Connect session |
| [**submit_mews_credentials**](ConnectApi.md#submit_mews_credentials) | **POST** /v1/connect/mews/credentials | Submit Mews credentials for a Connect session |
| [**submit_ownerrez_credentials**](ConnectApi.md#submit_ownerrez_credentials) | **POST** /v1/connect/ownerrez/credentials | Submit OwnerRez credentials for a Connect session |
| [**submit_smoobu_credentials**](ConnectApi.md#submit_smoobu_credentials) | **POST** /v1/connect/smoobu/credentials | Submit Smoobu credentials for a Connect session |
| [**submit_streamline_credentials**](ConnectApi.md#submit_streamline_credentials) | **POST** /v1/connect/streamline/credentials | Submit Streamline VRS credentials for a Connect session |
| [**submit_track_credentials**](ConnectApi.md#submit_track_credentials) | **POST** /v1/connect/track/credentials | Submit Track credentials for a Connect session |
| [**submit_vrbo_credentials**](ConnectApi.md#submit_vrbo_credentials) | **POST** /v1/connect/vrbo/credentials | Submit Vrbo credentials for a Connect session |
| [**tokeet_connect_callback**](ConnectApi.md#tokeet_connect_callback) | **GET** /v1/connect/tokeet/callback | Tokeet OAuth callback |
| [**update_connect_write_policy**](ConnectApi.md#update_connect_write_policy) | **PATCH** /v1/connect/{provider}/write-policy | Change what the app may change in a PMS |
| [**verify_booking_hotel**](ConnectApi.md#verify_booking_hotel) | **POST** /v1/connect/booking/verify | Verify Booking.com Hotel IDs: one in a Connect session, or many with an API key |
| [**verify_tiket_claim**](ConnectApi.md#verify_tiket_claim) | **POST** /v1/connect/tiket/verify | Claim a tiket.com property in a Connect session |
| [**vrbo_login**](ConnectApi.md#vrbo_login) | **POST** /v1/connect/vrbo-login/session | Sign in with a Vrbo host account |
| [**zeevou_connect_callback**](ConnectApi.md#zeevou_connect_callback) | **GET** /v1/connect/zeevou/callback | Zeevou OAuth callback |


## booking_connect_callback

> booking_connect_callback(request_body)

Booking.com connectivity callback

Receives Booking.com's asynchronous confirmation that a property has designated Repull as its connectivity provider, and advances the Connect session. Called by Booking.com, not by integrators.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
request_body = { key: 3.56} # Hash<String, Object> | 

begin
  # Booking.com connectivity callback
  api_instance.booking_connect_callback(request_body)
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->booking_connect_callback: #{e}"
end
```

#### Using the booking_connect_callback_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> booking_connect_callback_with_http_info(request_body)

```ruby
begin
  # Booking.com connectivity callback
  data, status_code, headers = api_instance.booking_connect_callback_with_http_info(request_body)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->booking_connect_callback_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **request_body** | [**Hash&lt;String, Object&gt;**](Object.md) |  |  |

### Return type

nil (empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_connect_session

> <ConnectSession> create_connect_session(create_connect_session_request)

Create a multi-channel Connect picker session

Mints a session that lands the user on the channel picker at `connect.repull.dev/{sessionId}` instead of jumping straight to a single provider. The user picks a channel from the registry, the picker page POSTs `selectConnectProvider` to bind the choice, and the per-provider flow takes over.  Use this when you want one entry point for all 13 channels. Use `POST /v1/connect/{provider}` instead when your UI already knows which channel to connect.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
create_connect_session_request = Repull::CreateConnectSessionRequest.new({redirect_url: 'redirect_url_example'}) # CreateConnectSessionRequest | 

begin
  # Create a multi-channel Connect picker session
  result = api_instance.create_connect_session(create_connect_session_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->create_connect_session: #{e}"
end
```

#### Using the create_connect_session_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ConnectSession>, Integer, Hash)> create_connect_session_with_http_info(create_connect_session_request)

```ruby
begin
  # Create a multi-channel Connect picker session
  data, status_code, headers = api_instance.create_connect_session_with_http_info(create_connect_session_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ConnectSession>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->create_connect_session_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **create_connect_session_request** | [**CreateConnectSessionRequest**](CreateConnectSessionRequest.md) |  |  |

### Return type

[**ConnectSession**](ConnectSession.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_connection

> <ConnectProviderSession> create_connection(provider, opts)

Connect to PMS/OTA provider

Establish a connection to a PMS or OTA platform. Credentials vary by provider — see docs for each provider.  Airbnb-specific: pass `redirectUrl` (where to send the user after consent) and optionally `accessType`. Three tiers: `read_only` grants read-only scopes; `messaging` (shown to hosts as \"Messaging & reviews\") grants read scopes plus message read/send and review writes (reply to guest reviews, submit host reviews — Airbnb's `reviews_write`) but NOT property management, so it can coexist with another app (e.g. an existing PMS) that already holds property management on the same Airbnb account; `full_access` — the default — grants full host scopes including the exclusive property management (only one app per Airbnb account can hold it). The response returns a hosted `url` to redirect the user to.  Booking.com: pass `redirectUrl` (no `accessType`). The response returns a hosted `url` — send the user there to select our connectivity provider in their Booking.com Extranet and paste their Hotel ID. Same response shape as Airbnb (`url`, `sessionId`, `expiresAt`, `state`).  **Returning to your app.** Every return to `redirectUrl` carries `status`, `sessionId` and your `state`, whether the host connected, cancelled, hit an error or let the session expire, so you can always tie it back to the call that started it.  PMS providers are not connected by this call: send their credentials to `POST /v1/connect/{provider}/credentials`, or start a hosted session with `POST /v1/connect`.  **PriceLabs (an app).** Pass `redirectUrl` (and optionally `state`, `locale`, `workspace`). The response returns a hosted `url` for the session's workspace: yours, the one `X-Workspace-Id` names, or a new sub-workspace when you send `workspace.name` (its id comes back as `workspaceId`). The page shows the host a key for **every listing of that workspace, including listings added later**, with the steps to paste it into PriceLabs, then waits for PriceLabs' first call and completes like every provider: redirect to `redirectUrl` (`status=connected&connectionId=…`) or the `repull:connect:completed` popup message, and `connect.session.completed`. When PriceLabs first uses the key, `account.created` is sent. To keep PriceLabs away from the rest of an account, put the listings it should price in a sub-workspace and connect PriceLabs there. To issue the key yourself (no hosted page, or only some listings) use `POST /v1/connect/pricelabs/key`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
provider = 'provider_example' # String | PMS provider slug (e.g., hostaway, guesty, ownerrez)
opts = {
  create_connection_request: Repull::CreateConnectionRequest.new # CreateConnectionRequest | 
}

begin
  # Connect to PMS/OTA provider
  result = api_instance.create_connection(provider, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->create_connection: #{e}"
end
```

#### Using the create_connection_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ConnectProviderSession>, Integer, Hash)> create_connection_with_http_info(provider, opts)

```ruby
begin
  # Connect to PMS/OTA provider
  data, status_code, headers = api_instance.create_connection_with_http_info(provider, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ConnectProviderSession>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->create_connection_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **provider** | **String** | PMS provider slug (e.g., hostaway, guesty, ownerrez) |  |
| **create_connection_request** | [**CreateConnectionRequest**](CreateConnectionRequest.md) |  | [optional] |

### Return type

[**ConnectProviderSession**](ConnectProviderSession.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_price_labs_key

> <CreatePriceLabsKey201Response> create_price_labs_key(opts)

Create a PriceLabs key (headless)

Issue a PriceLabs key without the hosted page, for platforms that show it in their own app. The key is for this workspace, or the one `X-Workspace-Id` names; it is returned once, in `key`, and the host pastes it into PriceLabs (add an integration, choose Repull).  - No `listingIds`: every listing of the workspace, including listings added later. Recommended, with the listings PriceLabs should price in their own sub-workspace. - `listingIds`: only those listings (they must belong to the workspace). Listings added later are not included.  The key works only inside PriceLabs; it is refused on every Repull API endpoint. The connection appears on `GET /v1/connect/pricelabs` with its `health`; `account.created` is sent when PriceLabs first uses the key. Revoke it with `DELETE /v1/connect/pricelabs?id=`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
opts = {
  create_price_labs_key_request: Repull::CreatePriceLabsKeyRequest.new # CreatePriceLabsKeyRequest | 
}

begin
  # Create a PriceLabs key (headless)
  result = api_instance.create_price_labs_key(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->create_price_labs_key: #{e}"
end
```

#### Using the create_price_labs_key_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreatePriceLabsKey201Response>, Integer, Hash)> create_price_labs_key_with_http_info(opts)

```ruby
begin
  # Create a PriceLabs key (headless)
  data, status_code, headers = api_instance.create_price_labs_key_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreatePriceLabsKey201Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->create_price_labs_key_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **create_price_labs_key_request** | [**CreatePriceLabsKeyRequest**](CreatePriceLabsKeyRequest.md) |  | [optional] |

### Return type

[**CreatePriceLabsKey201Response**](CreatePriceLabsKey201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## delete_connection

> <DeleteConnection200Response> delete_connection(provider, opts)

Disconnect provider

Disconnect ONE connected account of a provider from this workspace. Supported for `airbnb`, `booking`, `booking-extranet-login`, `vrbo-login` and every PMS (`guesty`, `hostaway`, `hospitable`, …). `vrbo` works the same as `vrbo-login` when the workspace's Vrbo connection is a Vrbo login (sign-in); the official Vrbo connection answers `501`.  **Which account.** Pass `accountId` — for Airbnb the host id (`accounts[].externalAccountId` from `GET /v1/connect/airbnb`), for Booking.com the hotel id, for `booking-extranet-login` the login's Booking.com account id (`accounts[].externalAccountId` from `GET /v1/connect/booking-extranet-login`), for `vrbo-login` the sign-in's Vrbo account id (`accounts[].externalAccountId` from `GET /v1/connect/vrbo-login`; the old sign-in id still works until 2027-02-12). It is optional only when the workspace has exactly one account for the provider. With several and no `accountId`, the call returns `422` with the account ids in `valid_values` instead of guessing. An `accountId` that is not connected to this workspace returns `404`. Disconnecting one account leaves the others connected.  **What happens.** The account's stored authorization is removed and it stops syncing. Its listings are **deactivated**, not deleted: they stop counting toward your plan's listing limit, their data is kept, and they are returned in `listingsDeactivated`. A listing that is still connected through another account or channel stays active.  **Reconnecting.** Reconnect the same account through Connect — the same Airbnb host, Booking.com property or PMS account, in the same workspace — and the listings this disconnect deactivated are switched back on automatically. Only those: a listing that was already inactive before the disconnect (held back by your plan, unlisted on Airbnb, or switched off by you) stays inactive, and so does one you activated and deactivated again in between. Your plan's listing limit still applies: listings past it stay inactive with `inactiveReason: plan_limit`. Connecting a different account restores nothing. For a Vrbo login or a Booking.com Extranet login, activate the listings after reconnecting with `POST /v1/listings/status`.  The change is all or nothing. For Airbnb, the host can also revoke access on Airbnb's side (Account → Privacy & sharing → Connected apps); that alone does not update this workspace, so call this endpoint as well.  **Airbnb listings are released on Airbnb.** Disconnecting an Airbnb account also tells Airbnb to stop syncing each of its listings with Repull (the listing's sync setting on Airbnb goes back to unconnected), so Airbnb no longer lists Repull as the software managing them; the listings stay live on Airbnb and the host manages them there. A listing that another of your workspaces still uses through the same connected Airbnb account is left connected. Reconnecting the account connects the listings again.  **Booking.com Extranet login.** The login stops syncing, its hotels are kept but made inactive, and its listings are deactivated as above. Its connection record stays, with status `disconnected`; the response carries its `connectionId`. Sends `account.disconnected` with reason `manual_disconnect`. Nothing changes on Booking.com: the user the host invited stays in their Extranet until the host removes it there (Account → Users). To connect again, start a new Connect session.  **PMS.** A workspace has one connection per PMS, so no `accountId` is needed. Disconnecting stops syncing, clears the stored credentials and deactivates the connection's listings; nothing is deleted, and reservations and messages stay. The response also carries `connectionId`. The PMS's own webhook subscription is left in place, because the same PMS account can be connected to another workspace (such as a Repull Migrate workspace). Reconnect with a new Connect session.  Other providers return `501 not_implemented` with instructions for disconnecting on the provider's side. That answer depends only on the provider, not on your workspace: an unsupported provider returns `501` whether or not you have a connection to it. `404 not_found` on a supported provider means this workspace has no connection to it (or, with `accountId`, that the account is not connected here).  **PriceLabs (an app).** Revokes one PriceLabs connection (its key): PriceLabs loses access at once; nothing it already pushed changes and no listing is deactivated. Pass `id` (an `accounts[].id` from `GET /v1/connect/pricelabs`); it is optional only when the workspace has one connected. Sends `account.disconnected` with reason `manual_disconnect`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
provider = 'provider_example' # String | PMS provider slug (e.g., hostaway, guesty, ownerrez)
opts = {
  account_id: '143778955', # String | The account to disconnect: the Airbnb host id (`accounts[].externalAccountId` on `GET /v1/connect/airbnb`), the Booking.com hotel id, or for `booking-extranet-login` and `vrbo-login` the platform's account id (`accounts[].externalAccountId` on `GET /v1/connect/{provider}`). Required when the workspace has more than one connected account for the provider. Not the same as the `X-Account-Id` header.
  id: '812' # String | PriceLabs only: the connection to revoke (`accounts[].id` on `GET /v1/connect/pricelabs`). Required when the workspace has more than one.
}

begin
  # Disconnect provider
  result = api_instance.delete_connection(provider, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->delete_connection: #{e}"
end
```

#### Using the delete_connection_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<DeleteConnection200Response>, Integer, Hash)> delete_connection_with_http_info(provider, opts)

```ruby
begin
  # Disconnect provider
  data, status_code, headers = api_instance.delete_connection_with_http_info(provider, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <DeleteConnection200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->delete_connection_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **provider** | **String** | PMS provider slug (e.g., hostaway, guesty, ownerrez) |  |
| **account_id** | **String** | The account to disconnect: the Airbnb host id (&#x60;accounts[].externalAccountId&#x60; on &#x60;GET /v1/connect/airbnb&#x60;), the Booking.com hotel id, or for &#x60;booking-extranet-login&#x60; and &#x60;vrbo-login&#x60; the platform&#39;s account id (&#x60;accounts[].externalAccountId&#x60; on &#x60;GET /v1/connect/{provider}&#x60;). Required when the workspace has more than one connected account for the provider. Not the same as the &#x60;X-Account-Id&#x60; header. | [optional] |
| **id** | **String** | PriceLabs only: the connection to revoke (&#x60;accounts[].id&#x60; on &#x60;GET /v1/connect/pricelabs&#x60;). Required when the workspace has more than one. | [optional] |

### Return type

[**DeleteConnection200Response**](DeleteConnection200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_extranet_login_config

> <GetBookingExtranetLoginConfig200Response> get_booking_extranet_login_config(session_id)

Booking.com direct-login config

Returns the 2FA number the host adds to their Extranet user.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
session_id = 'session_id_example' # String | The Connect session ID (capability token).

begin
  # Booking.com direct-login config
  result = api_instance.get_booking_extranet_login_config(session_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_booking_extranet_login_config: #{e}"
end
```

#### Using the get_booking_extranet_login_config_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetBookingExtranetLoginConfig200Response>, Integer, Hash)> get_booking_extranet_login_config_with_http_info(session_id)

```ruby
begin
  # Booking.com direct-login config
  data, status_code, headers = api_instance.get_booking_extranet_login_config_with_http_info(session_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetBookingExtranetLoginConfig200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_booking_extranet_login_config_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** | The Connect session ID (capability token). |  |

### Return type

[**GetBookingExtranetLoginConfig200Response**](GetBookingExtranetLoginConfig200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_booking_extranet_login_status

> <GetBookingExtranetLoginStatus200Response> get_booking_extranet_login_status(session_id, account_id)

Booking.com direct-login status

Live sign-in status, polled by the hosted page.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
session_id = 'session_id_example' # String | The Connect session ID (capability token).
account_id = 56 # Integer | 

begin
  # Booking.com direct-login status
  result = api_instance.get_booking_extranet_login_status(session_id, account_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_booking_extranet_login_status: #{e}"
end
```

#### Using the get_booking_extranet_login_status_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetBookingExtranetLoginStatus200Response>, Integer, Hash)> get_booking_extranet_login_status_with_http_info(session_id, account_id)

```ruby
begin
  # Booking.com direct-login status
  data, status_code, headers = api_instance.get_booking_extranet_login_status_with_http_info(session_id, account_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetBookingExtranetLoginStatus200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_booking_extranet_login_status_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** | The Connect session ID (capability token). |  |
| **account_id** | **Integer** |  |  |

### Return type

[**GetBookingExtranetLoginStatus200Response**](GetBookingExtranetLoginStatus200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_connect_status

> <ConnectStatus> get_connect_status(provider)

Get connection status

Returns the current connection status for a provider, including host metadata (display name + avatar) for Airbnb so clients can render an account-level confirmation UI.  **Access level.** `accessType` says what the connection may do: `read_only`, `messaging` or `full_access` (`null` when unknown). Airbnb reports it per host on `accounts[]` (the tier each host's token was granted with) and at the top level for the host in `externalAccountId`; Vrbo per account on `GET /v1/connect/vrbo-login`, and at the top level of `GET /v1/connect/vrbo` the tier of the connection's sign-in (a Vrbo login) or of its official connection; Booking.com is always `full_access`, the Booking.com Extranet always `messaging`; a PMS is `read_only` when every `writePolicy` switch is off, else `full_access`. See the `ConnectionAccessType` schema for the meaning per provider.  **PriceLabs (an app).** `accounts[]` lists every PriceLabs connection of the workspace (each one key), with `scope`, `listingCount`, `keyMasked` and `health`: `status` (`active`, `idle`, `failing`, `never_connected`), last request, last successful price push, pushes per day for 7 days, error rates and the latest errors. Revoked ones stay listed as `disconnected` with `health: null`. `externalAccountId` is `null` (PriceLabs has no account id to give us); `id` is the connection.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
provider = 'provider_example' # String | PMS provider slug (e.g., hostaway, guesty, ownerrez)

begin
  # Get connection status
  result = api_instance.get_connect_status(provider)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_connect_status: #{e}"
end
```

#### Using the get_connect_status_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ConnectStatus>, Integer, Hash)> get_connect_status_with_http_info(provider)

```ruby
begin
  # Get connection status
  data, status_code, headers = api_instance.get_connect_status_with_http_info(provider)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ConnectStatus>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_connect_status_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **provider** | **String** | PMS provider slug (e.g., hostaway, guesty, ownerrez) |  |

### Return type

[**ConnectStatus**](ConnectStatus.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_connect_write_policy

> <GetConnectWritePolicy200Response> get_connect_write_policy(provider)

Get what the app may change in a PMS

Returns the connection's write policy: whether the app may open and close nights, change prices and minimum stay in the PMS, and whether bookings may be created or changed there from the booking website, the dashboard or the reservations API.  Hotel PMSs (Cloudbeds, Mews) start with every calendar switch off — the PMS owns its room inventory. Every other PMS starts with everything on. PMS connections only.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
provider = 'provider_example' # String | PMS provider slug (e.g., hostaway, guesty, ownerrez)

begin
  # Get what the app may change in a PMS
  result = api_instance.get_connect_write_policy(provider)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_connect_write_policy: #{e}"
end
```

#### Using the get_connect_write_policy_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetConnectWritePolicy200Response>, Integer, Hash)> get_connect_write_policy_with_http_info(provider)

```ruby
begin
  # Get what the app may change in a PMS
  data, status_code, headers = api_instance.get_connect_write_policy_with_http_info(provider)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetConnectWritePolicy200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_connect_write_policy_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **provider** | **String** | PMS provider slug (e.g., hostaway, guesty, ownerrez) |  |

### Return type

[**GetConnectWritePolicy200Response**](GetConnectWritePolicy200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_login_status

> <GetExpediaLoginStatus200Response> get_expedia_login_status(session_id, account_id)

Expedia sign-in status

Live state of an Expedia sign-in started with `POST /v1/connect/expedia-login/session`. `needsCode: true` means Expedia sent a code: the sign-in code it emails to the login (`codeKind: sign_in`, status `awaiting_otp`), or a step-up verification code by text or email (`codeKind: mfa`, status `awaiting_mfa`, `codeSentTo` / `codeChannel` say where). Send it to `POST /v1/connect/expedia-login/code`. On `active` the session moves to unit mapping (`awaitingMapping: true`), or completes when it was opened with `mapping: api` (`completed: true`); the connection is then `expedia:{accountId}` on `GET /v1/connect`.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
session_id = 'session_id_example' # String | The Connect session ID (capability token).
account_id = 56 # Integer | 

begin
  # Expedia sign-in status
  result = api_instance.get_expedia_login_status(session_id, account_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_expedia_login_status: #{e}"
end
```

#### Using the get_expedia_login_status_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaLoginStatus200Response>, Integer, Hash)> get_expedia_login_status_with_http_info(session_id, account_id)

```ruby
begin
  # Expedia sign-in status
  data, status_code, headers = api_instance.get_expedia_login_status_with_http_info(session_id, account_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaLoginStatus200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_expedia_login_status_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** | The Connect session ID (capability token). |  |
| **account_id** | **Integer** |  |  |

### Return type

[**GetExpediaLoginStatus200Response**](GetExpediaLoginStatus200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_price_labs_session_status

> <GetPriceLabsSessionStatus200Response> get_price_labs_session_status(session_id)

PriceLabs session status

Where a hosted PriceLabs session stands: `pending` (no key issued yet), `waiting` (the key is shown, PriceLabs has not called yet), `connected` (PriceLabs has called with the key; the session is complete) or `expired`. Called by the hosted Connect page while it waits. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
session_id = 'session_id_example' # String | 

begin
  # PriceLabs session status
  result = api_instance.get_price_labs_session_status(session_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_price_labs_session_status: #{e}"
end
```

#### Using the get_price_labs_session_status_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetPriceLabsSessionStatus200Response>, Integer, Hash)> get_price_labs_session_status_with_http_info(session_id)

```ruby
begin
  # PriceLabs session status
  data, status_code, headers = api_instance.get_price_labs_session_status_with_http_info(session_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetPriceLabsSessionStatus200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_price_labs_session_status_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** |  |  |

### Return type

[**GetPriceLabsSessionStatus200Response**](GetPriceLabsSessionStatus200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_vrbo_connect_import

> <VrboImportStatus> get_vrbo_connect_import(session_id)

Import progress of the session's Vrbo account

After the mapping is confirmed: `importing` (upcoming bookings and the last 30 days of messages) → `importing_history` (the rest of the account, in the background) → `imported`.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
session_id = 'session_id_example' # String | 

begin
  # Import progress of the session's Vrbo account
  result = api_instance.get_vrbo_connect_import(session_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_vrbo_connect_import: #{e}"
end
```

#### Using the get_vrbo_connect_import_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<VrboImportStatus>, Integer, Hash)> get_vrbo_connect_import_with_http_info(session_id)

```ruby
begin
  # Import progress of the session's Vrbo account
  data, status_code, headers = api_instance.get_vrbo_connect_import_with_http_info(session_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <VrboImportStatus>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->get_vrbo_connect_import_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** |  |  |

### Return type

[**VrboImportStatus**](VrboImportStatus.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## invite_booking_extranet_user

> <InviteBookingExtranetUser200Response> invite_booking_extranet_user(invite_booking_extranet_user_request)

Connect Booking.com by inviting a user

Generates the user the host invites in their Extranet; progress is read from the status route.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
invite_booking_extranet_user_request = Repull::InviteBookingExtranetUserRequest.new({session_id: 'session_id_example'}) # InviteBookingExtranetUserRequest | 

begin
  # Connect Booking.com by inviting a user
  result = api_instance.invite_booking_extranet_user(invite_booking_extranet_user_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->invite_booking_extranet_user: #{e}"
end
```

#### Using the invite_booking_extranet_user_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<InviteBookingExtranetUser200Response>, Integer, Hash)> invite_booking_extranet_user_with_http_info(invite_booking_extranet_user_request)

```ruby
begin
  # Connect Booking.com by inviting a user
  data, status_code, headers = api_instance.invite_booking_extranet_user_with_http_info(invite_booking_extranet_user_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <InviteBookingExtranetUser200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->invite_booking_extranet_user_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **invite_booking_extranet_user_request** | [**InviteBookingExtranetUserRequest**](InviteBookingExtranetUserRequest.md) |  |  |

### Return type

[**InviteBookingExtranetUser200Response**](InviteBookingExtranetUser200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## list_connect_booking_rooms

> <BookingConnectRoomsResponse> list_connect_booking_rooms(session_id)

List Booking.com rooms imported for a Connect session

Returns the rooms imported from the Booking.com hotel claimed in this Connect session, plus the customer's listing options for the mapping dropdowns. Hosted-picker pages poll this endpoint every ~2s after `verifyBookingHotel` succeeds; once rooms appear the page transitions to the mapping UI.  No API key required — the `sessionId` query param is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
session_id = 'session_id_example' # String | The Connect session ID returned by `createConnectSession`.

begin
  # List Booking.com rooms imported for a Connect session
  result = api_instance.list_connect_booking_rooms(session_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->list_connect_booking_rooms: #{e}"
end
```

#### Using the list_connect_booking_rooms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BookingConnectRoomsResponse>, Integer, Hash)> list_connect_booking_rooms_with_http_info(session_id)

```ruby
begin
  # List Booking.com rooms imported for a Connect session
  data, status_code, headers = api_instance.list_connect_booking_rooms_with_http_info(session_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BookingConnectRoomsResponse>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->list_connect_booking_rooms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** | The Connect session ID returned by &#x60;createConnectSession&#x60;. |  |

### Return type

[**BookingConnectRoomsResponse**](BookingConnectRoomsResponse.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_connect_providers

> <ConnectProviderListResponse> list_connect_providers(opts)

List Connect channels

Returns the public registry of every channel the picker supports. No customer-specific data — display metadata only. Cached for 5 minutes at the edge.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
opts = {
  include_request_only: true # Boolean | Also return the PMSes Repull doesn't connect yet (`status: request-only`), for a picker you render yourself for a session created with `includeRequestOnly`.
}

begin
  # List Connect channels
  result = api_instance.list_connect_providers(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->list_connect_providers: #{e}"
end
```

#### Using the list_connect_providers_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ConnectProviderListResponse>, Integer, Hash)> list_connect_providers_with_http_info(opts)

```ruby
begin
  # List Connect channels
  data, status_code, headers = api_instance.list_connect_providers_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ConnectProviderListResponse>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->list_connect_providers_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **include_request_only** | **Boolean** | Also return the PMSes Repull doesn&#39;t connect yet (&#x60;status: request-only&#x60;), for a picker you render yourself for a session created with &#x60;includeRequestOnly&#x60;. | [optional][default to false] |

### Return type

[**ConnectProviderListResponse**](ConnectProviderListResponse.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_connections

> <ConnectionListResponse> list_connections

List PMS/OTA connections

Returns every PMS and OTA connection in the workspace, each with its `status`.  **Account ids.** `externalAccountId` is the platform's own account id (Airbnb host id, Booking.com hotel id, the Booking.com account id behind an Extranet login, the PMS account id; `null` when the platform does not give us one) and `id` is our connection record, the `X-Account-Id`.  **Access level.** Every connection carries `accessType`: `read_only`, `messaging` or `full_access`, or `null` when unknown. Airbnb: the tier the host's token was granted with. Vrbo: bookings and messages only (`messaging`) or with the calendar push (`full_access`). Booking.com: always `full_access`. Booking.com Extranet: always `messaging` (reads reservations, messages and reviews and replies; never writes rates or availability). PMS: `read_only` when every write-policy switch is off, else `full_access`. See the `ConnectionAccessType` schema.  **One entry per Booking.com Extranet login.** Each Booking.com account that invites the Repull user connects as its own login, with its own `externalAccountId` — the Booking.com account id (handle `booking_extranet:{externalAccountId}`). A new login adds an entry next to the existing ones and never replaces them. Each login is its own connection with its own `id` (the `X-Account-Id`, and `account.id` in webhooks), and each login's listings, reservations, conversations and reviews stay under its own account (filter them with `?account=booking_extranet:{externalAccountId}`).  **Spot connections that need attention.** A connection whose `status` is not `active` may need the host to do something before it works — most commonly a Booking.com Extranet connection where the invited user was granted only partial access (`status: \"needs_permissions\"`). A Smoobu connection still on a legacy single API key carries `action.reason: \"reauth_required\"` while its `status` is `active`: Smoobu stops accepting those keys on October 31, 2026, and `fixUrl` opens the form for a new API key + secret (the connection id stays the same). A Booking.com Extranet login whose rooms are imported but none matched to a listing carries `action.reason: \"needs_mapping\"` while its `status` is `active`: nothing syncs until the host maps the rooms, and `fixUrl` opens the room-mapping step. A Booking.com Extranet or Vrbo login that is signed in but whose latest import stopped (completed `partial`, `failed`, or no progress for an hour) carries `action.reason: \"import_incomplete\"`: resume it with `POST /v1/connections/{id}/imports`, or send the host to `fixUrl`, which opens a Resume import screen. Neither needs a new sign-in or invite. A Booking.com Extranet login whose sign-in Booking.com refuses (\"Sign in failed, please try again later\") carries `action.reason: \"reconnect_required\"`: `fixUrl` opens a screen with the user's login, where the host signs in once at Booking.com (this often unblocks it, and then the connection continues on its own) or invites a new user if Booking.com refuses them too. These connections carry two extra fields:  - `action` — `{ required: true, reason, message }`. `reason` is a stable machine code (`needs_permissions`, `needs_mapping`, `reauth_required`, `reconnect_required`, `import_incomplete`); `message` is a host-facing one-liner describing what to do. - `fixUrl` — a durable link that reopens the hosted Connect flow **bound to that account, on the fix screen** (e.g. \"grant full access\" + a Re-check button). It is safe to store and show in your own dashboard.  **Self-serve repair:** when `action.required` is true, surface a \"Fix\" button that opens `fixUrl` in a new tab (or embed it). The host resolves the issue (e.g. grants the user full access in Booking.com) and clicks Re-check; the import finishes on its own and the connection flips back to `active` — no re-invite, no support ticket. Poll this endpoint (or read it after the host returns) to confirm `action` has cleared.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new

begin
  # List PMS/OTA connections
  result = api_instance.list_connections
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->list_connections: #{e}"
end
```

#### Using the list_connections_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ConnectionListResponse>, Integer, Hash)> list_connections_with_http_info

```ruby
begin
  # List PMS/OTA connections
  data, status_code, headers = api_instance.list_connections_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ConnectionListResponse>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->list_connections_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**ConnectionListResponse**](ConnectionListResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_tiket_connect_rooms

> <TiketConnectRoomsResponse> list_tiket_connect_rooms(session_id)

List the room types of the tiket.com property in a Connect session

Called by the hosted Connect page and authorized by the Connect session id, not an API key. Start the session with `POST /v1/connect` (`allowedProviders: [\"tiket\"]`) and send the host to its `url`.  The room types of the property claimed in the session, for the mapping screen. Same shape as `GET /v1/connect/booking/rooms`. `425 not_ready` means the claim is still being saved; retry in a moment.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
session_id = 'session_id_example' # String | Connect session id.

begin
  # List the room types of the tiket.com property in a Connect session
  result = api_instance.list_tiket_connect_rooms(session_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->list_tiket_connect_rooms: #{e}"
end
```

#### Using the list_tiket_connect_rooms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<TiketConnectRoomsResponse>, Integer, Hash)> list_tiket_connect_rooms_with_http_info(session_id)

```ruby
begin
  # List the room types of the tiket.com property in a Connect session
  data, status_code, headers = api_instance.list_tiket_connect_rooms_with_http_info(session_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <TiketConnectRoomsResponse>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->list_tiket_connect_rooms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** | Connect session id. |  |

### Return type

[**TiketConnectRoomsResponse**](TiketConnectRoomsResponse.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## map_connect_booking_rooms

> <MapConnectBookingRoomsResponse> map_connect_booking_rooms(map_connect_booking_rooms_request)

Submit room→listing mappings for a Booking.com Connect session

Submits the customer's room→listing mapping choices in one transaction. For each mapping, updates `listings_booking_rooms.listing_id` and replaces the corresponding `listing_platform_links` row. Pass `listingId: null` to explicitly unmap a room.  On success the Connect session is marked `completed` and the hosted picker page emits a `repull:connect:completed` postMessage to the embedding window.  No API key required — the `sessionId` in the body is the capability token. Each mapping's `roomId` must belong to the customer's claimed hotel; mismatched IDs are rejected with 403.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
map_connect_booking_rooms_request = Repull::MapConnectBookingRoomsRequest.new({session_id: 'session_id_example', mappings: [Repull::BookingRoomMapping.new({room_id: 'room_id_example'})]}) # MapConnectBookingRoomsRequest | 

begin
  # Submit room→listing mappings for a Booking.com Connect session
  result = api_instance.map_connect_booking_rooms(map_connect_booking_rooms_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->map_connect_booking_rooms: #{e}"
end
```

#### Using the map_connect_booking_rooms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<MapConnectBookingRoomsResponse>, Integer, Hash)> map_connect_booking_rooms_with_http_info(map_connect_booking_rooms_request)

```ruby
begin
  # Submit room→listing mappings for a Booking.com Connect session
  data, status_code, headers = api_instance.map_connect_booking_rooms_with_http_info(map_connect_booking_rooms_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <MapConnectBookingRoomsResponse>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->map_connect_booking_rooms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **map_connect_booking_rooms_request** | [**MapConnectBookingRoomsRequest**](MapConnectBookingRoomsRequest.md) |  |  |

### Return type

[**MapConnectBookingRoomsResponse**](MapConnectBookingRoomsResponse.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## map_tiket_connect_rooms

> <TiketConnectMapRoomsResponse> map_tiket_connect_rooms(map_tiket_connect_rooms_request)

Map tiket.com room types to listings in a Connect session

Called by the hosted Connect page and authorized by the Connect session id, not an API key. Start the session with `POST /v1/connect` (`allowedProviders: [\"tiket\"]`) and send the host to its `url`.  Submits the host's room mapping for the property claimed in the session and completes the session. Each mapping is `{ roomId, listingId }` (`listingId: null` leaves the room unmapped) or `{ roomId, create: true }`, which creates a listing from the room with tiket.com's calendar. Bookings tiket.com delivered before the rooms were mapped are recorded (`replayedReservations`). Same flow as `POST /v1/connect/booking/map-rooms`.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
map_tiket_connect_rooms_request = Repull::MapTiketConnectRoomsRequest.new({session_id: 'session_id_example', mappings: [Repull::MapTiketConnectRoomsRequestMappingsInner.new({room_id: 37})]}) # MapTiketConnectRoomsRequest | 

begin
  # Map tiket.com room types to listings in a Connect session
  result = api_instance.map_tiket_connect_rooms(map_tiket_connect_rooms_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->map_tiket_connect_rooms: #{e}"
end
```

#### Using the map_tiket_connect_rooms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<TiketConnectMapRoomsResponse>, Integer, Hash)> map_tiket_connect_rooms_with_http_info(map_tiket_connect_rooms_request)

```ruby
begin
  # Map tiket.com room types to listings in a Connect session
  data, status_code, headers = api_instance.map_tiket_connect_rooms_with_http_info(map_tiket_connect_rooms_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <TiketConnectMapRoomsResponse>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->map_tiket_connect_rooms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **map_tiket_connect_rooms_request** | [**MapTiketConnectRoomsRequest**](MapTiketConnectRoomsRequest.md) |  |  |

### Return type

[**TiketConnectMapRoomsResponse**](TiketConnectMapRoomsResponse.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## recheck_booking_extranet_login

> <RecheckBookingExtranetLogin200Response> recheck_booking_extranet_login(recheck_booking_extranet_login_request)

Re-check Booking.com direct-login permissions

Re-runs the account import for a Booking.com direct-login connection after the host has granted the invited user full access in the Booking.com extranet (the `needs_permissions` state). Permissions are probed again and, once full access is in place, the connection continues to property details and room mapping — no new invitation is sent. Poll `GET /v1/connect/booking-extranet-login/status` for the result.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
recheck_booking_extranet_login_request = Repull::RecheckBookingExtranetLoginRequest.new({session_id: 'session_id_example', account_id: 37}) # RecheckBookingExtranetLoginRequest | 

begin
  # Re-check Booking.com direct-login permissions
  result = api_instance.recheck_booking_extranet_login(recheck_booking_extranet_login_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->recheck_booking_extranet_login: #{e}"
end
```

#### Using the recheck_booking_extranet_login_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RecheckBookingExtranetLogin200Response>, Integer, Hash)> recheck_booking_extranet_login_with_http_info(recheck_booking_extranet_login_request)

```ruby
begin
  # Re-check Booking.com direct-login permissions
  data, status_code, headers = api_instance.recheck_booking_extranet_login_with_http_info(recheck_booking_extranet_login_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RecheckBookingExtranetLogin200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->recheck_booking_extranet_login_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **recheck_booking_extranet_login_request** | [**RecheckBookingExtranetLoginRequest**](RecheckBookingExtranetLoginRequest.md) |  |  |

### Return type

[**RecheckBookingExtranetLogin200Response**](RecheckBookingExtranetLogin200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## rental_ready_connect_callback

> rental_ready_connect_callback(state, opts)

RentalReady OAuth callback

RentalReady's OAuth redirect after the host allows or denies access on RentalReady's consent screen. It finishes the Connect session and redirects the host to the hosted Connect page. Called by the host's browser, not by integrators.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
state = 'state_example' # String | The signed Connect state Repull sent to RentalReady.
opts = {
  code: 'code_example', # String | Authorization code from RentalReady.
  error: 'error_example' # String | Set by RentalReady when the host denied access (`access_denied`).
}

begin
  # RentalReady OAuth callback
  api_instance.rental_ready_connect_callback(state, opts)
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->rental_ready_connect_callback: #{e}"
end
```

#### Using the rental_ready_connect_callback_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> rental_ready_connect_callback_with_http_info(state, opts)

```ruby
begin
  # RentalReady OAuth callback
  data, status_code, headers = api_instance.rental_ready_connect_callback_with_http_info(state, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->rental_ready_connect_callback_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **state** | **String** | The signed Connect state Repull sent to RentalReady. |  |
| **code** | **String** | Authorization code from RentalReady. | [optional] |
| **error** | **String** | Set by RentalReady when the host denied access (&#x60;access_denied&#x60;). | [optional] |

### Return type

nil (empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: Not defined


## resume_connect

> resume_connect(t)

Open a connection's fix link

The target of a connection's `fixUrl`. Open it in the host's browser to send them back into Connect for an EXISTING connection — for example to grant the Booking.com extranet user full access after a `needs_permissions` state, or to reconnect a Smoobu account that still uses a legacy single API key with an API key + secret.  Each open starts a fresh, short-lived Connect session bound to that connection and redirects (302) to the hosted Connect page, which shows the connection's current state. The link itself does not expire on its own schedule — store `fixUrl` and open it whenever the connection needs attention.  No API key — the signed `t` token is the capability. Supported for Booking.com extranet login and Smoobu connections.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
t = 't_example' # String | The signed resume token, exactly as it appears in the connection's `fixUrl`.

begin
  # Open a connection's fix link
  api_instance.resume_connect(t)
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->resume_connect: #{e}"
end
```

#### Using the resume_connect_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> resume_connect_with_http_info(t)

```ruby
begin
  # Open a connection's fix link
  data, status_code, headers = api_instance.resume_connect_with_http_info(t)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->resume_connect_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **t** | **String** | The signed resume token, exactly as it appears in the connection&#39;s &#x60;fixUrl&#x60;. |  |

### Return type

nil (empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## search_connect_session_listing_options

> <SearchConnectSessionListingOptions200Response> search_connect_session_listing_options(session_id, opts)

Search listings for a Connect mapping picker

The hosted Connect pages' listing search for their mapping pickers: the session workspace's active listings by name, city or id, `limit` at a time.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
session_id = 'session_id_example' # String | 
opts = {
  q: 'q_example', # String | 
  limit: 56 # Integer | 
}

begin
  # Search listings for a Connect mapping picker
  result = api_instance.search_connect_session_listing_options(session_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->search_connect_session_listing_options: #{e}"
end
```

#### Using the search_connect_session_listing_options_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SearchConnectSessionListingOptions200Response>, Integer, Hash)> search_connect_session_listing_options_with_http_info(session_id, opts)

```ruby
begin
  # Search listings for a Connect mapping picker
  data, status_code, headers = api_instance.search_connect_session_listing_options_with_http_info(session_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SearchConnectSessionListingOptions200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->search_connect_session_listing_options_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** |  |  |
| **q** | **String** |  | [optional] |
| **limit** | **Integer** |  | [optional][default to 20] |

### Return type

[**SearchConnectSessionListingOptions200Response**](SearchConnectSessionListingOptions200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## select_connect_provider

> <SelectProviderResponse> select_connect_provider(session_id, select_connect_provider_request)

Bind a picker session to a provider

Called by the hosted picker page once the user clicks a channel card. Validates the provider exists and is permitted by the session's `allowedProviders` whitelist (if any), then returns the next-step URL the picker should navigate to.  No API key required — the session ID is the capability token. The session must still be pending and unexpired.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
session_id = 'session_id_example' # String | The picker session ID returned by `createConnectSession`.
select_connect_provider_request = Repull::SelectConnectProviderRequest.new({provider: 'airbnb'}) # SelectConnectProviderRequest | 

begin
  # Bind a picker session to a provider
  result = api_instance.select_connect_provider(session_id, select_connect_provider_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->select_connect_provider: #{e}"
end
```

#### Using the select_connect_provider_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SelectProviderResponse>, Integer, Hash)> select_connect_provider_with_http_info(session_id, select_connect_provider_request)

```ruby
begin
  # Bind a picker session to a provider
  data, status_code, headers = api_instance.select_connect_provider_with_http_info(session_id, select_connect_provider_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SelectProviderResponse>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->select_connect_provider_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **session_id** | **String** | The picker session ID returned by &#x60;createConnectSession&#x60;. |  |
| **select_connect_provider_request** | [**SelectConnectProviderRequest**](SelectConnectProviderRequest.md) |  |  |

### Return type

[**SelectProviderResponse**](SelectProviderResponse.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## start_booking_extranet_login

> <StartBookingExtranetLogin200Response> start_booking_extranet_login(start_booking_extranet_login_request)

Sign in with a Booking.com Extranet user

Starts the sign-in with the host's Extranet credentials.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
start_booking_extranet_login_request = Repull::StartBookingExtranetLoginRequest.new({session_id: 'session_id_example', email: 'email_example', password: 'password_example'}) # StartBookingExtranetLoginRequest | 

begin
  # Sign in with a Booking.com Extranet user
  result = api_instance.start_booking_extranet_login(start_booking_extranet_login_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->start_booking_extranet_login: #{e}"
end
```

#### Using the start_booking_extranet_login_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<StartBookingExtranetLogin200Response>, Integer, Hash)> start_booking_extranet_login_with_http_info(start_booking_extranet_login_request)

```ruby
begin
  # Sign in with a Booking.com Extranet user
  data, status_code, headers = api_instance.start_booking_extranet_login_with_http_info(start_booking_extranet_login_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <StartBookingExtranetLogin200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->start_booking_extranet_login_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **start_booking_extranet_login_request** | [**StartBookingExtranetLoginRequest**](StartBookingExtranetLoginRequest.md) |  |  |

### Return type

[**StartBookingExtranetLogin200Response**](StartBookingExtranetLogin200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## start_expedia_login

> <StartExpediaLogin201Response> start_expedia_login(start_expedia_login_request)

Sign in with an Expedia Partner Central login

Starts the sign-in with the host's Expedia Partner Central email and password. The login is kept encrypted and Repull signs in to Partner Central; poll `GET /v1/connect/expedia-login/status`. If Expedia emails a code, post it to `POST /v1/connect/expedia-login/code`.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
start_expedia_login_request = Repull::StartExpediaLoginRequest.new({session_id: 'session_id_example', email: 'email_example', password: 'password_example'}) # StartExpediaLoginRequest | 

begin
  # Sign in with an Expedia Partner Central login
  result = api_instance.start_expedia_login(start_expedia_login_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->start_expedia_login: #{e}"
end
```

#### Using the start_expedia_login_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<StartExpediaLogin201Response>, Integer, Hash)> start_expedia_login_with_http_info(start_expedia_login_request)

```ruby
begin
  # Sign in with an Expedia Partner Central login
  data, status_code, headers = api_instance.start_expedia_login_with_http_info(start_expedia_login_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <StartExpediaLogin201Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->start_expedia_login_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **start_expedia_login_request** | [**StartExpediaLoginRequest**](StartExpediaLoginRequest.md) |  |  |

### Return type

[**StartExpediaLogin201Response**](StartExpediaLogin201Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_beds24_credentials

> <SubmitBeds24Credentials200Response> submit_beds24_credentials(submit_beds24_credentials_request)

Submit Beds24 credentials for a Connect session

Completes a credentials-pattern connection for Beds24. API key + prop key from Beds24 → Settings → Apps & Integrations.  The credentials are validated against Beds24 before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_beds24_credentials_request = Repull::SubmitBeds24CredentialsRequest.new({credentials: { key: 3.56}}) # SubmitBeds24CredentialsRequest | 

begin
  # Submit Beds24 credentials for a Connect session
  result = api_instance.submit_beds24_credentials(submit_beds24_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_beds24_credentials: #{e}"
end
```

#### Using the submit_beds24_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitBeds24Credentials200Response>, Integer, Hash)> submit_beds24_credentials_with_http_info(submit_beds24_credentials_request)

```ruby
begin
  # Submit Beds24 credentials for a Connect session
  data, status_code, headers = api_instance.submit_beds24_credentials_with_http_info(submit_beds24_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitBeds24Credentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_beds24_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_beds24_credentials_request** | [**SubmitBeds24CredentialsRequest**](SubmitBeds24CredentialsRequest.md) |  |  |

### Return type

[**SubmitBeds24Credentials200Response**](SubmitBeds24Credentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_bookingsync_credentials

> <SubmitBeds24Credentials200Response> submit_bookingsync_credentials(submit_bookingsync_credentials_request)

Submit BookingSync credentials for a Connect session

Completes a credentials-pattern connection for BookingSync. OAuth client credentials issued by BookingSync.  The credentials are validated against BookingSync before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_bookingsync_credentials_request = Repull::SubmitBookingsyncCredentialsRequest.new({credentials: { key: 3.56}}) # SubmitBookingsyncCredentialsRequest | 

begin
  # Submit BookingSync credentials for a Connect session
  result = api_instance.submit_bookingsync_credentials(submit_bookingsync_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_bookingsync_credentials: #{e}"
end
```

#### Using the submit_bookingsync_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitBeds24Credentials200Response>, Integer, Hash)> submit_bookingsync_credentials_with_http_info(submit_bookingsync_credentials_request)

```ruby
begin
  # Submit BookingSync credentials for a Connect session
  data, status_code, headers = api_instance.submit_bookingsync_credentials_with_http_info(submit_bookingsync_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitBeds24Credentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_bookingsync_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_bookingsync_credentials_request** | [**SubmitBookingsyncCredentialsRequest**](SubmitBookingsyncCredentialsRequest.md) |  |  |

### Return type

[**SubmitBeds24Credentials200Response**](SubmitBeds24Credentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_ciirus_credentials

> <SubmitCiirusCredentials200Response> submit_ciirus_credentials(submit_ciirus_credentials_request)

Submit CiiRUS credentials for a Connect session

Completes a credentials-pattern connection for CiiRUS with the property manager's CiiRUS API username and password.  **What syncs.** Units become listings (with descriptions, photos, amenities, rooms and house rules); reservations (with their charge and tax breakdown and payments) and reviews are imported, then polled for changes. Bookings can be created, quoted, changed and cancelled in CiiRUS — see `capabilities.reservations` on `GET /v1/connect/ciirus`. Guest messages are not available through CiiRUS's API.  **Where the credentials come from.** The CiiRUS API Explorer gives the API username and password after signing in with the CiiRUS MC username and company password; CiiRUS support can also issue them. Credentials that see several suppliers (management companies) also need `managementCompanyUserId`.  **IP whitelist.** CiiRUS only accepts calls from whitelisted IP addresses, and answers a wrong password and a non-whitelisted address the same way. When this returns `invalid_credentials` with correct credentials, ask CiiRUS support to whitelist Repull for the API user.  The credentials are validated against CiiRUS before anything is stored, so invalid ones return `invalid_credentials` rather than creating a dead connection. On success only the credential fields below are stored, and the first sync of listings and reservations is queued.  CiiRUS has no webhooks: after the first sync, reservation changes are picked up by polling about once a minute.  Reconnecting replaces the stored credentials on the workspace's existing CiiRUS connection — the `pmsConnectionId` stays the same.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_ciirus_credentials_request = Repull::SubmitCiirusCredentialsRequest.new({credentials: Repull::SubmitCiirusCredentialsRequestCredentials.new({api_username: 'api_username_example', api_password: 'api_password_example'})}) # SubmitCiirusCredentialsRequest | 

begin
  # Submit CiiRUS credentials for a Connect session
  result = api_instance.submit_ciirus_credentials(submit_ciirus_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_ciirus_credentials: #{e}"
end
```

#### Using the submit_ciirus_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitCiirusCredentials200Response>, Integer, Hash)> submit_ciirus_credentials_with_http_info(submit_ciirus_credentials_request)

```ruby
begin
  # Submit CiiRUS credentials for a Connect session
  data, status_code, headers = api_instance.submit_ciirus_credentials_with_http_info(submit_ciirus_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitCiirusCredentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_ciirus_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_ciirus_credentials_request** | [**SubmitCiirusCredentialsRequest**](SubmitCiirusCredentialsRequest.md) |  |  |

### Return type

[**SubmitCiirusCredentials200Response**](SubmitCiirusCredentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_cloudbeds_credentials

> <SubmitCloudbedsCredentials200Response> submit_cloudbeds_credentials(submit_cloudbeds_credentials_request)

Submit Cloudbeds credentials for a Connect session

Completes a credentials-pattern connection for Cloudbeds with a property (or organization) API key, created in Cloudbeds under Apps & Marketplace → API Credentials.  In Cloudbeds a listing is a room type and its rooms are units. A booking with several rooms becomes one reservation per room.  The key is validated and the properties it can see are read before anything is stored. On success Repull subscribes to the property's Cloudbeds webhooks (reservations, guests, room blocks) and queues the first sync.  Cloudbeds keys expire if unused for 30 days; the connection's regular sync keeps them alive.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_cloudbeds_credentials_request = Repull::SubmitCloudbedsCredentialsRequest.new({credentials: Repull::SubmitCloudbedsCredentialsRequestCredentials.new({api_key: 'api_key_example'})}) # SubmitCloudbedsCredentialsRequest | 

begin
  # Submit Cloudbeds credentials for a Connect session
  result = api_instance.submit_cloudbeds_credentials(submit_cloudbeds_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_cloudbeds_credentials: #{e}"
end
```

#### Using the submit_cloudbeds_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitCloudbedsCredentials200Response>, Integer, Hash)> submit_cloudbeds_credentials_with_http_info(submit_cloudbeds_credentials_request)

```ruby
begin
  # Submit Cloudbeds credentials for a Connect session
  data, status_code, headers = api_instance.submit_cloudbeds_credentials_with_http_info(submit_cloudbeds_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitCloudbedsCredentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_cloudbeds_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_cloudbeds_credentials_request** | [**SubmitCloudbedsCredentialsRequest**](SubmitCloudbedsCredentialsRequest.md) |  |  |

### Return type

[**SubmitCloudbedsCredentials200Response**](SubmitCloudbedsCredentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_expedia_login_code

> <UpdateListingPricingStrategy200Response> submit_expedia_login_code(submit_expedia_login_code_request)

Submit the code Expedia sent

Partner Central emails a 6-digit code the first time Repull signs in from a new device (status `awaiting_otp`), and can ask for a step-up verification code by text or email (status `awaiting_mfa`; `codeSentTo` on the status says where). Post either here.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
submit_expedia_login_code_request = Repull::SubmitExpediaLoginCodeRequest.new({session_id: 'session_id_example', account_id: 37, code: 'code_example'}) # SubmitExpediaLoginCodeRequest | 

begin
  # Submit the code Expedia sent
  result = api_instance.submit_expedia_login_code(submit_expedia_login_code_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_expedia_login_code: #{e}"
end
```

#### Using the submit_expedia_login_code_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateListingPricingStrategy200Response>, Integer, Hash)> submit_expedia_login_code_with_http_info(submit_expedia_login_code_request)

```ruby
begin
  # Submit the code Expedia sent
  data, status_code, headers = api_instance.submit_expedia_login_code_with_http_info(submit_expedia_login_code_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateListingPricingStrategy200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_expedia_login_code_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_expedia_login_code_request** | [**SubmitExpediaLoginCodeRequest**](SubmitExpediaLoginCodeRequest.md) |  |  |

### Return type

[**UpdateListingPricingStrategy200Response**](UpdateListingPricingStrategy200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_guesty_credentials

> <SubmitBeds24Credentials200Response> submit_guesty_credentials(submit_guesty_credentials_request)

Submit Guesty credentials for a Connect session

Completes a credentials-pattern connection for Guesty. Client ID + secret from Guesty → Integrations → Open API.  The credentials are validated against Guesty before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_guesty_credentials_request = Repull::SubmitGuestyCredentialsRequest.new({credentials: { key: 3.56}}) # SubmitGuestyCredentialsRequest | 

begin
  # Submit Guesty credentials for a Connect session
  result = api_instance.submit_guesty_credentials(submit_guesty_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_guesty_credentials: #{e}"
end
```

#### Using the submit_guesty_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitBeds24Credentials200Response>, Integer, Hash)> submit_guesty_credentials_with_http_info(submit_guesty_credentials_request)

```ruby
begin
  # Submit Guesty credentials for a Connect session
  data, status_code, headers = api_instance.submit_guesty_credentials_with_http_info(submit_guesty_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitBeds24Credentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_guesty_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_guesty_credentials_request** | [**SubmitGuestyCredentialsRequest**](SubmitGuestyCredentialsRequest.md) |  |  |

### Return type

[**SubmitBeds24Credentials200Response**](SubmitBeds24Credentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_hospitable_credentials

> <SubmitHospitableCredentials200Response> submit_hospitable_credentials(submit_hospitable_credentials_request)

Submit Hospitable credentials for a Connect session

Completes a credentials-pattern connection for Hospitable. Personal access token from Hospitable → Apps → API access → Access tokens.  The credentials are validated against Hospitable before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state. The response carries the connection's `webhook` URL: Hospitable has no API to subscribe webhooks, so show it to the host, who adds it in Hospitable (Apps → Webhooks → + Add new) for instant updates.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_hospitable_credentials_request = Repull::SubmitHospitableCredentialsRequest.new({credentials: { key: 3.56}}) # SubmitHospitableCredentialsRequest | 

begin
  # Submit Hospitable credentials for a Connect session
  result = api_instance.submit_hospitable_credentials(submit_hospitable_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_hospitable_credentials: #{e}"
end
```

#### Using the submit_hospitable_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitHospitableCredentials200Response>, Integer, Hash)> submit_hospitable_credentials_with_http_info(submit_hospitable_credentials_request)

```ruby
begin
  # Submit Hospitable credentials for a Connect session
  data, status_code, headers = api_instance.submit_hospitable_credentials_with_http_info(submit_hospitable_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitHospitableCredentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_hospitable_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_hospitable_credentials_request** | [**SubmitHospitableCredentialsRequest**](SubmitHospitableCredentialsRequest.md) |  |  |

### Return type

[**SubmitHospitableCredentials200Response**](SubmitHospitableCredentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_hostaway_credentials

> <SubmitBeds24Credentials200Response> submit_hostaway_credentials(submit_hostaway_credentials_request)

Submit Hostaway credentials for a Connect session

Completes a credentials-pattern connection for Hostaway. Account ID + API key from Hostaway → Settings → Public API.  The credentials are validated against Hostaway before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_hostaway_credentials_request = Repull::SubmitHostawayCredentialsRequest.new({credentials: { key: 3.56}}) # SubmitHostawayCredentialsRequest | 

begin
  # Submit Hostaway credentials for a Connect session
  result = api_instance.submit_hostaway_credentials(submit_hostaway_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_hostaway_credentials: #{e}"
end
```

#### Using the submit_hostaway_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitBeds24Credentials200Response>, Integer, Hash)> submit_hostaway_credentials_with_http_info(submit_hostaway_credentials_request)

```ruby
begin
  # Submit Hostaway credentials for a Connect session
  data, status_code, headers = api_instance.submit_hostaway_credentials_with_http_info(submit_hostaway_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitBeds24Credentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_hostaway_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_hostaway_credentials_request** | [**SubmitHostawayCredentialsRequest**](SubmitHostawayCredentialsRequest.md) |  |  |

### Return type

[**SubmitBeds24Credentials200Response**](SubmitBeds24Credentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_igms_credentials

> <SubmitBeds24Credentials200Response> submit_igms_credentials(submit_igms_credentials_request)

Submit iGMS credentials for a Connect session

Completes a credentials-pattern connection for iGMS. API token from iGMS → Settings → Integrations.  The credentials are validated against iGMS before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_igms_credentials_request = Repull::SubmitIgmsCredentialsRequest.new({credentials: { key: 3.56}}) # SubmitIgmsCredentialsRequest | 

begin
  # Submit iGMS credentials for a Connect session
  result = api_instance.submit_igms_credentials(submit_igms_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_igms_credentials: #{e}"
end
```

#### Using the submit_igms_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitBeds24Credentials200Response>, Integer, Hash)> submit_igms_credentials_with_http_info(submit_igms_credentials_request)

```ruby
begin
  # Submit iGMS credentials for a Connect session
  data, status_code, headers = api_instance.submit_igms_credentials_with_http_info(submit_igms_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitBeds24Credentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_igms_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_igms_credentials_request** | [**SubmitIgmsCredentialsRequest**](SubmitIgmsCredentialsRequest.md) |  |  |

### Return type

[**SubmitBeds24Credentials200Response**](SubmitBeds24Credentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_lodgify_credentials

> <SubmitBeds24Credentials200Response> submit_lodgify_credentials(submit_lodgify_credentials_request)

Submit Lodgify credentials for a Connect session

Completes a credentials-pattern connection for Lodgify. API key from Lodgify → Settings → Public API.  The credentials are validated against Lodgify before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_lodgify_credentials_request = Repull::SubmitLodgifyCredentialsRequest.new({credentials: { key: 3.56}}) # SubmitLodgifyCredentialsRequest | 

begin
  # Submit Lodgify credentials for a Connect session
  result = api_instance.submit_lodgify_credentials(submit_lodgify_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_lodgify_credentials: #{e}"
end
```

#### Using the submit_lodgify_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitBeds24Credentials200Response>, Integer, Hash)> submit_lodgify_credentials_with_http_info(submit_lodgify_credentials_request)

```ruby
begin
  # Submit Lodgify credentials for a Connect session
  data, status_code, headers = api_instance.submit_lodgify_credentials_with_http_info(submit_lodgify_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitBeds24Credentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_lodgify_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_lodgify_credentials_request** | [**SubmitLodgifyCredentialsRequest**](SubmitLodgifyCredentialsRequest.md) |  |  |

### Return type

[**SubmitBeds24Credentials200Response**](SubmitBeds24Credentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_mews_credentials

> <SubmitMewsCredentials200Response> submit_mews_credentials(submit_mews_credentials_request)

Submit Mews credentials for a Connect session

Completes a credentials-pattern connection for Mews. The property enables Repull in Mews and shares its Connector API access token.  In Mews a listing is a room type and its rooms are units: rates, restrictions and availability live on the room type, and each reservation names the room it was assigned.  The token is validated against Mews and the property it belongs to is read before anything is stored, so a bad token returns `invalid_credentials` rather than a dead connection. The first sync (listings, rooms, reservations) is queued on success.  To try it without a Mews customer, send the demo access token from Mews's documentation with `environment: \"demo\"`.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_mews_credentials_request = Repull::SubmitMewsCredentialsRequest.new({credentials: Repull::SubmitMewsCredentialsRequestCredentials.new({access_token: 'access_token_example'})}) # SubmitMewsCredentialsRequest | 

begin
  # Submit Mews credentials for a Connect session
  result = api_instance.submit_mews_credentials(submit_mews_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_mews_credentials: #{e}"
end
```

#### Using the submit_mews_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitMewsCredentials200Response>, Integer, Hash)> submit_mews_credentials_with_http_info(submit_mews_credentials_request)

```ruby
begin
  # Submit Mews credentials for a Connect session
  data, status_code, headers = api_instance.submit_mews_credentials_with_http_info(submit_mews_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitMewsCredentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_mews_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_mews_credentials_request** | [**SubmitMewsCredentialsRequest**](SubmitMewsCredentialsRequest.md) |  |  |

### Return type

[**SubmitMewsCredentials200Response**](SubmitMewsCredentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_ownerrez_credentials

> <SubmitBeds24Credentials200Response> submit_ownerrez_credentials(submit_ownerrez_credentials_request)

Submit OwnerRez credentials for a Connect session

Completes a credentials-pattern connection for OwnerRez. Username + API token from OwnerRez → Settings → API.  The credentials are validated against OwnerRez before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_ownerrez_credentials_request = Repull::SubmitOwnerrezCredentialsRequest.new({credentials: { key: 3.56}}) # SubmitOwnerrezCredentialsRequest | 

begin
  # Submit OwnerRez credentials for a Connect session
  result = api_instance.submit_ownerrez_credentials(submit_ownerrez_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_ownerrez_credentials: #{e}"
end
```

#### Using the submit_ownerrez_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitBeds24Credentials200Response>, Integer, Hash)> submit_ownerrez_credentials_with_http_info(submit_ownerrez_credentials_request)

```ruby
begin
  # Submit OwnerRez credentials for a Connect session
  data, status_code, headers = api_instance.submit_ownerrez_credentials_with_http_info(submit_ownerrez_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitBeds24Credentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_ownerrez_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_ownerrez_credentials_request** | [**SubmitOwnerrezCredentialsRequest**](SubmitOwnerrezCredentialsRequest.md) |  |  |

### Return type

[**SubmitBeds24Credentials200Response**](SubmitBeds24Credentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_smoobu_credentials

> <SubmitBeds24Credentials200Response> submit_smoobu_credentials(submit_smoobu_credentials_request)

Submit Smoobu credentials for a Connect session

Completes a credentials-pattern connection for Smoobu with an HMAC API key + API secret, created in Smoobu → Settings → Advanced → API Keys (Create API Key, then Generate Secret — the secret is shown only once). Smoobu retires single legacy API keys on October 31, 2026, so `apiSecret` is required; a request with only `apiKey` returns `invalid_params`.  Reconnecting replaces the stored credentials on the workspace's existing Smoobu connection — the `pmsConnectionId` stays the same.  The credentials are validated against Smoobu before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_smoobu_credentials_request = Repull::SubmitSmoobuCredentialsRequest.new({credentials: Repull::SubmitSmoobuCredentialsRequestCredentials.new({api_key: 'api_key_example', api_secret: 'api_secret_example'})}) # SubmitSmoobuCredentialsRequest | 

begin
  # Submit Smoobu credentials for a Connect session
  result = api_instance.submit_smoobu_credentials(submit_smoobu_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_smoobu_credentials: #{e}"
end
```

#### Using the submit_smoobu_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitBeds24Credentials200Response>, Integer, Hash)> submit_smoobu_credentials_with_http_info(submit_smoobu_credentials_request)

```ruby
begin
  # Submit Smoobu credentials for a Connect session
  data, status_code, headers = api_instance.submit_smoobu_credentials_with_http_info(submit_smoobu_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitBeds24Credentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_smoobu_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_smoobu_credentials_request** | [**SubmitSmoobuCredentialsRequest**](SubmitSmoobuCredentialsRequest.md) |  |  |

### Return type

[**SubmitBeds24Credentials200Response**](SubmitBeds24Credentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_streamline_credentials

> <SubmitStreamlineCredentials200Response> submit_streamline_credentials(submit_streamline_credentials_request)

Submit Streamline VRS credentials for a Connect session

Completes a credentials-pattern connection for Streamline VRS (Partner OLB) with the property manager's Streamline token pair and the distributor code they created for Repull.  **Before connecting.** The property manager finishes Streamline's onboarding wizard for Repull, which opts their units in to Repull and makes Streamline email them a **token key** and **token secret**. They also create a **distributor code** for Repull in Streamline → Distribution Manager → Distributors. `advertiserId` is only needed when Repull asks for it.  **What syncs.** Units opted in to Repull become listings (with descriptions, photos, amenities, rooms, house rules, fees and taxes) with their availability, rates and stay rules. Reservations are the bookings made through Repull's distributor code. Quotes come live from Streamline. Creating bookings in Streamline through Repull is not switched on yet; Streamline's API has no change or cancel, and no guest messaging.  **Tokens.** A Streamline token pair lasts 90 days; Repull renews it before it expires. A token renewed or revoked outside Repull stops working — connect again with the new pair.  The credentials are validated against Streamline before anything is stored, so a refused token returns `invalid_credentials` rather than creating a dead connection. On success only the credential fields below (plus the resolved `advertiserId` and the token's expiry date) are stored, and the first sync of listings and reservations is queued.  Reconnecting replaces the stored credentials on the workspace's existing Streamline connection — the `pmsConnectionId` stays the same.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_streamline_credentials_request = Repull::SubmitStreamlineCredentialsRequest.new({credentials: Repull::SubmitStreamlineCredentialsRequestCredentials.new({token_key: 'token_key_example', token_secret: 'token_secret_example', distributor_code: 'distributor_code_example'})}) # SubmitStreamlineCredentialsRequest | 

begin
  # Submit Streamline VRS credentials for a Connect session
  result = api_instance.submit_streamline_credentials(submit_streamline_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_streamline_credentials: #{e}"
end
```

#### Using the submit_streamline_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitStreamlineCredentials200Response>, Integer, Hash)> submit_streamline_credentials_with_http_info(submit_streamline_credentials_request)

```ruby
begin
  # Submit Streamline VRS credentials for a Connect session
  data, status_code, headers = api_instance.submit_streamline_credentials_with_http_info(submit_streamline_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitStreamlineCredentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_streamline_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_streamline_credentials_request** | [**SubmitStreamlineCredentialsRequest**](SubmitStreamlineCredentialsRequest.md) |  |  |

### Return type

[**SubmitStreamlineCredentials200Response**](SubmitStreamlineCredentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_track_credentials

> <SubmitTrackCredentials200Response> submit_track_credentials(submit_track_credentials_request)

Submit Track credentials for a Connect session

Completes a credentials-pattern connection for Track (TRACK Hospitality Software) with the property manager's Track domain and an API key + secret.  **What syncs.** Units become listings; reservations (with their fee and tax breakdown) and guest message threads are imported, then polled for changes. Bookings can be created, quoted, changed and cancelled in Track — see `capabilities.reservations` on `GET /v1/connect/track`.  **Which key.** A **Server Key** — created in Track under Configuration → Company Setup → API Keys — has full access and is recommended. A **Channel Key** — under Configuration → PMS Setup → Distribution Channels — only allows booking. `keyType` defaults to `server`.  The key is validated against Track before anything is stored, so an invalid key returns `invalid_credentials` rather than creating a dead connection. On success only the credential fields below are stored, and the first sync of listings and reservations is queued.  Track has no webhooks: after the first sync, reservation and message changes are picked up by polling about once a minute.  Reconnecting replaces the stored credentials on the workspace's existing Track connection — the `pmsConnectionId` stays the same.  No API key required when called with a `sessionId` — the session is the capability token.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_track_credentials_request = Repull::SubmitTrackCredentialsRequest.new({credentials: Repull::SubmitTrackCredentialsRequestCredentials.new({domain: 'acme.trackhs.com', api_key: 'api_key_example', api_secret: 'api_secret_example'})}) # SubmitTrackCredentialsRequest | 

begin
  # Submit Track credentials for a Connect session
  result = api_instance.submit_track_credentials(submit_track_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_track_credentials: #{e}"
end
```

#### Using the submit_track_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitTrackCredentials200Response>, Integer, Hash)> submit_track_credentials_with_http_info(submit_track_credentials_request)

```ruby
begin
  # Submit Track credentials for a Connect session
  data, status_code, headers = api_instance.submit_track_credentials_with_http_info(submit_track_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitTrackCredentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_track_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_track_credentials_request** | [**SubmitTrackCredentialsRequest**](SubmitTrackCredentialsRequest.md) |  |  |

### Return type

[**SubmitTrackCredentials200Response**](SubmitTrackCredentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## submit_vrbo_credentials

> <SubmitBeds24Credentials200Response> submit_vrbo_credentials(submit_vrbo_credentials_request)

Submit Vrbo credentials for a Connect session

Completes a credentials-pattern connection for Vrbo. Activation handshake — Repull mints the Basic-Auth pair the host pastes into Vrbo Partner Central.  The credentials are validated against Vrbo before anything is persisted, so an invalid pair returns `invalid_credentials` rather than creating a dead connection. On success the `pms_connections` row is written and the Connect session moves to its terminal state.  No API key required when called with a `sessionId` — the session is the capability token.  **Lost the password?** It is returned once. Send the same request with `\"rotate\": true` to replace it and get the new one back; the old password stops working, so paste the new one into Vrbo. Without `rotate`, a second request for the same advertiser returns `409 credentials_already_provisioned`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
submit_vrbo_credentials_request = Repull::SubmitVrboCredentialsRequest.new({advertiser_external_id: 'advertiser_external_id_example'}) # SubmitVrboCredentialsRequest | 

begin
  # Submit Vrbo credentials for a Connect session
  result = api_instance.submit_vrbo_credentials(submit_vrbo_credentials_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_vrbo_credentials: #{e}"
end
```

#### Using the submit_vrbo_credentials_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SubmitBeds24Credentials200Response>, Integer, Hash)> submit_vrbo_credentials_with_http_info(submit_vrbo_credentials_request)

```ruby
begin
  # Submit Vrbo credentials for a Connect session
  data, status_code, headers = api_instance.submit_vrbo_credentials_with_http_info(submit_vrbo_credentials_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SubmitBeds24Credentials200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->submit_vrbo_credentials_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **submit_vrbo_credentials_request** | [**SubmitVrboCredentialsRequest**](SubmitVrboCredentialsRequest.md) |  |  |

### Return type

[**SubmitBeds24Credentials200Response**](SubmitBeds24Credentials200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## tokeet_connect_callback

> tokeet_connect_callback(state, opts)

Tokeet OAuth callback

Tokeet's OAuth redirect after the host allows or denies access on Tokeet's consent screen. It finishes the Connect session and redirects the host to the hosted Connect page. Called by the host's browser, not by integrators.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
state = 'state_example' # String | The signed Connect state Repull sent to Tokeet.
opts = {
  code: 'code_example', # String | Authorization code from Tokeet.
  error: 'error_example' # String | Set by Tokeet when the host denied access (`access_denied`).
}

begin
  # Tokeet OAuth callback
  api_instance.tokeet_connect_callback(state, opts)
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->tokeet_connect_callback: #{e}"
end
```

#### Using the tokeet_connect_callback_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> tokeet_connect_callback_with_http_info(state, opts)

```ruby
begin
  # Tokeet OAuth callback
  data, status_code, headers = api_instance.tokeet_connect_callback_with_http_info(state, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->tokeet_connect_callback_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **state** | **String** | The signed Connect state Repull sent to Tokeet. |  |
| **code** | **String** | Authorization code from Tokeet. | [optional] |
| **error** | **String** | Set by Tokeet when the host denied access (&#x60;access_denied&#x60;). | [optional] |

### Return type

nil (empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: Not defined


## update_connect_write_policy

> <GetConnectWritePolicy200Response> update_connect_write_policy(provider, update_connect_write_policy_request)

Change what the app may change in a PMS

Turns individual write switches on or off for the connection. Only the switches you send change. Takes effect on the next write — nothing already sent to the PMS is undone. The policy is kept when the PMS is reconnected.  With `reservations.api` off, the reservations API returns `409 pms_writes_off` for bookings on this PMS. With `reservations.website` off, booking sites stop taking bookings for it before the guest is charged.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
provider = 'provider_example' # String | PMS provider slug (e.g., hostaway, guesty, ownerrez)
update_connect_write_policy_request = Repull::UpdateConnectWritePolicyRequest.new # UpdateConnectWritePolicyRequest | 

begin
  # Change what the app may change in a PMS
  result = api_instance.update_connect_write_policy(provider, update_connect_write_policy_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->update_connect_write_policy: #{e}"
end
```

#### Using the update_connect_write_policy_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetConnectWritePolicy200Response>, Integer, Hash)> update_connect_write_policy_with_http_info(provider, update_connect_write_policy_request)

```ruby
begin
  # Change what the app may change in a PMS
  data, status_code, headers = api_instance.update_connect_write_policy_with_http_info(provider, update_connect_write_policy_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetConnectWritePolicy200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->update_connect_write_policy_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **provider** | **String** | PMS provider slug (e.g., hostaway, guesty, ownerrez) |  |
| **update_connect_write_policy_request** | [**UpdateConnectWritePolicyRequest**](UpdateConnectWritePolicyRequest.md) |  |  |

### Return type

[**GetConnectWritePolicy200Response**](GetConnectWritePolicy200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## verify_booking_hotel

> <VerifyBookingHotel200Response> verify_booking_hotel(verify_booking_hotel_request)

Verify Booking.com Hotel IDs: one in a Connect session, or many with an API key

Two ways to call it.  **One Hotel ID in a Connect session** (`{ sessionId, hotelId }`, no API key): the manual-paste fallback that closes the hosted Booking.com claim flow. Call this after the customer completes Stage 1 designation in their Booking Extranet (selecting our connectivity provider, named on the hosted Connect page) and pastes their Hotel ID into the hosted picker. Validates the hotel against Booking's property API, persists the connection, kicks off the room import, and transitions the Connect session to `awaiting_room_mapping`. The `sessionId` is the capability token. Sessions in any terminal state are rejected.  **Many Hotel IDs with an API key** (`{ hotelIds: [...] }`, up to 25 per call): claims each property for the API key's workspace and answers `200` with one result per Hotel ID: `claimed`, `awaiting_designation`, `property_already_connected`, `not_found`, `invalid_format` or `error`. Each Hotel ID goes through the same two checks as the hosted claim: Booking.com has authorised us for the property, and no other workspace holds it. A property this workspace already holds answers `claimed` again (its rooms are re-imported). Each Hotel ID runs under its own Connect session (`sessionId` in its result), so its rooms are read and mapped with `GET /v1/connect/booking/rooms?sessionId=` and `POST /v1/connect/booking/map-rooms` exactly like a hosted claim. A Hotel ID still `awaiting_designation` is kept for 48 hours and connected automatically once Booking.com approves it.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectApi.new
verify_booking_hotel_request = Repull::BookingBulkVerifyHotelsRequest.new({hotel_ids: ["1234567", "7654321"]}) # VerifyBookingHotelRequest | 

begin
  # Verify Booking.com Hotel IDs: one in a Connect session, or many with an API key
  result = api_instance.verify_booking_hotel(verify_booking_hotel_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->verify_booking_hotel: #{e}"
end
```

#### Using the verify_booking_hotel_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<VerifyBookingHotel200Response>, Integer, Hash)> verify_booking_hotel_with_http_info(verify_booking_hotel_request)

```ruby
begin
  # Verify Booking.com Hotel IDs: one in a Connect session, or many with an API key
  data, status_code, headers = api_instance.verify_booking_hotel_with_http_info(verify_booking_hotel_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <VerifyBookingHotel200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->verify_booking_hotel_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **verify_booking_hotel_request** | [**VerifyBookingHotelRequest**](VerifyBookingHotelRequest.md) |  |  |

### Return type

[**VerifyBookingHotel200Response**](VerifyBookingHotel200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## verify_tiket_claim

> <TiketConnectClaimResponse> verify_tiket_claim(verify_tiket_claim_request)

Claim a tiket.com property in a Connect session

Called by the hosted Connect page and authorized by the Connect session id, not an API key. Start the session with `POST /v1/connect` (`allowedProviders: [\"tiket\"]`) and send the host to its `url`.  The host activates Repull as their channel manager in the tiket.com extranet, then enters their tiket.com Hotel ID (a number). Repull checks with tiket.com, then imports the property's room types and rate plans and maps rooms to listings with the same name (`autoMapped`).  `412 awaiting_activation` means tiket.com has not activated Repull for that Hotel ID yet, or the id is wrong. tiket.com does not announce activations, so the hosted page offers to try again and Repull keeps checking in the background. A property already connected to another workspace returns `409 property_already_connected`.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
verify_tiket_claim_request = Repull::VerifyTiketClaimRequest.new({session_id: 'session_id_example', hotel_id: 'hotel_id_example'}) # VerifyTiketClaimRequest | 

begin
  # Claim a tiket.com property in a Connect session
  result = api_instance.verify_tiket_claim(verify_tiket_claim_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->verify_tiket_claim: #{e}"
end
```

#### Using the verify_tiket_claim_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<TiketConnectClaimResponse>, Integer, Hash)> verify_tiket_claim_with_http_info(verify_tiket_claim_request)

```ruby
begin
  # Claim a tiket.com property in a Connect session
  data, status_code, headers = api_instance.verify_tiket_claim_with_http_info(verify_tiket_claim_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <TiketConnectClaimResponse>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->verify_tiket_claim_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **verify_tiket_claim_request** | [**VerifyTiketClaimRequest**](VerifyTiketClaimRequest.md) |  |  |

### Return type

[**TiketConnectClaimResponse**](TiketConnectClaimResponse.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## vrbo_login

> <VrboLogin200Response> vrbo_login(vrbo_login_request)

Sign in with a Vrbo host account

`action: login` checks the email and password and answers in seconds: `connected`, `otp_required` (Vrbo sent a code to `destination`) or `failed` with a `reason` (`bad_credentials`, `blocked`, …). `action: otp` submits the code; a refused code comes back as `otp_required` with `reason: bad_code`. `action: resend` (with `accountId`) signs in again with the details already given, so Vrbo sends a new code. `phone_required` means Vrbo accepted the login and its \"complete your profile\" step wants a contact phone: `action: phone` (with `accountId` and `phone`, international format with the country code, any country) fills it in, then answers like the others (`otp_required` when Vrbo texts a code to that number; `phone_required` with `reason: bad_phone` when Vrbo refuses it). `phone_choice_required` means the Vrbo account has more than one phone: `phoneOptions` lists the masked numbers and `action: phone_choice` (with `accountId` and `option`, the chosen `index`) sends the code to that number, answering `otp_required`.  Signing in imports nothing. `accessType` (`full_access` or `messaging`, when the session did not lock it) is the host's choice of whether mapped listings push the calendar. The import starts when the mapping is confirmed.  Called by the hosted Connect page. No API key — the session ID is the capability token.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
vrbo_login_request = Repull::VrboLoginRequest.new({session_id: 'session_id_example', action: 'login'}) # VrboLoginRequest | 

begin
  # Sign in with a Vrbo host account
  result = api_instance.vrbo_login(vrbo_login_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->vrbo_login: #{e}"
end
```

#### Using the vrbo_login_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<VrboLogin200Response>, Integer, Hash)> vrbo_login_with_http_info(vrbo_login_request)

```ruby
begin
  # Sign in with a Vrbo host account
  data, status_code, headers = api_instance.vrbo_login_with_http_info(vrbo_login_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <VrboLogin200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->vrbo_login_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **vrbo_login_request** | [**VrboLoginRequest**](VrboLoginRequest.md) |  |  |

### Return type

[**VrboLogin200Response**](VrboLogin200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## zeevou_connect_callback

> zeevou_connect_callback(state, opts)

Zeevou OAuth callback

Zeevou's OAuth redirect after the host allows or denies access on Zeevou's consent screen. It finishes the Connect session and redirects the host to the hosted Connect page. Called by the host's browser, not by integrators.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::ConnectApi.new
state = 'state_example' # String | The signed Connect state Repull sent to Zeevou.
opts = {
  code: 'code_example', # String | Authorization code from Zeevou.
  error: 'error_example' # String | Set by Zeevou when the host denied access (`access_denied`).
}

begin
  # Zeevou OAuth callback
  api_instance.zeevou_connect_callback(state, opts)
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->zeevou_connect_callback: #{e}"
end
```

#### Using the zeevou_connect_callback_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> zeevou_connect_callback_with_http_info(state, opts)

```ruby
begin
  # Zeevou OAuth callback
  data, status_code, headers = api_instance.zeevou_connect_callback_with_http_info(state, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling ConnectApi->zeevou_connect_callback_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **state** | **String** | The signed Connect state Repull sent to Zeevou. |  |
| **code** | **String** | Authorization code from Zeevou. | [optional] |
| **error** | **String** | Set by Zeevou when the host denied access (&#x60;access_denied&#x60;). | [optional] |

### Return type

nil (empty response body)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: Not defined

