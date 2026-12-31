# Repull::ConnectionsApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**apply_connection_mappings**](ConnectionsApi.md#apply_connection_mappings) | **POST** /v1/connections/{id}/mappings | Map, unmap or create listings for units |
| [**auto_map_connection_units**](ConnectionsApi.md#auto_map_connection_units) | **POST** /v1/connections/{id}/mappings/automap | Auto-map units by exact name |
| [**list_connection_imports**](ConnectionsApi.md#list_connection_imports) | **GET** /v1/connections/{id}/imports | List a connection&#39;s imports |
| [**list_connection_units**](ConnectionsApi.md#list_connection_units) | **GET** /v1/connections/{id}/units | List a connection&#39;s mappable units |
| [**search_connection_listing_options**](ConnectionsApi.md#search_connection_listing_options) | **GET** /v1/connections/{id}/listing-options | Search listings a unit can be mapped to |
| [**start_connection_import**](ConnectionsApi.md#start_connection_import) | **POST** /v1/connections/{id}/imports | Start or resume an import of a connection |


## apply_connection_mappings

> <ApplyConnectionMappings200Response> apply_connection_mappings(id, apply_connection_mappings_request)

Map, unmap or create listings for units

One instruction per unit: `{unitId, listingId}` maps, `{unitId, listingId: null}` unmaps, `{unitId, create: true}` creates a listing. Answers per unit.  Mapping a unit to another listing moves the unit's existing reservations (past, upcoming and cancelled), their conversations and reviews to that listing, and new bookings land there; the old listing is kept as it is. Unmapping a unit leaves its existing reservations where they are.  Vrbo: nothing is imported when the account is signed in. Applying a mapping that maps at least one unit starts the import: upcoming bookings and the last 30 days of messages first, then the whole account history. Follow it on `GET /v1/connect/vrbo-login` (`accounts[].import`).  Auth: a Repull API key, or a Connect session token (`sessionId`) while the hosted flow is mapping.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectionsApi.new
id = 'id_example' # String | Connection handle `{channel}:{externalAccountId}`, where `externalAccountId` is the platform's own account id: `booking_extranet:20123456` (the Booking.com account id) or `vrbo:7001234` (the Vrbo account id). The old forms with our login id (`booking_extranet:88`, `vrbo:46`) still resolve until 2027-02-12 and are never returned.
apply_connection_mappings_request = Repull::ApplyConnectionMappingsRequest.new({mappings: [Repull::ApplyConnectionMappingsRequestMappingsInner.new({unit_id: 'unit_id_example'})]}) # ApplyConnectionMappingsRequest | 

begin
  # Map, unmap or create listings for units
  result = api_instance.apply_connection_mappings(id, apply_connection_mappings_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->apply_connection_mappings: #{e}"
end
```

#### Using the apply_connection_mappings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ApplyConnectionMappings200Response>, Integer, Hash)> apply_connection_mappings_with_http_info(id, apply_connection_mappings_request)

```ruby
begin
  # Map, unmap or create listings for units
  data, status_code, headers = api_instance.apply_connection_mappings_with_http_info(id, apply_connection_mappings_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ApplyConnectionMappings200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->apply_connection_mappings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Connection handle &#x60;{channel}:{externalAccountId}&#x60;, where &#x60;externalAccountId&#x60; is the platform&#39;s own account id: &#x60;booking_extranet:20123456&#x60; (the Booking.com account id) or &#x60;vrbo:7001234&#x60; (the Vrbo account id). The old forms with our login id (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still resolve until 2027-02-12 and are never returned. |  |
| **apply_connection_mappings_request** | [**ApplyConnectionMappingsRequest**](ApplyConnectionMappingsRequest.md) |  |  |

### Return type

[**ApplyConnectionMappings200Response**](ApplyConnectionMappings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## auto_map_connection_units

> <AutoMapConnectionUnits200Response> auto_map_connection_units(id, opts)

Auto-map units by exact name

Proposes (or with `apply: true` applies) mappings where a unit's name exactly matches one listing. Never guesses on ambiguity.  Auth: a Repull API key, or a Connect session token (`sessionId`) while the hosted flow is mapping.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectionsApi.new
id = 'id_example' # String | Connection handle `{channel}:{externalAccountId}`, where `externalAccountId` is the platform's own account id: `booking_extranet:20123456` (the Booking.com account id) or `vrbo:7001234` (the Vrbo account id). The old forms with our login id (`booking_extranet:88`, `vrbo:46`) still resolve until 2027-02-12 and are never returned.
opts = {
  auto_map_connection_units_request: Repull::AutoMapConnectionUnitsRequest.new # AutoMapConnectionUnitsRequest | 
}

begin
  # Auto-map units by exact name
  result = api_instance.auto_map_connection_units(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->auto_map_connection_units: #{e}"
end
```

#### Using the auto_map_connection_units_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AutoMapConnectionUnits200Response>, Integer, Hash)> auto_map_connection_units_with_http_info(id, opts)

```ruby
begin
  # Auto-map units by exact name
  data, status_code, headers = api_instance.auto_map_connection_units_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AutoMapConnectionUnits200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->auto_map_connection_units_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Connection handle &#x60;{channel}:{externalAccountId}&#x60;, where &#x60;externalAccountId&#x60; is the platform&#39;s own account id: &#x60;booking_extranet:20123456&#x60; (the Booking.com account id) or &#x60;vrbo:7001234&#x60; (the Vrbo account id). The old forms with our login id (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still resolve until 2027-02-12 and are never returned. |  |
| **auto_map_connection_units_request** | [**AutoMapConnectionUnitsRequest**](AutoMapConnectionUnitsRequest.md) |  | [optional] |

### Return type

[**AutoMapConnectionUnits200Response**](AutoMapConnectionUnits200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## list_connection_imports

> <ListConnectionImports200Response> list_connection_imports(id, opts)

List a connection's imports

The import runs of one connected account, newest first: the first sync after connecting, a room or unit mapped later, a reconnect, a re-sync. Each run says where it stands (`running`, `completed`, `failed`), its stages and what it imported.  To know when an account's first sync is done, wait for the `account.import.completed` webhook, or poll this endpoint (or `GET /v1/connect`, whose connections carry their latest `import`) until the newest run is no longer `running`.  Auth: a Repull API key, or a Connect session token (`sessionId`).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectionsApi.new
id = 'id_example' # String | Connection handle `{provider}:{externalAccountId}`, e.g. `booking_extranet:20123456`, `vrbo:7001234`, `airbnb:1234567`, `hostaway:27434` (`externalAccountId` is always the platform's own account id; the old Extranet / Vrbo login-id forms resolve until 2027-02-12) — the `provider` and `externalAccountId` of a connection on `GET /v1/connect`, or the account of an `account.*` webhook.
opts = {
  limit: 56, # Integer | How many runs to return, newest first.
  session_id: 'session_id_example' # String | The Connect session ID (capability token).
}

begin
  # List a connection's imports
  result = api_instance.list_connection_imports(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->list_connection_imports: #{e}"
end
```

#### Using the list_connection_imports_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListConnectionImports200Response>, Integer, Hash)> list_connection_imports_with_http_info(id, opts)

```ruby
begin
  # List a connection's imports
  data, status_code, headers = api_instance.list_connection_imports_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListConnectionImports200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->list_connection_imports_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Connection handle &#x60;{provider}:{externalAccountId}&#x60;, e.g. &#x60;booking_extranet:20123456&#x60;, &#x60;vrbo:7001234&#x60;, &#x60;airbnb:1234567&#x60;, &#x60;hostaway:27434&#x60; (&#x60;externalAccountId&#x60; is always the platform&#39;s own account id; the old Extranet / Vrbo login-id forms resolve until 2027-02-12) — the &#x60;provider&#x60; and &#x60;externalAccountId&#x60; of a connection on &#x60;GET /v1/connect&#x60;, or the account of an &#x60;account.*&#x60; webhook. |  |
| **limit** | **Integer** | How many runs to return, newest first. | [optional][default to 20] |
| **session_id** | **String** | The Connect session ID (capability token). | [optional] |

### Return type

[**ListConnectionImports200Response**](ListConnectionImports200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_connection_units

> <ListConnectionUnits200Response> list_connection_units(id, opts)

List a connection's mappable units

The units of a connected account with their current listing, a safe suggestion, and the workspace's listing options. `status: ready` with no units means the account has no properties.  Auth: a Repull API key, or a Connect session token (`sessionId`) while the hosted flow is mapping.  `listing_options` carries only the listings the units already point at (mapped or suggested); `listing_options_total` says how many the workspace has. Search the rest with `GET /v1/connections/{id}/listing-options?q=`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectionsApi.new
id = 'id_example' # String | Connection handle `{channel}:{externalAccountId}`, where `externalAccountId` is the platform's own account id: `booking_extranet:20123456` (the Booking.com account id) or `vrbo:7001234` (the Vrbo account id). The old forms with our login id (`booking_extranet:88`, `vrbo:46`) still resolve until 2027-02-12 and are never returned.
opts = {
  session_id: 'session_id_example' # String | The Connect session ID (capability token).
}

begin
  # List a connection's mappable units
  result = api_instance.list_connection_units(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->list_connection_units: #{e}"
end
```

#### Using the list_connection_units_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListConnectionUnits200Response>, Integer, Hash)> list_connection_units_with_http_info(id, opts)

```ruby
begin
  # List a connection's mappable units
  data, status_code, headers = api_instance.list_connection_units_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListConnectionUnits200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->list_connection_units_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Connection handle &#x60;{channel}:{externalAccountId}&#x60;, where &#x60;externalAccountId&#x60; is the platform&#39;s own account id: &#x60;booking_extranet:20123456&#x60; (the Booking.com account id) or &#x60;vrbo:7001234&#x60; (the Vrbo account id). The old forms with our login id (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still resolve until 2027-02-12 and are never returned. |  |
| **session_id** | **String** | The Connect session ID (capability token). | [optional] |

### Return type

[**ListConnectionUnits200Response**](ListConnectionUnits200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## search_connection_listing_options

> <SearchConnectionListingOptions200Response> search_connection_listing_options(id, opts)

Search listings a unit can be mapped to

Search the workspace's active listings by name, city or id, for a mapping picker. A workspace can hold tens of thousands of listings, so pickers search here as the user types rather than loading them all. Empty `q` returns the first `limit` listings by name.  Auth: a Repull API key, or a Connect session token (`sessionId`) while the hosted flow is mapping.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectionsApi.new
id = 'id_example' # String | Connection handle `{channel}:{externalAccountId}`, where `externalAccountId` is the platform's own account id: `booking_extranet:20123456` (the Booking.com account id) or `vrbo:7001234` (the Vrbo account id). The old forms with our login id (`booking_extranet:88`, `vrbo:46`) still resolve until 2027-02-12 and are never returned.
opts = {
  q: 'q_example', # String | Text to match (name, city or listing id).
  limit: 56, # Integer | 
  session_id: 'session_id_example' # String | 
}

begin
  # Search listings a unit can be mapped to
  result = api_instance.search_connection_listing_options(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->search_connection_listing_options: #{e}"
end
```

#### Using the search_connection_listing_options_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SearchConnectionListingOptions200Response>, Integer, Hash)> search_connection_listing_options_with_http_info(id, opts)

```ruby
begin
  # Search listings a unit can be mapped to
  data, status_code, headers = api_instance.search_connection_listing_options_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SearchConnectionListingOptions200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->search_connection_listing_options_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Connection handle &#x60;{channel}:{externalAccountId}&#x60;, where &#x60;externalAccountId&#x60; is the platform&#39;s own account id: &#x60;booking_extranet:20123456&#x60; (the Booking.com account id) or &#x60;vrbo:7001234&#x60; (the Vrbo account id). The old forms with our login id (&#x60;booking_extranet:88&#x60;, &#x60;vrbo:46&#x60;) still resolve until 2027-02-12 and are never returned. |  |
| **q** | **String** | Text to match (name, city or listing id). | [optional] |
| **limit** | **Integer** |  | [optional][default to 20] |
| **session_id** | **String** |  | [optional] |

### Return type

[**SearchConnectionListingOptions200Response**](SearchConnectionListingOptions200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## start_connection_import

> <StartConnectionImport200Response> start_connection_import(id, opts)

Start or resume an import of a connection

Start an import of a connected account now. Airbnb and PMS connections (Hostaway, Guesty, Smoobu, Tokeet, Cloudbeds, Mews, Lodgify, OwnerRez, Hospitable and the other PMSs Repull connects) take two scopes:  **`full`** — the import that runs when an account is first connected, again. Airbnb: listings with their calendars (pricing and availability), reservations, then payouts, reviews and conversations. PMS: listings, reservations and calendars. For an account that has never fully imported, e.g. a first import that never started or stalled. Returns `409 conflict` once the account has been fully imported (everything keeps syncing on its own after that).  **`listings`** — picks up listings you've added on Airbnb or in your PMS since you connected. Re-reads the connected account's listings now: a new property comes in as a new listing, together with its calendar (pricing and availability), and existing listings are refreshed. On an Airbnb full-access connection Repull is the source of your calendars, so for listings already in Repull the nights Repull holds are kept as they are and only the nights it is missing are filled in from Airbnb (for example, the calendar of a listing that was connected while unlisted on Airbnb); on read-only and messaging connections calendars are re-read from Airbnb. On a PMS connection, when new properties come in, their reservations are imported too. Nothing else is re-imported. The same import runs on its own once a day for every connected Airbnb and PMS account (on a PMS, new properties only), and when an Airbnb host reconnects. A booking on a PMS property Repull has not imported yet also brings that property in at once.  With no body, Repull chooses: `full` for an account that has never fully imported, `listings` otherwise.  New listings obey your plan's active-listing limit: past it they arrive inactive (not billed) and you can activate them with `PATCH /v1/listings/{id}`; on Airbnb an unlisted property also arrives inactive. Activating a listing imports anything it is missing, including its calendar. Existing listings keep their status.  Every scope runs in the background (`202`) and is recorded like any other import: follow it on `GET /v1/connections/{id}/imports` (`importId`, when returned, is its id there) or wait for `account.import.completed`. An import no worker picks up within 10 minutes ends `failed` with reason `did_not_start` (and `account.import.failed`); call this again. A new request also replaces such an import itself (`replacedImportId`).  Airbnb and PMS: returns `409 conflict` while an import of the account is already running, and `409 connection_reauth_required` when the account is disconnected.  **Booking.com Extranet, Vrbo and Expedia: resume an import.** For a `booking_extranet`, `vrbo` or `expedia` connection this resumes the account's unfinished import, or starts one when none has run. The host does not sign in again and no new invite is needed. It is idempotent, so it is safe to call from a button or a retry loop:  - `202`, `status: \"queued\"`: the last import stopped (it completed `partial`, `failed`, or made no progress for an hour) or none ran, and the import is running again. `importId` is the run (the same id as the stalled run when it was resumed in place), and `replacedImportId` is the earlier run it takes over from. - `200`, `status: \"running\"`: an import is running and progressing. Nothing new was started; `importId` is that run. - `200`, `status: \"up_to_date\"`: the latest import finished in full. There is nothing to resume. - `409 connection_reauth_required`: the login is signed out, so only the host can fix it. Send them to the connection's `fixUrl` on `GET /v1/connect`. When Booking.com refuses the Extranet user's sign-in, the error also carries that link as `fixUrl`, and the connection's `action` (`reason: \"reconnect_required\"`).  `scope` is always `full` for these channels (`listings` is for Airbnb and PMS connections). Expedia: the import re-reads the account's properties and imports each property's reservations, conversations and reviews, recorded like every other import — `importId` is the run on `GET /v1/connections/{id}/imports`. An Expedia account whose latest import finished in full is imported again (`202`, a new `importId`) rather than answered `up_to_date`. The same resume is behind the `import_incomplete` action and its `fixUrl` on `GET /v1/connect`. See [Resume an import](https://repull.dev/docs/imports#resume-an-import).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ConnectionsApi.new
id = 'id_example' # String | Connection handle `{provider}:{externalAccountId}`: `airbnb:{hostId}`, `booking_extranet:{accountId}`, `vrbo:{accountId}`, `expedia:{accountId}` or a PMS one such as `hostaway:27434` or `tokeet:1795597184.1653`. Use the `provider` and `externalAccountId` of a connection on `GET /v1/connect`, or the account of an `account.*` webhook. A PMS connection with no `externalAccountId` is addressed by its connection `id`: `{provider}:{id}`, e.g. `smoobu:928`.
opts = {
  start_connection_import_request: Repull::StartConnectionImportRequest.new # StartConnectionImportRequest | 
}

begin
  # Start or resume an import of a connection
  result = api_instance.start_connection_import(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->start_connection_import: #{e}"
end
```

#### Using the start_connection_import_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<StartConnectionImport200Response>, Integer, Hash)> start_connection_import_with_http_info(id, opts)

```ruby
begin
  # Start or resume an import of a connection
  data, status_code, headers = api_instance.start_connection_import_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <StartConnectionImport200Response>
rescue Repull::ApiError => e
  puts "Error when calling ConnectionsApi->start_connection_import_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Connection handle &#x60;{provider}:{externalAccountId}&#x60;: &#x60;airbnb:{hostId}&#x60;, &#x60;booking_extranet:{accountId}&#x60;, &#x60;vrbo:{accountId}&#x60;, &#x60;expedia:{accountId}&#x60; or a PMS one such as &#x60;hostaway:27434&#x60; or &#x60;tokeet:1795597184.1653&#x60;. Use the &#x60;provider&#x60; and &#x60;externalAccountId&#x60; of a connection on &#x60;GET /v1/connect&#x60;, or the account of an &#x60;account.*&#x60; webhook. A PMS connection with no &#x60;externalAccountId&#x60; is addressed by its connection &#x60;id&#x60;: &#x60;{provider}:{id}&#x60;, e.g. &#x60;smoobu:928&#x60;. |  |
| **start_connection_import_request** | [**StartConnectionImportRequest**](StartConnectionImportRequest.md) |  | [optional] |

### Return type

[**StartConnectionImport200Response**](StartConnectionImport200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json

