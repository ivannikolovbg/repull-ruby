# Repull::ListingsApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**create_listing**](ListingsApi.md#create_listing) | **POST** /v1/listings | Create a Repull listing |
| [**create_listing_photo_upload_url**](ListingsApi.md#create_listing_photo_upload_url) | **POST** /v1/listings/{id}/photos/upload-url | Mint a direct-to-storage photo upload URL |
| [**deactivate_listing**](ListingsApi.md#deactivate_listing) | **DELETE** /v1/listings/{id} | Deactivate (exclude) a listing |
| [**delete_listing_photo**](ListingsApi.md#delete_listing_photo) | **DELETE** /v1/listings/{id}/photos | Delete a stored listing photo |
| [**generate_listing_content**](ListingsApi.md#generate_listing_content) | **POST** /v1/listings/{id}/generate-content | AI-generate listing content |
| [**get_listing**](ListingsApi.md#get_listing) | **GET** /v1/listings/{id} | Get a listing |
| [**get_listing_calendar_settings**](ListingsApi.md#get_listing_calendar_settings) | **GET** /v1/listings/{id}/calendar-settings | Get a listing&#39;s calendar settings |
| [**get_listing_calendar_sync**](ListingsApi.md#get_listing_calendar_sync) | **GET** /v1/listings/{id}/calendar-sync | Calendar sync status per channel |
| [**get_listing_ical**](ListingsApi.md#get_listing_ical) | **GET** /v1/listings/{id}/ical | Repull iCal backup feed |
| [**get_listing_markups**](ListingsApi.md#get_listing_markups) | **GET** /v1/listings/{id}/markups | Get a listing&#39;s channel markups |
| [**get_listing_publish_expedia**](ListingsApi.md#get_listing_publish_expedia) | **GET** /v1/listings/{id}/publish/expedia | Follow an Expedia publish |
| [**get_listing_publish_status**](ListingsApi.md#get_listing_publish_status) | **GET** /v1/listings/{id}/publish-status | Per-channel publish status |
| [**get_listing_quality**](ListingsApi.md#get_listing_quality) | **GET** /v1/listings/{id}/quality | Get a listing&#39;s quality on every channel |
| [**get_listing_settings**](ListingsApi.md#get_listing_settings) | **GET** /v1/listings/{id}/settings | Get a listing&#39;s booking settings |
| [**get_vrbo_publish_job**](ListingsApi.md#get_vrbo_publish_job) | **GET** /v1/listings/{id}/publish/vrbo | Progress of a Vrbo listing creation or update |
| [**list_listing_photos**](ListingsApi.md#list_listing_photos) | **GET** /v1/listings/{id}/photos | List a listing&#39;s stored photos |
| [**list_listing_units**](ListingsApi.md#list_listing_units) | **GET** /v1/listings/{id}/units | List a listing&#39;s units |
| [**list_listings**](ListingsApi.md#list_listings) | **GET** /v1/listings | List listings |
| [**publish_listing_expedia**](ListingsApi.md#publish_listing_expedia) | **POST** /v1/listings/{id}/publish/expedia | Publish a listing&#39;s content to Expedia |
| [**publish_listing_tiket**](ListingsApi.md#publish_listing_tiket) | **POST** /v1/listings/{id}/publish/tiket | Publish a listing&#39;s content to tiket.com |
| [**publish_listing_to_airbnb**](ListingsApi.md#publish_listing_to_airbnb) | **POST** /v1/listings/{id}/publish/airbnb | Publish a listing to Airbnb |
| [**publish_listing_to_booking**](ListingsApi.md#publish_listing_to_booking) | **POST** /v1/listings/{id}/publish/booking | Publish a listing to Booking.com |
| [**publish_listing_to_vrbo**](ListingsApi.md#publish_listing_to_vrbo) | **POST** /v1/listings/{id}/publish/vrbo | Create or update a listing on Vrbo |
| [**pull_listing_from_airbnb**](ListingsApi.md#pull_listing_from_airbnb) | **POST** /v1/listings/{id}/pull/airbnb | Refresh a listing from Airbnb |
| [**pull_listing_from_booking**](ListingsApi.md#pull_listing_from_booking) | **POST** /v1/listings/{id}/pull/booking | Refresh a listing from Booking.com |
| [**pull_listing_from_vrbo**](ListingsApi.md#pull_listing_from_vrbo) | **POST** /v1/listings/{id}/pull/vrbo | Refresh a listing from Vrbo |
| [**set_listing_markup**](ListingsApi.md#set_listing_markup) | **PUT** /v1/listings/{id}/markups | Set a listing&#39;s markup on a channel |
| [**set_listings_status**](ListingsApi.md#set_listings_status) | **POST** /v1/listings/status | Activate or deactivate listings in bulk |
| [**take_listing_offline**](ListingsApi.md#take_listing_offline) | **POST** /v1/listings/{id}/offline | Take a listing off the market |
| [**take_listing_online**](ListingsApi.md#take_listing_online) | **POST** /v1/listings/{id}/online | Put a listing back on the market |
| [**update_listing_active**](ListingsApi.md#update_listing_active) | **PATCH** /v1/listings/{id} | Deactivate or reactivate a listing, or set its units (Airbnb multi-unit) |
| [**update_listing_calendar_settings**](ListingsApi.md#update_listing_calendar_settings) | **PATCH** /v1/listings/{id}/calendar-settings | Update a listing&#39;s calendar settings |
| [**update_listing_content**](ListingsApi.md#update_listing_content) | **PUT** /v1/listings/{id}/content | Update canonical listing content |
| [**update_listing_settings**](ListingsApi.md#update_listing_settings) | **PATCH** /v1/listings/{id}/settings | Update a listing&#39;s booking settings |


## create_listing

> <ListingCreateResponse> create_listing(listing_create_request)

Create a Repull listing

Create a new vacation-rental listing under the authenticated workspace. The listing is stored as a canonical Repull listing and can be published to multiple channels (Airbnb, Booking.com) via the publish endpoints.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
listing_create_request = Repull::ListingCreateRequest.new({name: 'Sunset Loft #2'}) # ListingCreateRequest | 

begin
  # Create a Repull listing
  result = api_instance.create_listing(listing_create_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->create_listing: #{e}"
end
```

#### Using the create_listing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingCreateResponse>, Integer, Hash)> create_listing_with_http_info(listing_create_request)

```ruby
begin
  # Create a Repull listing
  data, status_code, headers = api_instance.create_listing_with_http_info(listing_create_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingCreateResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->create_listing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_create_request** | [**ListingCreateRequest**](ListingCreateRequest.md) |  |  |

### Return type

[**ListingCreateResponse**](ListingCreateResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_listing_photo_upload_url

> <ListingPhotoUploadUrlResponse> create_listing_photo_upload_url(id, listing_photo_upload_url_request)

Mint a direct-to-storage photo upload URL

Mints a short-lived signed upload URL + token for a listing photo. **The client PUTs the raw file bytes directly to the returned `uploadUrl` — the file bytes never pass through the Repull API.** This endpoint only mints the URL; do not POST the file itself here, it will not be accepted.  Flow: (1) POST here with `fileName`, `fileType` and `fileSize` (bytes) to get `{ uploadUrl, token, path, publicUrl, expiresIn }`; (2) PUT the raw file bytes to `uploadUrl` from the client; (3) **attach it** — uploading does not put the photo on the listing: send `publicUrl` in `photos` on `PUT /v1/listings/{id}/content` (with `photosMode: \"append\"` to keep existing photos). The response's `nextStep` says the same.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id
listing_photo_upload_url_request = Repull::ListingPhotoUploadUrlRequest.new({file_name: 'living-room.jpg', file_type: 'image/jpeg', file_size: 453631}) # ListingPhotoUploadUrlRequest | 

begin
  # Mint a direct-to-storage photo upload URL
  result = api_instance.create_listing_photo_upload_url(id, listing_photo_upload_url_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->create_listing_photo_upload_url: #{e}"
end
```

#### Using the create_listing_photo_upload_url_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingPhotoUploadUrlResponse>, Integer, Hash)> create_listing_photo_upload_url_with_http_info(id, listing_photo_upload_url_request)

```ruby
begin
  # Mint a direct-to-storage photo upload URL
  data, status_code, headers = api_instance.create_listing_photo_upload_url_with_http_info(id, listing_photo_upload_url_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingPhotoUploadUrlResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->create_listing_photo_upload_url_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id |  |
| **listing_photo_upload_url_request** | [**ListingPhotoUploadUrlRequest**](ListingPhotoUploadUrlRequest.md) |  |  |

### Return type

[**ListingPhotoUploadUrlResponse**](ListingPhotoUploadUrlResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## deactivate_listing

> <ListingActiveResponse> deactivate_listing(id)

Deactivate (exclude) a listing

Deactivate a listing — sets it inactive and excludes it from Repull. This is a **soft** operation: the listing row is KEPT (never hard-deleted) and the upstream channel (Airbnb / Hospitable / Booking.com) is NEVER touched. Repull only mutates its own copy.  Equivalent to `PATCH /v1/listings/{id}` with `{ \"active\": false }`. It is the self-serve way to choose which listings count toward your plan. To bring a listing back, use `PATCH` with `{ \"active\": true }`.  Idempotent: deactivating an already-inactive listing returns 200.  To deactivate many listings at once, use `POST /v1/listings/status` with `{ \"active\": false }`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id

begin
  # Deactivate (exclude) a listing
  result = api_instance.deactivate_listing(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->deactivate_listing: #{e}"
end
```

#### Using the deactivate_listing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingActiveResponse>, Integer, Hash)> deactivate_listing_with_http_info(id)

```ruby
begin
  # Deactivate (exclude) a listing
  data, status_code, headers = api_instance.deactivate_listing_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingActiveResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->deactivate_listing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id |  |

### Return type

[**ListingActiveResponse**](ListingActiveResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## delete_listing_photo

> <ListingPhotoDeleteResponse> delete_listing_photo(id, listing_photo_delete_request)

Delete a stored listing photo

Deletes a single stored photo by its storage `path` (as returned by `GET /v1/listings/{id}/photos` or `POST /v1/listings/{id}/photos/upload-url`).  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id
listing_photo_delete_request = Repull::ListingPhotoDeleteRequest.new({path: 'path_example'}) # ListingPhotoDeleteRequest | 

begin
  # Delete a stored listing photo
  result = api_instance.delete_listing_photo(id, listing_photo_delete_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->delete_listing_photo: #{e}"
end
```

#### Using the delete_listing_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingPhotoDeleteResponse>, Integer, Hash)> delete_listing_photo_with_http_info(id, listing_photo_delete_request)

```ruby
begin
  # Delete a stored listing photo
  data, status_code, headers = api_instance.delete_listing_photo_with_http_info(id, listing_photo_delete_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingPhotoDeleteResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->delete_listing_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id |  |
| **listing_photo_delete_request** | [**ListingPhotoDeleteRequest**](ListingPhotoDeleteRequest.md) |  |  |

### Return type

[**ListingPhotoDeleteResponse**](ListingPhotoDeleteResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## generate_listing_content

> <ListingGenerateContentResponse> generate_listing_content(id, opts)

AI-generate listing content

Generate guest-facing copy (title, summary, description, amenities, etc.) for a listing using Repull AI. When `photos` are provided the vision model is used for photo-grounded copy. Persists into the listing by default.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | 
opts = {
  listing_generate_content_request: Repull::ListingGenerateContentRequest.new # ListingGenerateContentRequest | 
}

begin
  # AI-generate listing content
  result = api_instance.generate_listing_content(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->generate_listing_content: #{e}"
end
```

#### Using the generate_listing_content_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingGenerateContentResponse>, Integer, Hash)> generate_listing_content_with_http_info(id, opts)

```ruby
begin
  # AI-generate listing content
  data, status_code, headers = api_instance.generate_listing_content_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingGenerateContentResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->generate_listing_content_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** |  |  |
| **listing_generate_content_request** | [**ListingGenerateContentRequest**](ListingGenerateContentRequest.md) |  | [optional] |

### Return type

[**ListingGenerateContentResponse**](ListingGenerateContentResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## get_listing

> <GetListing200Response> get_listing(id, opts)

Get a listing

Fetch a single listing by id. Returns the same shape as one element of the `GET /v1/listings` response, so you can bind the result to the same model. Cross-tenant access (a listing that belongs to a different workspace) returns 404 — never 403, never reveals the listing's existence.  **Optional expansions:** Pass `?include=amenities` to enrich the response with the listing's amenity rows (`[]` when the listing has none). Pass `?include=content` for the rich content slab (summary, description, space, house rules, etc. — sourced from `listings_descriptions` for the `en` locale; `null` when no row is stored). Pass `?include=details` for the structural slab (bedrooms, bathrooms, person capacity, check-in window, wifi, house manual, etc.; `null` when no row is stored). Pass `?include=rooms` for rooms and beds, `policies` for cancellation, house rules, check-in/out and guest rules, `rules` for stay rules (min/max nights, booking window, notice, preparation time), `pricing` for standing prices and discounts, `fees` and `taxes` for every fee and tax in one shape whatever channel or PMS the listing comes from, and `photos`. Combine comma-separated, e.g. `?include=content,details,rooms,policies,pricing,fees,taxes`. The default response stays lean; consumers must opt in.  **Airbnb listings:** a section the listing has no copy of its own for (an imported listing that was never pulled) is filled from its Airbnb copy — the same values `GET /v1/channels/airbnb/listings/{id}/details`, `/descriptions`, `/rooms`, `/photos`, `/booking-settings` and `/pricing` return — in the same shape as any other listing. `POST /v1/listings/{id}/pull/airbnb` makes it the listing's own copy. Airbnb listings also carry `airbnbStanding` (Guest Favorite, quality score, Superhost) and `airbnbAccess.accounts[].isSuperhost`.  **Channel listing ids:** `{id}` is the Repull listing id. A channel's own listing id (e.g. an Airbnb listing number) returns `422 invalid_params`; when it is one of this workspace's listings, `message` names its Repull id and `did_you_mean` is the same path with that id.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id
opts = {
  x_schema: 'my-app-schema', # String | Apply a custom or built-in schema to transform the response. Built-in: `native` (default), `calry`, `calry-v1`. Custom: any schema name created via `POST /v1/schema/custom`. Unknown / inactive schema names fall back to `native`.
  include: 'content,details' # String | Comma-separated optional expansions. Currently supported: `amenities`, `content`, `details`, `rooms`, `policies`, `rules`, `pricing`, `fees`, `taxes`, `photos`. Unknown values return 422 with a `valid_values` envelope.
}

begin
  # Get a listing
  result = api_instance.get_listing(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing: #{e}"
end
```

#### Using the get_listing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetListing200Response>, Integer, Hash)> get_listing_with_http_info(id, opts)

```ruby
begin
  # Get a listing
  data, status_code, headers = api_instance.get_listing_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetListing200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id |  |
| **x_schema** | **String** | Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;. | [optional] |
| **include** | **String** | Comma-separated optional expansions. Currently supported: &#x60;amenities&#x60;, &#x60;content&#x60;, &#x60;details&#x60;, &#x60;rooms&#x60;, &#x60;policies&#x60;, &#x60;rules&#x60;, &#x60;pricing&#x60;, &#x60;fees&#x60;, &#x60;taxes&#x60;, &#x60;photos&#x60;. Unknown values return 422 with a &#x60;valid_values&#x60; envelope. | [optional] |

### Return type

[**GetListing200Response**](GetListing200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_calendar_settings

> <GetListingCalendarSettings200Response> get_listing_calendar_settings(id)

Get a listing's calendar settings

The rules every date of the listing follows unless the date sets its own: default minimum and maximum stay, advance notice, booking window, preparation time, the weekdays a stay may start or end on, and minimum stay by weekday. These are Airbnb's per-listing rules, read from Repull's stored copy (refreshed by the Airbnb sync and by every `PATCH`). Replaces `GET /v1/channels/airbnb/listings/{id}/availability` without dates (`rules`).  A listing that is not on Airbnb returns `422 channel_not_supported`. Returns `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.

begin
  # Get a listing's calendar settings
  result = api_instance.get_listing_calendar_settings(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_calendar_settings: #{e}"
end
```

#### Using the get_listing_calendar_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetListingCalendarSettings200Response>, Integer, Hash)> get_listing_calendar_settings_with_http_info(id)

```ruby
begin
  # Get a listing's calendar settings
  data, status_code, headers = api_instance.get_listing_calendar_settings_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetListingCalendarSettings200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_calendar_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |

### Return type

[**GetListingCalendarSettings200Response**](GetListingCalendarSettings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_calendar_sync

> <GetListingCalendarSync200Response> get_listing_calendar_sync(id)

Calendar sync status per channel

Is this listing's calendar — prices, minimum stays, availability — actually on every channel it is connected to, and if not, which nights and why. One shape for every channel.  Every push records each night's outcome per channel; a night the channel does not show as sent is listed in `problems` with the channel's own reason (a price the channel still shows differently, a block it refused, a unit that is not live, a night held by a booking or an imported calendar). A later successful push clears it.  **VRBO** pushes run through a paced queue — VRBO accepts about 90 calendar writes a minute per account, and only what differs on VRBO is sent — so the `vrbo` entry adds `queue`: whether a push is waiting or running now, and what the last one did (prices and minimum stays changed, blocks, calls, nights still differing).  Future nights only. `problems` lists up to 100 nights per channel; `nightsWithProblems` is always the full count.  An Airbnb listing whose calendar was never imported from Airbnb (for example, it was connected while unlisted on Airbnb) reads `never_synced` with `lastSyncAt: null` — never `in_sync`, because nights Repull does not hold cannot be in sync. Activating the listing imports its calendar; so does `POST /v1/connections/{id}/imports` with `scope: \"listings\"`.  Returns `403 listing_inactive` for an inactive listing.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.

begin
  # Calendar sync status per channel
  result = api_instance.get_listing_calendar_sync(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_calendar_sync: #{e}"
end
```

#### Using the get_listing_calendar_sync_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetListingCalendarSync200Response>, Integer, Hash)> get_listing_calendar_sync_with_http_info(id)

```ruby
begin
  # Calendar sync status per channel
  data, status_code, headers = api_instance.get_listing_calendar_sync_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetListingCalendarSync200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_calendar_sync_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |

### Return type

[**GetListingCalendarSync200Response**](GetListingCalendarSync200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_ical

> <GetListingIcal200Response> get_listing_ical(id)

Repull iCal backup feed

The listing's Repull iCal backup feed: an iCal calendar named \"Repull\" with the listing's bookings and blocks as all-day events, at an unguessable address on `api.repull.dev` (created on first request, one per listing). Channels that import iCal close those nights from it on their own schedule — availability only, never prices.  **Vrbo:** Repull imports this feed into every calendar-synced Vrbo unit by itself, as a backup for the direct calendar push, and removes other tools' imported feeds while Repull is the unit's master calendar. `vrbo` says, per unit, whether Vrbo imports it (as last checked, once a day). When `status` is `failed`, ask the host to add `url` in Vrbo → Calendar → Import calendar, named \"Repull\". Changes arrive as `listing.ical_feed_changed`.  The address is a credential: anyone with it can read the listing's booked dates (no guest details). Returns `403 listing_inactive` for an inactive listing.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.

begin
  # Repull iCal backup feed
  result = api_instance.get_listing_ical(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_ical: #{e}"
end
```

#### Using the get_listing_ical_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetListingIcal200Response>, Integer, Hash)> get_listing_ical_with_http_info(id)

```ruby
begin
  # Repull iCal backup feed
  data, status_code, headers = api_instance.get_listing_ical_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetListingIcal200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_ical_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |

### Return type

[**GetListingIcal200Response**](GetListingIcal200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_markups

> <GetListingMarkups200Response> get_listing_markups(id)

Get a listing's channel markups

The markup each channel adds to this listing's price, with the listing's `currency`, each channel's `channelCurrency` and its `fx` setting.  A listing's price on a channel is its own nightly price plus the channel's markup: a $200 night with a 35% Airbnb markup is sent to Airbnb as $270. The calendar keeps the listing's own price (`GET /v1/availability/{propertyId}` returns it); the markup is added only when a price is sent to the channel.  - **Airbnb** — one markup per listing. - **Vrbo** — one markup per listing, like Airbnb. Listings on the same Vrbo account each keep their own (one can be -2% and another +5%). Prices reach Vrbo through its calendar queue. - **Booking.com** — one markup per **property**, shared by every listing priced through it (`listingIds` names them).  Returns `404 not_found` for a listing that does not exist or is not in this workspace, and `403 listing_inactive` for an inactive one.  ## Currencies (FX conversion)  A channel reads every price in **its own currency** — Booking.com ignores any currency sent with a price. When the listing's `currency` and a channel's `channelCurrency` differ, no price is sent to that channel unless FX conversion is on for this listing and channel: a price write answers `422 currency_mismatch` for those dates, and availability and restrictions are still sent. Nothing is converted automatically.  Turn it on with `fx`: `{ \"channel\": \"booking\", \"fx\": { \"enabled\": true, \"markupPct\": 2 } }`. Prices are then converted when they are sent, with the day's ECB euro reference rate (cached daily), plus `markupPct` (0-20, default 0) on top; each push reports `currency`, `sourceCurrency`, `fxRate`, `fxRateDate` and `fxMarkupPct`. With no rate for the pair (the ECB publishes about 30 currencies — not, e.g., TND, MAD or UAH), prices are refused with `422 currency_conversion_unavailable`, never sent wrong. `fx` belongs to the listing + channel (on Booking.com too, unlike the markup). Saving it re-sends nothing: send the prices again. `channelCurrency` is `null` where the channel's currency is not known (e.g. Vrbo); those channels are not guarded. See https://repull.dev/docs/currencies.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 'id_example' # String | Repull listing id.

begin
  # Get a listing's channel markups
  result = api_instance.get_listing_markups(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_markups: #{e}"
end
```

#### Using the get_listing_markups_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetListingMarkups200Response>, Integer, Hash)> get_listing_markups_with_http_info(id)

```ruby
begin
  # Get a listing's channel markups
  data, status_code, headers = api_instance.get_listing_markups_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetListingMarkups200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_markups_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id. |  |

### Return type

[**GetListingMarkups200Response**](GetListingMarkups200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_publish_expedia

> Hash&lt;String, Object&gt; get_listing_publish_expedia(id, publish_id, opts)

Follow an Expedia publish

Each job of a publish (`steps`) and, with `refreshJobId` (a finished `POST /v1/channels/expedia/properties/{propertyId}/refresh`), the field-by-field read-back of what Partner Central holds against what was sent.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.
publish_id = 'publish_id_example' # String | `result.publishId` from the POST.
opts = {
  refresh_job_id: 'refresh_job_id_example' # String | A finished property refresh job, for the read-back.
}

begin
  # Follow an Expedia publish
  result = api_instance.get_listing_publish_expedia(id, publish_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_publish_expedia: #{e}"
end
```

#### Using the get_listing_publish_expedia_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(Hash&lt;String, Object&gt;, Integer, Hash)> get_listing_publish_expedia_with_http_info(id, publish_id, opts)

```ruby
begin
  # Follow an Expedia publish
  data, status_code, headers = api_instance.get_listing_publish_expedia_with_http_info(id, publish_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => Hash&lt;String, Object&gt;
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_publish_expedia_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |
| **publish_id** | **String** | &#x60;result.publishId&#x60; from the POST. |  |
| **refresh_job_id** | **String** | A finished property refresh job, for the read-back. | [optional] |

### Return type

**Hash&lt;String, Object&gt;**

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_publish_status

> <ListingPublishStatusResponse> get_listing_publish_status(id)

Per-channel publish status

Returns connection state and sync activity per channel. `channels` is sync activity (empty until first push). `connections` is connection state (populated as soon as a channel is linked). Recommended polling cadence: at most once per 30s per listing — for bulk views, prefer `GET /v1/listings` and filter client-side.  **When a push fails, this endpoint says why.** `channels[].pushError` carries the channel's own reason for the last failed push, verbatim — `\"Links and contact info can't be shared\"`, `\"Check-in start time must be before end time\"`, `\"property_type_group must be one of […]\"`. It is free text written by the channel, so render it next to the retry button rather than parsing it. `null` when the last push succeeded or none has run; pair it with `pushStatus` to tell those two apart.  **It also says what you will not be allowed to change.** The `airbnb` entry in `connections` carries `lockedFields` — attributes Airbnb has locked on this listing. Airbnb does not refuse a write to one: it answers 200, reports the field as locked, and applies nothing, so a locked write is indistinguishable from a successful one unless you looked first. Read it before you let someone edit. Airbnb-only; no other channel has the concept, and no other entry carries the field.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | 

begin
  # Per-channel publish status
  result = api_instance.get_listing_publish_status(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_publish_status: #{e}"
end
```

#### Using the get_listing_publish_status_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingPublishStatusResponse>, Integer, Hash)> get_listing_publish_status_with_http_info(id)

```ruby
begin
  # Per-channel publish status
  data, status_code, headers = api_instance.get_listing_publish_status_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingPublishStatusResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_publish_status_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** |  |  |

### Return type

[**ListingPublishStatusResponse**](ListingPublishStatusResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_quality

> <GetListingQuality200Response> get_listing_quality(id, opts)

Get a listing's quality on every channel

The listing's quality on each channel it is connected to — Airbnb, Booking.com and Expedia — in one call. Each channel's entry is exactly what that channel's own quality route answers (`GET /v1/channels/airbnb/listings/{id}/quality`, `GET /v1/channels/booking/listings/{id}/quality`, `GET /v1/channels/expedia/listings/{id}/quality`), with a `status`.  A channel the listing is connected to is never left out: when it cannot be read its entry is `status: \"unavailable\"` with the channel's error (code, message, fix) and the HTTP status it answered with. Expedia's read is a Partner Central job: when it is still running its entry is `status: \"pending\"` with `jobId` and `poll` (`?wait=false` queues it and answers at once). Channels the listing is not on are listed in `notConnected`. Vrbo has no quality read.  Returns `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.
opts = {
  hotel_id: 'hotel_id_example', # String | Booking.com hotel id, when the listing is published under more than one Booking.com property.
  type: 'all', # String | Airbnb's slice, as on `GET /v1/channels/airbnb/listings/{id}/quality`. `stats` and `all` add the Airbnb entry's `host` (host-account monthly quality stats).
  wait: true # Boolean | `false`: queue Expedia's Partner Central read and answer at once (its entry is then `pending`).
}

begin
  # Get a listing's quality on every channel
  result = api_instance.get_listing_quality(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_quality: #{e}"
end
```

#### Using the get_listing_quality_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetListingQuality200Response>, Integer, Hash)> get_listing_quality_with_http_info(id, opts)

```ruby
begin
  # Get a listing's quality on every channel
  data, status_code, headers = api_instance.get_listing_quality_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetListingQuality200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_quality_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |
| **hotel_id** | **String** | Booking.com hotel id, when the listing is published under more than one Booking.com property. | [optional] |
| **type** | **String** | Airbnb&#39;s slice, as on &#x60;GET /v1/channels/airbnb/listings/{id}/quality&#x60;. &#x60;stats&#x60; and &#x60;all&#x60; add the Airbnb entry&#39;s &#x60;host&#x60; (host-account monthly quality stats). | [optional][default to &#39;all&#39;] |
| **wait** | **Boolean** | &#x60;false&#x60;: queue Expedia&#39;s Partner Central read and answer at once (its entry is then &#x60;pending&#x60;). | [optional] |

### Return type

[**GetListingQuality200Response**](GetListingQuality200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_settings

> <GetListingSettings200Response> get_listing_settings(id)

Get a listing's booking settings

A listing's booking settings on every channel it is connected to: advance notice, booking window, Instant Book, preparation time, check-in, check-out and the same-day booking cut-off (`sameDayCutoff`).  `settings` holds the listing's own values. `channels.<channel>` gives, per setting, the value the channel has (`value`), whether this endpoint can change it there (`supported`), and where it comes from (`source`): `listing` (the listing's own value), `channel` (a value set for that channel only) or `channel_default` (nothing set — the channel keeps its own, for example what was set in the Booking.com Extranet).  Values are Repull's stored copies — Airbnb's synced settings, and the Booking.com advance booking window Repull sends — so the call is fast. Expedia's check-in, check-out and same-day booking cut-off are read from Partner Central (the property's) and kept for 10 minutes, so the first read of a property can take up to about 25 seconds; when Partner Central does not answer in time they read `null`. For Booking.com, `lastPushedAt` and `lastPushError` say whether the window reached every Booking.com room.  Returns `403 listing_inactive` when the listing is inactive, `404` when it is not in this workspace.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = '12345' # String | Repull listing id (numeric string).

begin
  # Get a listing's booking settings
  result = api_instance.get_listing_settings(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_settings: #{e}"
end
```

#### Using the get_listing_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetListingSettings200Response>, Integer, Hash)> get_listing_settings_with_http_info(id)

```ruby
begin
  # Get a listing's booking settings
  data, status_code, headers = api_instance.get_listing_settings_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetListingSettings200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_listing_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |

### Return type

[**GetListingSettings200Response**](GetListingSettings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_vrbo_publish_job

> <GetVrboPublishJob200Response> get_vrbo_publish_job(id, opts)

Progress of a Vrbo listing creation or update

For a push onto an existing Vrbo listing (`vrbo_push_…` job): each section with its status, Vrbo's refusals and what Vrbo stored; pushes are kept for a day. For a creation: each step Vrbo has finished, Vrbo's reason when it failed, the new Vrbo listing number once published, and photos Vrbo's review refused. When Vrbo has published the listing, this read links the new unit to the listing with calendar sync on and queues the whole calendar — poll until `linked` is true. A job is remembered while it runs and for a while after; an unknown job is `404` (publish again to resume).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id
opts = {
  job_id: 'job_id_example' # String | `job.jobId` from the POST. Leave it out to get the listing's latest creation, including one re-run after a failure, whose job id differs from the one you started (`404` when the listing was never sent to Vrbo). A push (`vrbo_push_…`) always needs its `jobId`.
}

begin
  # Progress of a Vrbo listing creation or update
  result = api_instance.get_vrbo_publish_job(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_vrbo_publish_job: #{e}"
end
```

#### Using the get_vrbo_publish_job_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetVrboPublishJob200Response>, Integer, Hash)> get_vrbo_publish_job_with_http_info(id, opts)

```ruby
begin
  # Progress of a Vrbo listing creation or update
  data, status_code, headers = api_instance.get_vrbo_publish_job_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetVrboPublishJob200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->get_vrbo_publish_job_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id |  |
| **job_id** | **String** | &#x60;job.jobId&#x60; from the POST. Leave it out to get the listing&#39;s latest creation, including one re-run after a failure, whose job id differs from the one you started (&#x60;404&#x60; when the listing was never sent to Vrbo). A push (&#x60;vrbo_push_…&#x60;) always needs its &#x60;jobId&#x60;. | [optional] |

### Return type

[**GetVrboPublishJob200Response**](GetVrboPublishJob200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_listing_photos

> <ListingPhotosResponse> list_listing_photos(id)

List a listing's stored photos

Returns the photo set currently stored for this listing.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id

begin
  # List a listing's stored photos
  result = api_instance.list_listing_photos(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->list_listing_photos: #{e}"
end
```

#### Using the list_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingPhotosResponse>, Integer, Hash)> list_listing_photos_with_http_info(id)

```ruby
begin
  # List a listing's stored photos
  data, status_code, headers = api_instance.list_listing_photos_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingPhotosResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->list_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id |  |

### Return type

[**ListingPhotosResponse**](ListingPhotosResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_listing_units

> <ListListingUnits200Response> list_listing_units(id)

List a listing's units

The units under a listing.  - **Hotel-model PMS (Mews, Cloudbeds):** the listing is a room type and these are its physical rooms. Prices, restrictions and availability are set on the room type, and each reservation is assigned one of these rooms (`reservation.unit.id`). A room can belong to more than one room type. - **Guesty multi-unit listing:** the listing is the parent channels sell, and these are its units. Each unit is also a listing of its own (`listingId`), with its own calendar and stays; a stay on a unit carries `reservation.unit`.  Which unit is free on which night: `units` per day on `GET /v1/availability/{propertyId}`. Any other listing is a single home, which is its own unit, and returns an empty list.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Listing id.

begin
  # List a listing's units
  result = api_instance.list_listing_units(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->list_listing_units: #{e}"
end
```

#### Using the list_listing_units_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListListingUnits200Response>, Integer, Hash)> list_listing_units_with_http_info(id)

```ruby
begin
  # List a listing's units
  data, status_code, headers = api_instance.list_listing_units_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListListingUnits200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->list_listing_units_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing id. |  |

### Return type

[**ListListingUnits200Response**](ListListingUnits200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_listings

> <ListingListResponse> list_listings(opts)

List listings

Cursor-paginated list of listings owned by the authenticated workspace. Use `pagination.nextCursor` from one response as the `cursor` query param of the next request to walk the full set. `?offset=` is also accepted as a first-class alias for shallow paging (0..10000) — see the `offset` parameter below. Mutually exclusive with `cursor`. Filters: `q` (substring on name/street/city), `status`, `channel`.  **Optional expansions:** Pass `?include=content` to enrich each row with the rich content slab (summary, description, space, house rules, etc. — sourced from `listings_descriptions` for the `en` locale). Pass `?include=details` for the structural slab (bedrooms, bathrooms, person capacity, check-in window, wifi, house manual, etc.). For an Airbnb listing that has no content of its own yet (imported, never pulled), these and `rooms`, `policies`, `rules`, `pricing`, `photos` are filled from its Airbnb copy, in the same shape. Both default to `null` per row when neither copy has them — distinct from the field being absent (which signals the expansion was not requested). Pass `?include=thumbnail` to guarantee `thumbnailUrl` on every returned row — including the reduced inactive ones. Pass `rooms`, `policies`, `rules`, `pricing`, `fees`, `taxes` or `photos` for the same sections as `GET /v1/listings/{id}`, loaded for the whole page in one go. Combine comma-separated, e.g. `?include=content,thumbnail`. The default response stays lean; consumers must opt in.  **Inactive listings:** by default only active listings are returned. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated (activating it imports anything it is missing, including its calendar), so when `status` asks for inactive ones they carry only `id`, `name`, `status` and `channels` — enough to choose what to activate with `PATCH /v1/listings/{id}`. The `content` and `details` expansions are not applied to them. `?include=thumbnail` is the one exception: it adds `thumbnailUrl` to an inactive row so a single request can render an active/inactive selection screen with pictures, instead of one follow-up call per listing (which an inactive listing would answer with `403 listing_inactive` anyway).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
opts = {
  x_schema: 'my-app-schema', # String | Apply a custom or built-in schema to transform the response. Built-in: `native` (default), `calry`, `calry-v1`. Custom: any schema name created via `POST /v1/schema/custom`. Unknown / inactive schema names fall back to `native`.
  cursor: 'cursor_example', # String | Opaque cursor returned in the previous response's `pagination.nextCursor`. Omit to fetch the first page.
  offset: 56, # Integer | First-class alias for cursor-based pagination. Mutually exclusive with `cursor` — passing both returns 422. Accepts integers in `[0, 10000]`; deeper walks must use `cursor` (constant per-page cost). The response always includes `pagination.nextCursor` so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying.
  limit: 56, # Integer | Max items per page. Hard cap is 100.
  q: 'q_example', # String | Case-insensitive substring search on name, street, or city.
  status: 'active', # String | Filter by listing status. Defaults to `active`. Pass `inactive` to list the listings you can activate, `archived` for archived ones, or `all` for every status. Inactive listings are returned with identity fields only — `id`, `name`, `status`, `inactiveReason` (`plan_limit`, `unlisted_on_airbnb` or `deactivated`), `address.city` and `channels` — and never with the street, `content` or `details`; activate one to see the rest. The only field you can add to an inactive row is `thumbnailUrl`, via `?include=thumbnail`.
  channel: 'airbnb', # String | Restrict to listings published on the given channel (`airbnb`, `booking`, `vrbo`, etc.). Joins through `listing_platform_links` and matches active links only.
  guest_favorite: true, # Boolean | Airbnb Guest Favorite: `true` returns only listings Airbnb marks as a Guest Favorite (`airbnbStanding.isGuestFavorite: true`), `false` only those Airbnb says are not. Listings Airbnb has not rated (`null`) and listings without Airbnb match neither. Pagination and `total` count the filtered set.
  include: 'content,thumbnail' # String | Comma-separated optional expansions. Currently supported: `content`, `details`, `thumbnail`, `rooms`, `policies`, `rules`, `pricing`, `fees`, `taxes`, `photos` (the last seven are described on `GET /v1/listings/{id}`; read for the whole page at once). `thumbnail` guarantees `thumbnailUrl` on every row and is the only expansion that applies to inactive listings. Unknown values return 422 with a `valid_values` envelope. (Note: `amenities` is not yet supported on the list endpoint — use the detail endpoint to fetch amenity rows for a single listing.)
}

begin
  # List listings
  result = api_instance.list_listings(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->list_listings: #{e}"
end
```

#### Using the list_listings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingListResponse>, Integer, Hash)> list_listings_with_http_info(opts)

```ruby
begin
  # List listings
  data, status_code, headers = api_instance.list_listings_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingListResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->list_listings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **x_schema** | **String** | Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;. | [optional] |
| **cursor** | **String** | Opaque cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page. | [optional] |
| **offset** | **Integer** | First-class alias for cursor-based pagination. Mutually exclusive with &#x60;cursor&#x60; — passing both returns 422. Accepts integers in &#x60;[0, 10000]&#x60;; deeper walks must use &#x60;cursor&#x60; (constant per-page cost). The response always includes &#x60;pagination.nextCursor&#x60; so consumers can switch from offset → cursor mid-walk for deep pagination without re-keying. | [optional][default to 0] |
| **limit** | **Integer** | Max items per page. Hard cap is 100. | [optional][default to 20] |
| **q** | **String** | Case-insensitive substring search on name, street, or city. | [optional] |
| **status** | **String** | Filter by listing status. Defaults to &#x60;active&#x60;. Pass &#x60;inactive&#x60; to list the listings you can activate, &#x60;archived&#x60; for archived ones, or &#x60;all&#x60; for every status. Inactive listings are returned with identity fields only — &#x60;id&#x60;, &#x60;name&#x60;, &#x60;status&#x60;, &#x60;inactiveReason&#x60; (&#x60;plan_limit&#x60;, &#x60;unlisted_on_airbnb&#x60; or &#x60;deactivated&#x60;), &#x60;address.city&#x60; and &#x60;channels&#x60; — and never with the street, &#x60;content&#x60; or &#x60;details&#x60;; activate one to see the rest. The only field you can add to an inactive row is &#x60;thumbnailUrl&#x60;, via &#x60;?include&#x3D;thumbnail&#x60;. | [optional][default to &#39;active&#39;] |
| **channel** | **String** | Restrict to listings published on the given channel (&#x60;airbnb&#x60;, &#x60;booking&#x60;, &#x60;vrbo&#x60;, etc.). Joins through &#x60;listing_platform_links&#x60; and matches active links only. | [optional] |
| **guest_favorite** | **Boolean** | Airbnb Guest Favorite: &#x60;true&#x60; returns only listings Airbnb marks as a Guest Favorite (&#x60;airbnbStanding.isGuestFavorite: true&#x60;), &#x60;false&#x60; only those Airbnb says are not. Listings Airbnb has not rated (&#x60;null&#x60;) and listings without Airbnb match neither. Pagination and &#x60;total&#x60; count the filtered set. | [optional] |
| **include** | **String** | Comma-separated optional expansions. Currently supported: &#x60;content&#x60;, &#x60;details&#x60;, &#x60;thumbnail&#x60;, &#x60;rooms&#x60;, &#x60;policies&#x60;, &#x60;rules&#x60;, &#x60;pricing&#x60;, &#x60;fees&#x60;, &#x60;taxes&#x60;, &#x60;photos&#x60; (the last seven are described on &#x60;GET /v1/listings/{id}&#x60;; read for the whole page at once). &#x60;thumbnail&#x60; guarantees &#x60;thumbnailUrl&#x60; on every row and is the only expansion that applies to inactive listings. Unknown values return 422 with a &#x60;valid_values&#x60; envelope. (Note: &#x60;amenities&#x60; is not yet supported on the list endpoint — use the detail endpoint to fetch amenity rows for a single listing.) | [optional] |

### Return type

[**ListingListResponse**](ListingListResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## publish_listing_expedia

> Hash&lt;String, Object&gt; publish_listing_expedia(id, opts)

Publish a listing's content to Expedia

Send the listing's content to Expedia Partner Central (counterpart of `POST /v1/listings/{id}/publish/vrbo`).  With `propertyId` the listing fills that property: a room type is created (or `roomTypeId` updated), check-in/out and policies, photos, and the listing is mapped as one of the room type's units. Without it a property is created (Partner Central takes properties with 2+ units; send `units`, `legalEntity` and `tax`).  `dryRun: true` returns what would be sent and what is `missing`, sending nothing. Otherwise the writes run as Partner Central jobs: `202` with `result.publishId` and `result.jobs`; follow them with `GET` and `?publishId=`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.
opts = {
  publish_listing_expedia_request: Repull::PublishListingExpediaRequest.new # PublishListingExpediaRequest | 
}

begin
  # Publish a listing's content to Expedia
  result = api_instance.publish_listing_expedia(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_expedia: #{e}"
end
```

#### Using the publish_listing_expedia_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(Hash&lt;String, Object&gt;, Integer, Hash)> publish_listing_expedia_with_http_info(id, opts)

```ruby
begin
  # Publish a listing's content to Expedia
  data, status_code, headers = api_instance.publish_listing_expedia_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => Hash&lt;String, Object&gt;
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_expedia_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |
| **publish_listing_expedia_request** | [**PublishListingExpediaRequest**](PublishListingExpediaRequest.md) |  | [optional] |

### Return type

**Hash&lt;String, Object&gt;**

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## publish_listing_tiket

> <ListingPublishTiketResponse> publish_listing_tiket(id, opts)

Publish a listing's content to tiket.com

Send the listing's content to tiket.com (counterpart of `POST /v1/listings/{id}/publish/booking`): room content (name, occupancy, beds, facilities, photos, description), rate-plan policies and — for a property Repull created — the property content. The result lists each section that landed (`sections`) and each that did not, with tiket.com's reason (`errors`).  tiket.com only accepts content once it has linked Repull's codes to the property: true for a property Repull created, and for an existing property after `POST /v1/channels/tiket/setup` `request-content-mapping`. Until then the call returns `409 tiket_content_not_mapped`. Prices and availability are not content: they are sent automatically, or with `POST /v1/channels/tiket/sync`.  A listing mapped on more than one tiket.com property takes `hotelId`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.
opts = {
  publish_listing_tiket_request: Repull::PublishListingTiketRequest.new # PublishListingTiketRequest | 
}

begin
  # Publish a listing's content to tiket.com
  result = api_instance.publish_listing_tiket(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_tiket: #{e}"
end
```

#### Using the publish_listing_tiket_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingPublishTiketResponse>, Integer, Hash)> publish_listing_tiket_with_http_info(id, opts)

```ruby
begin
  # Publish a listing's content to tiket.com
  data, status_code, headers = api_instance.publish_listing_tiket_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingPublishTiketResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_tiket_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |
| **publish_listing_tiket_request** | [**PublishListingTiketRequest**](PublishListingTiketRequest.md) |  | [optional] |

### Return type

[**ListingPublishTiketResponse**](ListingPublishTiketResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## publish_listing_to_airbnb

> <ListingPublishAirbnbResponse> publish_listing_to_airbnb(id, opts)

Publish a listing to Airbnb

Push a Repull listing's canonical content to Airbnb. Pass `airbnbConnectionId` to update an already-mapped Airbnb listing, or `hostId` to create a brand-new Airbnb listing under that host.  **A publish is not one call to Airbnb.** It is up to eight independent ones — details, description, amenities, rooms, policies, photos, pricing, checkout_tasks — and each can fail on its own. `result.published` is true only when every attempted section landed; `result.sections` lists the ones that did and `result.errors[]` carries Airbnb's own reason, per section, for the ones that did not. **A partial publish is normal and is not rolled back**: what succeeded stays applied. Publish again once you have fixed the failing sections — a re-publish of an unchanged section is harmless.  `result.live` is a different question from `result.published`. `published` is about CONTENT — every attempted section landed. `live` is about whether the listing takes bookings: it is true only when activation was actually performed and succeeded. A create can land all eight sections and still leave the listing inactive, because activation is skipped when instant-booking cannot be confirmed to be off — so `published: true` with `live: false` is a real and common outcome, and `result.warnings` says why. `live` is ABSENT, not `false`, when activation was never part of the operation: publishing to an already-mapped listing updates content and activates nothing. Only treat a listing as not-live when `live` is present and false.  `result.warnings[]` lists steps that failed WITHOUT failing the publish — optional work the push carried on past. They were previously swallowed, so the only sign of one was a listing that was somehow not quite right afterwards. A publish can be `published: true` and still carry warnings; read them before concluding nothing needs doing.  `result.lockedFields` names the fields Airbnb has locked on this listing because the host edited them on Airbnb. Retrying unchanged does not help: Airbnb answers 200 and applies nothing. The host can unlock a field on Airbnb (desktop): Listings → the listing → Listing editor → Settings → Edit preferences → Property management software → “Manage from … app instead”; after that, API writes to it apply again. Airbnb help article: https://www.airbnb.com/help/article/2973. `GET /v1/channels/airbnb/listings/{id}` reports the same list up front.  **Which fields this pushes** — title, description sections and house rules (English/primary locale), amenities, rooms and beds, photos, nightly price and fees, cancellation policy and guest controls, check-in/out times, quiet hours, property and room type, checkout tasks. Checkout tasks reach Airbnb as its before-checkout requests: a `lock_up` task becomes `lockUp`, and the other tasks (towels, trash, turning things off, keys, additional requests) become lines of `requestsBeforeCheckout` — `GET /v1/channels/airbnb/listings/{id}/checkout-guide` shows the result, `PUT …/checkout-guide` sets them directly. **Rooms and beds** are sent only when the listing's rooms changed (`rooms` in `PUT /v1/listings/{id}/content`), with `force`, or when the Airbnb listing has no rooms yet; a publish that changed nothing else about rooms leaves Airbnb's rooms, their ids and the photos in them as they are. When rooms are sent, only what differs changes: a room whose beds changed is updated in place and keeps its Airbnb room id, a new room is added and a removed one deleted. **Not pushed by this endpoint:** non-primary locales (`PUT /v1/channels/airbnb/listings/{id}/descriptions`), guest-safety disclosures (`PUT …/safety-disclosures`), check-in method (`PUT …/details`), permits (`PUT …/permits`), and the calendar (`PUT …/availability`).  **Photos on a listing already on Airbnb follow the listing's own** (`PUT /v1/listings/{id}/content`): new photos are uploaded, photos the listing no longer has are deleted, and the listing's order is applied with its cover (the listing's thumbnail, else its first photo) first. Only photos Repull uploaded, or matched to one of the listing's photos, are ever deleted; a photo the host added on Airbnb is never deleted and stays after the listing's. `result.photos` reports uploads, deletions, order, cover and every photo step that failed.  `force: true` re-pushes every section, ignoring dirty-field tracking. Without it only the sections changed since the last successful publish are sent.  Send `Idempotency-Key` to make a retry safe: a timeout on a publish otherwise leaves you unable to tell whether it ran.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  listing_publish_airbnb_request: Repull::ListingPublishAirbnbRequest.new # ListingPublishAirbnbRequest | 
}

begin
  # Publish a listing to Airbnb
  result = api_instance.publish_listing_to_airbnb(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_to_airbnb: #{e}"
end
```

#### Using the publish_listing_to_airbnb_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingPublishAirbnbResponse>, Integer, Hash)> publish_listing_to_airbnb_with_http_info(id, opts)

```ruby
begin
  # Publish a listing to Airbnb
  data, status_code, headers = api_instance.publish_listing_to_airbnb_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingPublishAirbnbResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_to_airbnb_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **listing_publish_airbnb_request** | [**ListingPublishAirbnbRequest**](ListingPublishAirbnbRequest.md) |  | [optional] |

### Return type

[**ListingPublishAirbnbResponse**](ListingPublishAirbnbResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## publish_listing_to_booking

> <ListingPublishBookingResponse> publish_listing_to_booking(id, opts)

Publish a listing to Booking.com

Push a Repull listing's content to Booking.com. The listing must already be mapped to a Booking.com property + room — claim the hotel through the Connect Booking flow, then map its rooms with `POST /v1/connect/booking/map-rooms`.  **Which property the content lands in.** A listing can be mapped to more than one Booking.com property; the same unit re-listed under a new property keeps its old mapping, and workspaces routinely sit on five or six. When the listing has exactly one property you need send nothing. When it has several, name one with `hotelId` in the body (or `?hotel_id=` — the same value, accepted either way, body wins if you send both). Omit it on such a listing and the push is refused with **`409 ambiguous_booking_mapping`**, listing the candidate ids: content pushed into a property chosen for you lands on the wrong listing and reports success, which is worse than a refusal. `GET /v1/channels/booking/properties` lists every property with the listings mapped under it. Naming a property this listing is not mapped to is a `404` that names the ones it is.  The property that actually received the content comes back as `result.hotelId`.  **A publish is not one call to Booking.com.** It is several independent Content API calls — details, description, amenities, rooms, photos, pricing — and each can fail on its own. `result.published` is true only when every attempted section landed; `result.sections` lists the ones that did and `result.errors[]` carries Booking.com's own reason, per section, for the ones that did not. A property whose Content API credentials do not cover a section answers 403 for that section alone. **A partial publish is normal and is not rolled back**: what succeeded stays applied. Fix the failing sections and publish again — re-publishing an unchanged section is harmless.  **Photos follow the listing's own.** New photos are uploaded; photos the listing no longer has are deleted (only photos Repull uploaded or matched to one of the listing's photos — never a photo the host added on Booking.com, and never one another listing on the property uses); the listing's photos are put in this listing's room gallery in the listing's order. When no other listing shares the property, the listing's cover becomes the property's main photo and the property gallery follows the listing's order (smart ordering is turned off for that); on a shared property those are left alone and `result.photos.skipped` says so. Booking.com gives an uploaded photo its id only after processing it (seconds to minutes), so new photos get their position on the **next** publish: `result.photos.pending` counts them and `result.warnings` says so.  A listing with no Booking.com property mapped at all is not an error: the call returns `result.published: false` with `result.reason` and `result.hotelId: null`, and nothing is pushed.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  A listing with no Booking.com room linked is refused with `409 listing_not_on_booking` and the next step, rather than answered with `published: false`.  **Long publishes answer 202.** The publish runs in the background, one at a time per listing, with a time limit. This call waits up to about 12 seconds: a publish that finishes in that time answers `200` with the full result, exactly as before (plus `publishId`). One that is still running answers **`202`** with `publishId`, `status: \"running\"` and `statusUrl` — the publish carries on, and its result appears on `GET /v1/listings/{id}/publish-status` as the booking channel's `lastPublish` (match it by `publishId`; `pushStatus` stays `pushing` until it is there). Send `wait: false` (or `?wait=false`) to get the `202` at once. Calling again while a publish runs does not start a second one: it answers with the running publish's `publishId` and `alreadyRunning: true`. A section the publish did not reach before its time limit is listed in `errors` — publish again to send it.  **What a publish will not overwrite.** A publish fills what Booking.com is missing and sends what you changed since the last publish (through `PUT /v1/listings/{id}/content`); it does not replace what the host set in the Extranet with an older copy. A property description Booking.com already holds is kept unless you changed the listing's description; the short summary is never sent in place of the description. Facilities Booking.com already holds are kept (none are unticked) unless you changed the listing's amenities; parking is only sent then. Photos already on the property are recognised and never uploaded again. A derived rate plan keeps its own cancellation policy, and a rate plan's open or closed nights are never changed. Each section left alone is listed in `result.skipped` with the reason.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id — NOT a Booking.com hotel id.
opts = {
  hotel_id: 'hotel_id_example', # String | Booking.com property to publish into, for a listing mapped to more than one. The query-string spelling of the body's `hotelId`, accepted so this route reads the same as every other Booking listing-addressed route. The body wins when both are sent.
  wait: true, # Boolean | `false` answers `202` as soon as the publish has started, without waiting for it. Same as `wait: false` in the body.
  listing_publish_booking_request: Repull::ListingPublishBookingRequest.new # ListingPublishBookingRequest | 
}

begin
  # Publish a listing to Booking.com
  result = api_instance.publish_listing_to_booking(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_to_booking: #{e}"
end
```

#### Using the publish_listing_to_booking_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingPublishBookingResponse>, Integer, Hash)> publish_listing_to_booking_with_http_info(id, opts)

```ruby
begin
  # Publish a listing to Booking.com
  data, status_code, headers = api_instance.publish_listing_to_booking_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingPublishBookingResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_to_booking_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id — NOT a Booking.com hotel id. |  |
| **hotel_id** | **String** | Booking.com property to publish into, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;, accepted so this route reads the same as every other Booking listing-addressed route. The body wins when both are sent. | [optional] |
| **wait** | **Boolean** | &#x60;false&#x60; answers &#x60;202&#x60; as soon as the publish has started, without waiting for it. Same as &#x60;wait: false&#x60; in the body. | [optional][default to true] |
| **listing_publish_booking_request** | [**ListingPublishBookingRequest**](ListingPublishBookingRequest.md) |  | [optional] |

### Return type

[**ListingPublishBookingResponse**](ListingPublishBookingResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## publish_listing_to_vrbo

> <GetVrboPublishJob200Response> publish_listing_to_vrbo(id, opts)

Create or update a listing on Vrbo

**A listing not yet on Vrbo** is created there; **a listing already linked to a Vrbo listing** gets its content pushed onto that listing (`mode: update`, below).  Creates the listing on Vrbo in the host's connected Vrbo account, from the listing's content: title (the headline) and description, property type, rooms and beds (bathroom types, living-room sofa beds), amenities, photos with their captions, house rules (guests, minimum age, children, pets, smoking, events), check-in and check-out times, minimum stay, advance notice and booking window, the nightly price, cleaning, pet and extra-guest fees, the cancellation policy and the licence number. Vrbo's automatic new-listing discount is turned off so the listing sells at your prices.  **It is a job.** Vrbo's onboarding takes 5–15 minutes (photos go up one at a time), so this answers `202` with `job.jobId`. Poll `GET /v1/listings/{id}/publish/vrbo?jobId=` for each finished step. When Vrbo has published the listing, that read links the new Vrbo unit to the listing with calendar sync on and queues the whole calendar (prices, availability, minimum stay) to Vrbo: **keep polling until `linked` is true.** The same read then starts `followUp`: the push of the fields only Vrbo shows (`vrbo` in the listing content). The field-by-field map is at https://repull.dev/docs/channels/vrbo/listing-content#vrbo-field-map.  **Which text goes where.** Headline: `title` (10–80 characters; Vrbo refuses `|`). Internal property name: `vrbo.propertyName` (else the title). Description: `vrbo.description` when sent, else the listing's `description`, else the listing's summary sections.  **Which account.** A workspace with one Vrbo account needs nothing. With several, name it with `accountId` (`\"vrbo:13\"`, as the connection id). An account connected with messaging access is refused with `403 vrbo_messaging_access`.  **Missing content** (street address, city, photos, nightly price, description) is refused with `422 listing_incomplete` naming what is missing. A run that failed part-way leaves an unpublished Vrbo property: publishing again completes it instead of creating a second one.  **Update (listing already on Vrbo).** Write the content with `PUT /v1/listings/{id}/content`, then publish: the listing's content is pushed onto its existing Vrbo listing, section by section — headline and description, property type, amenities, house rules (check-in/out, guests, children, pets, smoking, events), booking settings (instant book, minimum stay, notice, booking window), cancellation policy, cleaning/pet/extra-guest fees, the base rate (with the unit's markup) and the weekly and monthly stay discounts over the booking window (`rates`; the nights keep the prices Vrbo has). Rates and the base rate share Vrbo's calendar quota with the listing's calendar push: when it is writing, those steps wait for it (up to 3 minutes) and try once more, else they end `failed` with `vrbo_calendar_busy` — publish again later. Each write is partial (a field the content has no value for is left alone) and is read back from Vrbo. The fields only Vrbo shows — sent as `vrbo` in `PUT /v1/listings/{id}/content` — are pushed too: the internal property name (`details`), the minimum age and custom rules (`house-rules`), the host's own Vrbo amenity values (`amenities`), `story`, `additional-info`, `location` and the welcome guide (`checkin-guide`); the security deposit goes as `protection`. **Rooms** are pushed only when named (`sections: [\"rooms\"]`): the bedrooms and their beds, the bathroom types (full / half), and living rooms or offices with beds (a sofa bed) are made to match the listing's rooms. **Photos** follow the listing on every push (`photos` section): the listing's new photos are added, the ones it no longer has are deleted, and the listing's order is applied with its cover first. Only photos Repull added to Vrbo, or matched to one of the listing's photos, are ever deleted — a photo the host added on Vrbo is never deleted, and stays after the listing's. On a Vrbo listing Repull has no photo record for yet (linked from Vrbo, or created before Dec 2026) a default push leaves Vrbo's photos as they are and its `photos` step says so; publish once with `sections: [\"photos\"]` to replace Vrbo's photos with the listing's (added first; Vrbo's earlier photos are removed only when every add succeeded), and later pushes keep them in step. Permits are not replaced on an existing listing (`skipped` says so): edit them with `…/permits`. It is a job too (a few minutes: Vrbo calls are spaced ~3 s apart per account): poll `GET ?jobId=` — each entry of `job.sections` has its `status`, Vrbo's refusals and what Vrbo stored. Limit it with `sections` (e.g. `[\"descriptions\", \"fees\"]`); name the Vrbo listing with `vrboListingNumber` when the listing is linked to several. One push per listing at a time (`409 vrbo_push_running`). Needs full access (`403 vrbo_messaging_access` otherwise).  Prices, availability and minimum stay per night always go through the calendar: `PUT /v1/availability/{propertyId}`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id
opts = {
  publish_listing_to_vrbo_request: Repull::PublishListingToVrboRequest.new # PublishListingToVrboRequest | 
}

begin
  # Create or update a listing on Vrbo
  result = api_instance.publish_listing_to_vrbo(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_to_vrbo: #{e}"
end
```

#### Using the publish_listing_to_vrbo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetVrboPublishJob200Response>, Integer, Hash)> publish_listing_to_vrbo_with_http_info(id, opts)

```ruby
begin
  # Create or update a listing on Vrbo
  data, status_code, headers = api_instance.publish_listing_to_vrbo_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetVrboPublishJob200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->publish_listing_to_vrbo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id |  |
| **publish_listing_to_vrbo_request** | [**PublishListingToVrboRequest**](PublishListingToVrboRequest.md) |  | [optional] |

### Return type

[**GetVrboPublishJob200Response**](GetVrboPublishJob200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## pull_listing_from_airbnb

> <ListingPullResponse> pull_listing_from_airbnb(id, opts)

Refresh a listing from Airbnb

Re-read this listing from Airbnb and update your stored copy, then report what was refreshed and when. The mirror image of `POST /v1/listings/{id}/publish/airbnb`.  Every other Airbnb read on this API is served from our database. This endpoint is the one that goes and asks Airbnb — use it after a push, to see the values Airbnb actually kept, or when a host has changed something in the Airbnb app.  **What it refreshes:** basic listing facts (property type, bedrooms, beds, bathrooms, capacity), descriptions, photos, rooms and beds, amenities, booking settings (check-in/check-out windows, guest controls, cancellation policy), stay rules (min/max nights, advance-booking window, turnover buffer), pricing settings and standard fees, permits, checkout tasks and the check-in guide. After it returns, those values are what `GET /v1/listings/{id}?include=content,details` and the `/v1/channels/airbnb/**` routes serve.  **What it does NOT refresh:** the calendar (nightly rates and availability — see `GET /v1/channels/airbnb/listings/{id}/availability`), reservations, messages, reviews or payouts. Those arrive continuously through the channel's own sync and never need a manual pull.  **Runs synchronously** — the response is the result, not a job id. Expect several seconds.  **One pull per listing per 15 minutes.** A pull is roughly a dozen Airbnb calls; a second call inside the window returns `429 rate_limit_exceeded` with `Retry-After` and `nextPullAvailableAt`, and makes no Airbnb calls. Two simultaneous calls cannot both run.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | 
opts = {
  listing_pull_airbnb_request: Repull::ListingPullAirbnbRequest.new # ListingPullAirbnbRequest | 
}

begin
  # Refresh a listing from Airbnb
  result = api_instance.pull_listing_from_airbnb(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->pull_listing_from_airbnb: #{e}"
end
```

#### Using the pull_listing_from_airbnb_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingPullResponse>, Integer, Hash)> pull_listing_from_airbnb_with_http_info(id, opts)

```ruby
begin
  # Refresh a listing from Airbnb
  data, status_code, headers = api_instance.pull_listing_from_airbnb_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingPullResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->pull_listing_from_airbnb_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** |  |  |
| **listing_pull_airbnb_request** | [**ListingPullAirbnbRequest**](ListingPullAirbnbRequest.md) |  | [optional] |

### Return type

[**ListingPullResponse**](ListingPullResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## pull_listing_from_booking

> <PullListingFromBooking200Response> pull_listing_from_booking(id, opts)

Refresh a listing from Booking.com

Re-read this listing's Booking.com property from Booking.com and update your stored copy, then report what was refreshed and when — the Booking.com counterpart of `POST /v1/listings/{id}/pull/airbnb` and `/pull/vrbo`. Use it after the host changed something on Booking.com, or after a publish, to see what Booking.com kept.  **Official Booking.com connection only.** The property is read through Booking.com's official APIs. A property connected through the Booking.com Extranet login answers `422 not_available_on_extranet`.  **What it refreshes:** the property details (property type, rooms, capacity, check-in and check-out times), descriptions, photos, rooms and beds, and policies (children, smoking, pets, damage deposit). After it returns, those values are what `GET /v1/listings/{id}?include=content,details` serves. Booking.com facilities are kept on the Booking.com copy only (`GET /v1/channels/booking/content?type=facilities`). A read never changes the property on Booking.com.  **What it does NOT refresh:** the calendar (rates and availability), reservations, messages, reviews or payouts. Those arrive through the channel's own sync.  **Which property:** a listing mapped under several Booking.com properties needs `hotelId` (body) or `?hotel_id=`; without it the call answers `409 ambiguous_booking_mapping` with the ids to choose from.  **Runs synchronously** — the response is the result, not a job id. Expect around 30 seconds.  `refreshedFromChannel: false` means Booking.com did not answer this time and your stored copy was used; `refreshError` gives the reason.  **One pull per listing per 15 minutes.** A second call inside the window returns `429 rate_limit_exceeded` with `Retry-After` and `nextPullAvailableAt`, and makes no Booking.com calls.  Returns `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | 
opts = {
  hotel_id: 'hotel_id_example', # String | The Booking.com property to pull from, when the listing is mapped under several. Same as `hotelId` in the body.
  pull_listing_from_booking_request: Repull::PullListingFromBookingRequest.new # PullListingFromBookingRequest | 
}

begin
  # Refresh a listing from Booking.com
  result = api_instance.pull_listing_from_booking(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->pull_listing_from_booking: #{e}"
end
```

#### Using the pull_listing_from_booking_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<PullListingFromBooking200Response>, Integer, Hash)> pull_listing_from_booking_with_http_info(id, opts)

```ruby
begin
  # Refresh a listing from Booking.com
  data, status_code, headers = api_instance.pull_listing_from_booking_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <PullListingFromBooking200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->pull_listing_from_booking_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** |  |  |
| **hotel_id** | **String** | The Booking.com property to pull from, when the listing is mapped under several. Same as &#x60;hotelId&#x60; in the body. | [optional] |
| **pull_listing_from_booking_request** | [**PullListingFromBookingRequest**](PullListingFromBookingRequest.md) |  | [optional] |

### Return type

[**PullListingFromBooking200Response**](PullListingFromBooking200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## pull_listing_from_vrbo

> <PullListingFromVrbo200Response> pull_listing_from_vrbo(id, opts)

Refresh a listing from Vrbo

Re-read every content section of the listing's Vrbo listing from Vrbo and keep it as Repull's copy, then report what was refreshed and when — the counterpart of `POST /v1/listings/{id}/pull/airbnb`. Use it after the host changed something on Vrbo, so the `/v1/channels/vrbo/listings/{id}/…` reads answer with what Vrbo holds now.  **What it refreshes:** descriptions, details, story, additional-info, photos, amenities, rooms, location, house-rules, booking-settings, cancellation, fees, pricing, payment-terms, protection, taxes, permits, checkin-guide, videos. **Not** the calendar, rates per night, bookings, messages, reviews or payouts — those arrive through the channel's own sync.  **Runs synchronously:** about 45 Vrbo calls spaced ~3 s apart per account, **around 2.5 minutes**. A section Vrbo fails to return is listed in `failedSections`; the others are refreshed.  **One pull per listing per 15 minutes**, as on Airbnb: a second call inside the window returns `429 rate_limit_exceeded` with `Retry-After` and `nextPullAvailableAt`, and makes no Vrbo calls.  Works with messaging or full access. Returns `404` when the listing is not linked to Vrbo, and `403 listing_inactive` when the listing is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 'id_example' # String | Repull listing id (numeric string) of a listing linked to Vrbo.
opts = {
  pull_listing_from_vrbo_request: Repull::PullListingFromVrboRequest.new # PullListingFromVrboRequest | 
}

begin
  # Refresh a listing from Vrbo
  result = api_instance.pull_listing_from_vrbo(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->pull_listing_from_vrbo: #{e}"
end
```

#### Using the pull_listing_from_vrbo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<PullListingFromVrbo200Response>, Integer, Hash)> pull_listing_from_vrbo_with_http_info(id, opts)

```ruby
begin
  # Refresh a listing from Vrbo
  data, status_code, headers = api_instance.pull_listing_from_vrbo_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <PullListingFromVrbo200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->pull_listing_from_vrbo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string) of a listing linked to Vrbo. |  |
| **pull_listing_from_vrbo_request** | [**PullListingFromVrboRequest**](PullListingFromVrboRequest.md) |  | [optional] |

### Return type

[**PullListingFromVrbo200Response**](PullListingFromVrbo200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_listing_markup

> set_listing_markup(id, set_listing_markup_request)

Set a listing's markup on a channel

Set the markup one channel adds to this listing's price. When the value changes, the affected listings' prices are re-sent to that channel straight away (`pricesResent`); nothing else is sent.  A listing's price on a channel is its own nightly price plus the channel's markup: a $200 night with a 35% Airbnb markup is sent to Airbnb as $270. The calendar keeps the listing's own price (`GET /v1/availability/{propertyId}` returns it); the markup is added only when a price is sent to the channel.  - **Airbnb** — one markup per listing. - **Vrbo** — one markup per listing, like Airbnb. Listings on the same Vrbo account each keep their own (one can be -2% and another +5%). Prices reach Vrbo through its calendar queue. - **Booking.com** — one markup per **property**, shared by every listing priced through it (`listingIds` names them).  Returns `404 not_found` for a listing that does not exist or is not in this workspace, and `403 listing_inactive` for an inactive one.  On Booking.com the markup belongs to the property, so setting it reprices every listing on that property (`affectedListingIds`). A listing on more than one property must name one with `hotelId`; without it the request is refused with `409 ambiguous_booking_mapping` listing the candidates, rather than repricing a property it guessed.  On Airbnb and Vrbo the markup belongs to the listing: setting it reprices this listing only (`affectedListingIds`), and other listings on the same Airbnb or Vrbo account keep their own. A listing not linked to Vrbo is `409 listing_not_on_vrbo`.  `markupPercent` is a percentage above -100 and below 100 — `15` for +15%, `-2` for 2% below the listing's price (a $200 night is sent to the channel as $196). A value is kept to a whole percent, so one that rounds to -100 or less (it would send a price of zero or less) or to 100 or more is refused. A value between -1 and 1 other than 0 is refused as a probable fraction, with the number to send instead.  ## Currencies (FX conversion)  A channel reads every price in **its own currency** — Booking.com ignores any currency sent with a price. When the listing's `currency` and a channel's `channelCurrency` differ, no price is sent to that channel unless FX conversion is on for this listing and channel: a price write answers `422 currency_mismatch` for those dates, and availability and restrictions are still sent. Nothing is converted automatically.  Turn it on with `fx`: `{ \"channel\": \"booking\", \"fx\": { \"enabled\": true, \"markupPct\": 2 } }`. Prices are then converted when they are sent, with the day's ECB euro reference rate (cached daily), plus `markupPct` (0-20, default 0) on top; each push reports `currency`, `sourceCurrency`, `fxRate`, `fxRateDate` and `fxMarkupPct`. With no rate for the pair (the ECB publishes about 30 currencies — not, e.g., TND, MAD or UAH), prices are refused with `422 currency_conversion_unavailable`, never sent wrong. `fx` belongs to the listing + channel (on Booking.com too, unlike the markup). Saving it re-sends nothing: send the prices again. `channelCurrency` is `null` where the channel's currency is not known (e.g. Vrbo); those channels are not guarded. See https://repull.dev/docs/currencies.  Send `markupPercent`, `fx`, or both. `fx` alone changes only the FX setting.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 'id_example' # String | Repull listing id.
set_listing_markup_request = Repull::SetListingMarkupRequest.new({channel: 'airbnb'}) # SetListingMarkupRequest | 

begin
  # Set a listing's markup on a channel
  api_instance.set_listing_markup(id, set_listing_markup_request)
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->set_listing_markup: #{e}"
end
```

#### Using the set_listing_markup_with_http_info variant

This returns an Array which contains the response data (`nil` in this case), status code and headers.

> <Array(nil, Integer, Hash)> set_listing_markup_with_http_info(id, set_listing_markup_request)

```ruby
begin
  # Set a listing's markup on a channel
  data, status_code, headers = api_instance.set_listing_markup_with_http_info(id, set_listing_markup_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => nil
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->set_listing_markup_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id. |  |
| **set_listing_markup_request** | [**SetListingMarkupRequest**](SetListingMarkupRequest.md) |  |  |

### Return type

nil (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_listings_status

> <ListingStatusBatchResponse> set_listings_status(listing_status_batch_request)

Activate or deactivate listings in bulk

Sets up to 500 listings active or inactive in one call. Send `{ \"listingIds\": [\"12345\", \"98701\"], \"active\": false }` to deactivate them, or `\"active\": true` to activate them.  An inactive listing is not counted toward your plan's listing limit or billed. It is NOT deleted and nothing is pushed to the upstream channel (Airbnb / Booking.com / your PMS) — its data is kept, and activating it imports anything it is missing, including its calendar. Until then it cannot be read, changed, or receive webhooks.  **Activating opens the listing's Booking.com property.** Repull opens a Booking.com property automatically only while every listing mapped to it is active. Keep a listing that is not ready inactive and its property is never opened; activate it and Repull opens the property, provided Booking.com's own readiness check passes. `bookingProperties` in the response says, per property, whether it was opened or what Booking.com said is missing. Sending `active: true` again for a listing that is already active retries the open. Deactivating never closes a property that is already open — use the `close` action on `POST /v1/channels/booking/properties/{id}`.  **All or nothing.** Nothing changes unless the whole request can be applied: - If any id is not one of your listings, the call returns `404` naming those ids. - If activating would take you over your plan's listing limit, the call returns `402 listings_limit_exceeded`. Only listings that are currently inactive count toward the new total, so re-sending ids that are already active never trips the limit.  Deactivating is always allowed, including when your account is already over its limit — it is how you get back under it.  **Idempotent.** Ids already in the requested state are returned in `unchanged`; ids this call changed are returned in `updated`.  For a single listing, `PATCH /v1/listings/{id}` does the same.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
listing_status_batch_request = Repull::ListingStatusBatchRequest.new({listing_ids: ['12345'], active: false}) # ListingStatusBatchRequest | 

begin
  # Activate or deactivate listings in bulk
  result = api_instance.set_listings_status(listing_status_batch_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->set_listings_status: #{e}"
end
```

#### Using the set_listings_status_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingStatusBatchResponse>, Integer, Hash)> set_listings_status_with_http_info(listing_status_batch_request)

```ruby
begin
  # Activate or deactivate listings in bulk
  data, status_code, headers = api_instance.set_listings_status_with_http_info(listing_status_batch_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingStatusBatchResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->set_listings_status_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_status_batch_request** | [**ListingStatusBatchRequest**](ListingStatusBatchRequest.md) |  |  |

### Return type

[**ListingStatusBatchResponse**](ListingStatusBatchResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## take_listing_offline

> <ListingMarketStateResponse> take_listing_offline(id, opts)

Take a listing off the market

Stop this listing being sold, on every channel it is connected to, in one call.  What that means differs per channel and you do not have to know which is which. On **Airbnb** the live listing is deactivated with a valid deactivation reason and then READ BACK — Airbnb accepts some deactivations and leaves the listing up, so \"we sent the request\" is never reported as success. On **Booking.com** there is no unlist at all; the equivalent is closing the room's availability across the whole forward window, which is what happens. On **VRBO** each mapped unit is hidden (VRBO's own \"Hide listing\") and read back — a hidden unit is out of VRBO search and cannot be booked; its item carries the VRBO listing number as `platformId`.  **This is not the same as deactivating the listing in Repull.** The two get confused because both sound like removal, and they have opposite consequences:  | | Take offline (this endpoint) | Deactivate in Repull (`PATCH /v1/listings/{id}` `{\"active\": false}`) | |---|---|---| | The guest-facing listing | **Stops taking bookings** | Stays live and keeps taking bookings | | Billing and plan limits | Unchanged | No longer billed, no longer counts toward the cap | | API access to the listing | Unchanged — you can still read and write it | `403 listing_inactive` until reactivated | | Reverse it with | `POST /v1/listings/{id}/online` | `PATCH /v1/listings/{id}` `{\"active\": true}` | | Data kept | Yes | Yes; activating imports anything missing, including the calendar |  Neither one deletes anything, on either side.  **The answer is per channel item.** A listing can sit on several Airbnb connections and a Booking.com property at once; they fail independently and a partial result is the ordinary outcome, so every item reports its own `state`, `code` and `message` and there is no top-level success flag to mislead you. Nothing is rolled back — re-send the same request to retry the items that did not land.  **Booking.com ambiguity is reported, not fanned out.** A listing mapped to more than one active Booking.com property comes back with that item refused (`ambiguous_booking_mapping`) while the Airbnb items still run: closing the wrong property's availability takes real inventory off sale, and taking a listing off Airbnb is not less urgent because its Booking.com mapping is untidy. Name the property with `hotelId` and send it again.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.
opts = {
  hotel_id: 'hotel_id_example', # String | Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body's `hotelId`; the body wins when both are sent.
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  listing_market_state_request: Repull::ListingMarketStateRequest.new # ListingMarketStateRequest | 
}

begin
  # Take a listing off the market
  result = api_instance.take_listing_offline(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->take_listing_offline: #{e}"
end
```

#### Using the take_listing_offline_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingMarketStateResponse>, Integer, Hash)> take_listing_offline_with_http_info(id, opts)

```ruby
begin
  # Take a listing off the market
  data, status_code, headers = api_instance.take_listing_offline_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingMarketStateResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->take_listing_offline_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |
| **hotel_id** | **String** | Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;; the body wins when both are sent. | [optional] |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **listing_market_state_request** | [**ListingMarketStateRequest**](ListingMarketStateRequest.md) |  | [optional] |

### Return type

[**ListingMarketStateResponse**](ListingMarketStateResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## take_listing_online

> <ListingMarketStateResponse> take_listing_online(id, opts)

Put a listing back on the market

Put this listing back on sale, on every channel it is connected to. The counterpart of `POST /v1/listings/{id}/offline`, which documents the per-item response and the difference between this and deactivating a listing in Repull.  **It does not push content.** On **Airbnb** it re-enables sync and makes the listing available again; anything that changed while the listing was down is still unpublished, so follow with `POST /v1/listings/{id}/publish/airbnb` if the content moved. On **Booking.com** it re-syncs the true calendar rather than opening everything: dates that are genuinely blocked — a reservation, an owner stay — stay blocked, and only the closure `offline` wrote lifts. On **VRBO** each hidden unit is reactivated (VRBO's own \"Reactivate\") and read back; VRBO can refuse a reactivation (e.g. while it is verifying the property), which comes back as that item's `message`. The two directions are not mirror images, and that is deliberate.  **One asymmetry worth planning for.** Taking a listing down passes no billing gate; putting it back up goes through the channel-publish gate. So on a workspace whose subscription has lapsed, `offline` still works and this endpoint answers `402 payment_required` — a listing can be left off the market until billing is sorted out. That refusal is reported as a billing refusal with the action that fixes it, never as a channel error: retrying, or reconnecting the channel, does nothing for it.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.
opts = {
  hotel_id: 'hotel_id_example', # String | Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body's `hotelId`; the body wins when both are sent.
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31', # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
  listing_market_state_request: Repull::ListingMarketStateRequest.new # ListingMarketStateRequest | 
}

begin
  # Put a listing back on the market
  result = api_instance.take_listing_online(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->take_listing_online: #{e}"
end
```

#### Using the take_listing_online_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingMarketStateResponse>, Integer, Hash)> take_listing_online_with_http_info(id, opts)

```ruby
begin
  # Put a listing back on the market
  data, status_code, headers = api_instance.take_listing_online_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingMarketStateResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->take_listing_online_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |
| **hotel_id** | **String** | Booking.com property to act on, for a listing mapped to more than one. The query-string spelling of the body&#39;s &#x60;hotelId&#x60;; the body wins when both are sent. | [optional] |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |
| **listing_market_state_request** | [**ListingMarketStateRequest**](ListingMarketStateRequest.md) |  | [optional] |

### Return type

[**ListingMarketStateResponse**](ListingMarketStateResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_listing_active

> <ListingActiveResponse> update_listing_active(id, listing_active_request)

Deactivate or reactivate a listing, or set its units (Airbnb multi-unit)

Toggle a listing's active state. Send `{ \"active\": false }` to **deactivate** (exclude the listing from Repull) or `{ \"active\": true }` to **reactivate** it.  \"Deactivate\" keeps the listing row — it is NOT a hard delete, and it NEVER touches the upstream channel (Airbnb / Hospitable / Booking.com). Repull only mutates its own copy of the inventory. Activating opens the listing's Booking.com property if Booking.com still has it in a build stage and its check passes; `bookingProperties` in the response says what happened. Deactivating is the self-serve way to get back under the plan-listings cap without paying.  Reactivation respects the plan-listings cap: if activating this listing would push you over the cap for your tier, the call returns `402 listings_limit_exceeded` and the listing stays inactive. Deactivate another listing or upgrade first.  Idempotent: setting a listing to the state it's already in returns 200.  To change many listings at once, all or nothing, use `POST /v1/listings/status`.  **Airbnb multi-unit (`unitCount`).** Send `{ \"unitCount\": N }` (2 or more) to make an Airbnb listing sell N identical units, in step with every other channel. The listing must be linked to Airbnb through a Full access connection and must not be an Airbnb `house`. Repull sets the total on Airbnb, tags the listing with the Repull hotel id, and in the same step pushes the recount of the whole calendar window to every channel in one batch, so nights holding reservations never reopen. From then on every booking, change or cancellation sends the units left to Airbnb (`available_count`) and Booking.com; channels without unit counts (Vrbo) stay open while at least 1 unit is left. Airbnb's and Booking.com's own counts never turn this on. `capabilities.inventory.unitsToSell` on `GET /v1/listings/{id}` reports the result. Refusals change nothing: `422 airbnb_rejected` (Airbnb `house`, or Airbnb refused the total), `409 managed_by_pms`, `403 listing_not_api_connected` (Read only or Messaging & reviews connection), `409 invalid_state` (units from another source), `403 forbidden` (not open to the workspace yet).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id
listing_active_request = Repull::ListingActiveRequest.new # ListingActiveRequest | 

begin
  # Deactivate or reactivate a listing, or set its units (Airbnb multi-unit)
  result = api_instance.update_listing_active(id, listing_active_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->update_listing_active: #{e}"
end
```

#### Using the update_listing_active_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingActiveResponse>, Integer, Hash)> update_listing_active_with_http_info(id, listing_active_request)

```ruby
begin
  # Deactivate or reactivate a listing, or set its units (Airbnb multi-unit)
  data, status_code, headers = api_instance.update_listing_active_with_http_info(id, listing_active_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingActiveResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->update_listing_active_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id |  |
| **listing_active_request** | [**ListingActiveRequest**](ListingActiveRequest.md) |  |  |

### Return type

[**ListingActiveResponse**](ListingActiveResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_listing_calendar_settings

> <UpdateListingCalendarSettings200Response> update_listing_calendar_settings(id, update_listing_calendar_settings_request)

Update a listing's calendar settings

Changes the listing's calendar settings on Airbnb. Airbnb replaces the whole rules document on every change, so what you send is merged onto what Airbnb holds now — sending only `defaultMinNights` leaves the booking window, advance notice and the rest as they are. The answer is the settings Airbnb holds after the change, read back from Airbnb. Replaces `PUT /v1/channels/airbnb/listings/{id}/availability` with `type: \"rules\"`.  A listing that is not on Airbnb returns `422 channel_not_supported`; a listing Airbnb does not let Repull write (API sync not switched on for it) returns `403 listing_not_api_connected`. Airbnb's refusals come back with Airbnb's reason.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id.
update_listing_calendar_settings_request = Repull::UpdateListingCalendarSettingsRequest.new # UpdateListingCalendarSettingsRequest | 

begin
  # Update a listing's calendar settings
  result = api_instance.update_listing_calendar_settings(id, update_listing_calendar_settings_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->update_listing_calendar_settings: #{e}"
end
```

#### Using the update_listing_calendar_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateListingCalendarSettings200Response>, Integer, Hash)> update_listing_calendar_settings_with_http_info(id, update_listing_calendar_settings_request)

```ruby
begin
  # Update a listing's calendar settings
  data, status_code, headers = api_instance.update_listing_calendar_settings_with_http_info(id, update_listing_calendar_settings_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateListingCalendarSettings200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->update_listing_calendar_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id. |  |
| **update_listing_calendar_settings_request** | [**UpdateListingCalendarSettingsRequest**](UpdateListingCalendarSettingsRequest.md) |  |  |

### Return type

[**UpdateListingCalendarSettings200Response**](UpdateListingCalendarSettings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_listing_content

> <ListingContentUpdateResponse> update_listing_content(id, listing_content_update_request, opts)

Update canonical listing content

Write your PMS's canonical listing content — title, description, amenities, address, occupancy, and policies — into a Repull listing, making it the source of truth. This is the flagship \"the PMS owns listing content, Repull distributes it\" enabler.  **Listings managed in a connected PMS** (Guesty, Hostaway, …): the PMS owns their content, so title, descriptions, check-in/out times, capacity, amenities, house rules, address and added photos are written to the PMS first; Repull keeps only what it accepted (refused sections are in `deferred`, its per-section outcome in `pms`). A section that PMS cannot write returns `422 pms_write_unsupported` naming it when nothing was applied (or is listed in `deferred` when other sections were); `GET /v1/listings/{id}` → `capabilities.pms.listings` says which sections it takes. A PMS whose connector writes no listing content at all (Mews, Cloudbeds, Lodgify, …) keeps today's behaviour: the content is written to Repull only. Send photos with `photosMode: \"append\"` — replacing a PMS listing's photo set needs the PMS's own photo ids. A revoked PMS connection is `403 connection_reauth_required`.  **Partial update:** every field is optional. Only the fields you send are written; absent fields are left untouched. `amenities` is a FULL replacement of the amenity set (omit to leave untouched, send `[]` to clear).  **Everything a publish sends is settable here:** besides title, descriptions, amenities, address, occupancy, rooms, rates and policies, that includes the other description sections (`space`, `guestAccess`, `interactionWithGuests`, `neighborhoodOverview`, `transit`, `notes`), WiFi, house manual and directions (`details`), floor area, year built and floors (`details`), max stay, booking window, preparation time and advance notice (`stayRules`), pet fee and damage deposit (`policies`), last-minute and early-bird discounts (`pricing`), the check-in guide (`checkinGuide`), permit numbers (`permits`) and whether the listing's fees are copied to Booking.com (`policies.booking.copyFees`). A wrong value is refused with `422 invalid_params` naming the field, and nothing is written.  **Multilingual:** send `locale` to say which language this copy is in (`it`, `pt-BR`, …). Canonical content is stored per locale, so each language keeps its own row instead of overwriting the English one. Omit it for English.  **Local write only — NOT a channel publish.** This mutates Repull's own copy of the content. It does NOT push to Airbnb, Booking.com or Vrbo; it marks the channels dirty so a later publish knows what changed. Distribution stays a separate explicit step: `POST /v1/listings/{id}/publish/airbnb`, `/publish/booking` or `/publish/vrbo` (each creates the listing on the channel, or updates the one already there). To change one channel only, use its own endpoints (`/v1/channels/airbnb/listings/{id}/…`, `/v1/channels/vrbo/listings/{id}/…`).  **Photos:** `photos` is a list of hosted image URLs (or structured refs) saved to the listing in order: a full replacement by default, or added after the existing ones with `photosMode: \"append\"`. A publish sends them to the channels. An array with no valid http(s) URL is reported in `deferred` and the existing photos are left alone. A photo ref can put the photo in one of the listing's rooms (`roomId`, a `rooms[].id`) and tag it (`tags`, channel-neutral: `exterior`, `bedroom`, `view`, …); a publish maps both to each channel — the Airbnb photo tour, Booking.com photo tags, Expedia property vs room type — and lists what a channel cannot take in its `warnings`. See https://repull.dev/docs/create-a-listing#photo-rooms-tags.  Cross-tenant access (a listing that belongs to a different workspace) returns 404 — never 403. This endpoint is served even when the account is over the plan-listings cap, since editing content on a listing you already own never grows the portfolio.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  **Airbnb properties.** For a listing Airbnb has grouped into a property (`airbnbPropertyId`), `appliedTo.property` names the changed sections Airbnb holds at the property level (`address`, `checkInOut`, `policies`): on Airbnb they are the same for every room of the property. `property` is `[]` for any other listing.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = 56 # Integer | Repull listing id
listing_content_update_request = Repull::ListingContentUpdateRequest.new # ListingContentUpdateRequest | 
opts = {
  idempotency_key: '9f1c2f7e-4a3b-4f2e-9c8d-1b6a0e5d7c31' # String | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged `Idempotency-Status: cached` — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → `409 idempotency_key_in_use`. - Same key with a DIFFERENT payload → `422 idempotency_key_reused`. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status >= 500, `408`, `425` and `429`, and the refusals that happen before anything is done and tell you to fix something outside the request first — `connection_reauth_required`, `listing_inactive`, and the rate/daily limits. Every other answer, including a final refusal such as `422 airbnb_rejected`, is stored and replayed.
}

begin
  # Update canonical listing content
  result = api_instance.update_listing_content(id, listing_content_update_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->update_listing_content: #{e}"
end
```

#### Using the update_listing_content_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListingContentUpdateResponse>, Integer, Hash)> update_listing_content_with_http_info(id, listing_content_update_request, opts)

```ruby
begin
  # Update canonical listing content
  data, status_code, headers = api_instance.update_listing_content_with_http_info(id, listing_content_update_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListingContentUpdateResponse>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->update_listing_content_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id |  |
| **listing_content_update_request** | [**ListingContentUpdateRequest**](ListingContentUpdateRequest.md) |  |  |
| **idempotency_key** | **String** | Makes a retry of this request safe. Send a unique string (a UUID generated at the point you build the request) and the response is stored for 24 hours: a repeat with the SAME key replays that stored response — tagged &#x60;Idempotency-Status: cached&#x60; — without running the operation again, so no duplicate reservation, guest or guest message is created.  - Same key while the first request is still in flight → &#x60;409 idempotency_key_in_use&#x60;. - Same key with a DIFFERENT payload → &#x60;422 idempotency_key_reused&#x60;. Generate a new key per distinct request; reuse one only when retrying that exact request. - Retryable outcomes are deliberately not stored, so a retry with the same key runs for real: any status &gt;&#x3D; 500, &#x60;408&#x60;, &#x60;425&#x60; and &#x60;429&#x60;, and the refusals that happen before anything is done and tell you to fix something outside the request first — &#x60;connection_reauth_required&#x60;, &#x60;listing_inactive&#x60;, and the rate/daily limits. Every other answer, including a final refusal such as &#x60;422 airbnb_rejected&#x60;, is stored and replayed. | [optional] |

### Return type

[**ListingContentUpdateResponse**](ListingContentUpdateResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_listing_settings

> <UpdateListingSettings200Response> update_listing_settings(id, update_listing_settings_request)

Update a listing's booking settings

Change any of a listing's booking settings on its channels **without publishing the listing**: nothing else is sent — no title, description, photos, amenities, rooms or rate plans.  **Unified, with per-channel overrides.** A top-level setting goes to every connected channel that has it. `channels.<channel>.<setting>` sets it for one channel and wins over the top-level value there. Example: `{\"advanceNotice\": {\"hours\": 48}, \"channels\": {\"booking\": {\"advanceNotice\": {\"hours\": 24}}}}` gives Airbnb 48 hours and Booking.com 24.  **Each channel gets only what you sent, right away, through its own narrow call:** - **Booking.com** — `advanceNotice` is the minimum advance reservation and `bookingWindow` the maximum. They are saved as the listing's Booking.com values (the same ones `PUT /v1/listings/{id}/content` sets with `policies.booking.advanceBooking`) and pushed to every Booking.com room the listing is sold under, night by night, each night keeping its own open or closed status. `null` in `channels.booking` removes the Booking.com value so the channel follows the listing again. - **Airbnb** — Instant Book and check-in/out go to Airbnb's booking settings; advance notice, preparation time and booking window to its stay rules, merged onto what Airbnb holds so the other rules (minimum and maximum nights) are kept. Same write as `PUT /v1/channels/airbnb/listings/{id}/booking-settings`. - **Expedia** — `checkIn` and `checkOut` go to Partner Central as the property's check-in and check-out times (hours of the day; `FLEXIBLE` is refused). They are the property's: every listing mapped to a unit of it shares them, and `detail` names the property, the room type and `unitListingIds`. The write waits up to 2 minutes for Partner Central; when it is still working the fields are rejected with `expedia_pending` and `detail.jobId` to poll (`GET /v1/channels/expedia/jobs/{jobId}`). Expedia keeps the booking window and advance notice on each rate plan (`advanceBooking` on `PATCH /v1/listings/{id}/rate-plans/{ratePlanId}`), so `advanceNotice`, `bookingWindow`, `instantBook` and `preparationTime` are rejected for Expedia with where to change them. - **Same-day booking cut-off** (`sameDayCutoff`, e.g. `{\"sameDayCutoff\": {\"time\": \"20:00\"}}` — no same-day bookings after 8 PM): Expedia gets Partner Central's same-day booking cut-off (any minute; `next_day` for times after midnight). Airbnb gets it as its advance notice (`20:00` = 4 hours) and Booking.com as its minimum advance reservation (`4H`), both counted back from midnight ending the check-in day, so they take whole hours. On those two it is the same setting as `advanceNotice`: send one of the two per channel. It replaces whatever notice they hold, also a longer one (48 hours becomes 4). On Booking.com one minimum advance reservation goes to every rate plan sold on the room, replacing per-rate values. On Expedia, check-in/out and the cut-off are two Partner Central calls: each field reports its own result, and a cut-off after a failed check-in/out call is rejected as `not_sent`. - **Vrbo** — not changed here yet; each setting is reported as rejected with the endpoint to use (`/v1/channels/vrbo/listings/{id}/booking-settings`).  **Nothing is dropped silently.** A setting a channel does not have (Instant Book or preparation time on Booking.com), or a value it cannot hold (36 hours of advance notice on Airbnb, more than 360 days on Booking.com), is listed under `channels.<channel>.rejected` with the reason and a `fix`, and the other settings and channels still apply. The answer is `200` when anything was applied, with `status` per channel (`applied`, `partially_applied`, `rejected`); when nothing was applied it is `422 settings_not_applied` with the same `channels` detail.  Top-level `advanceNotice`, `bookingWindow` and `preparationTime` also update the listing's own values (`listing.updated`) when every connected channel that has the setting took them, so a later publish sends the same values. An Airbnb stay rule always updates them: a publish sends the listing's values to Airbnb.  Returns `403 listing_inactive` when the listing is inactive, `404` when it is not in this workspace.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ListingsApi.new
id = '12345' # String | Repull listing id (numeric string).
update_listing_settings_request = Repull::UpdateListingSettingsRequest.new # UpdateListingSettingsRequest | 

begin
  # Update a listing's booking settings
  result = api_instance.update_listing_settings(id, update_listing_settings_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->update_listing_settings: #{e}"
end
```

#### Using the update_listing_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateListingSettings200Response>, Integer, Hash)> update_listing_settings_with_http_info(id, update_listing_settings_request)

```ruby
begin
  # Update a listing's booking settings
  data, status_code, headers = api_instance.update_listing_settings_with_http_info(id, update_listing_settings_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateListingSettings200Response>
rescue Repull::ApiError => e
  puts "Error when calling ListingsApi->update_listing_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string). |  |
| **update_listing_settings_request** | [**UpdateListingSettingsRequest**](UpdateListingSettingsRequest.md) |  |  |

### Return type

[**UpdateListingSettings200Response**](UpdateListingSettings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json

