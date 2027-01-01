# Repull::AvailabilityApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**batch_update_availability**](AvailabilityApi.md#batch_update_availability) | **PATCH** /v1/availability/batch | Update availability across many properties |
| [**get_availability**](AvailabilityApi.md#get_availability) | **GET** /v1/availability/{propertyId} | Get property availability |
| [**get_availability_job**](AvailabilityApi.md#get_availability_job) | **GET** /v1/availability/{propertyId}/jobs/{jobId} | Get a channel calendar write job |
| [**get_listing_base_rates**](AvailabilityApi.md#get_listing_base_rates) | **GET** /v1/listings/{id}/base-rates | Get the listing&#39;s base rates (Vrbo) |
| [**list_availability**](AvailabilityApi.md#list_availability) | **GET** /v1/availability | Get availability for several properties |
| [**update_availability**](AvailabilityApi.md#update_availability) | **PUT** /v1/availability/{propertyId} | Set prices, block or unblock dates |
| [**update_listing_base_rates**](AvailabilityApi.md#update_listing_base_rates) | **PUT** /v1/listings/{id}/base-rates | Set the listing&#39;s base rates (Vrbo) |


## batch_update_availability

> <BatchUpdateAvailability200Response> batch_update_availability(batch_update_availability_request)

Update availability across many properties

Applies ONE write across up to 500 properties and pushes the result to their connected channels — the same write path as `PUT /v1/availability/{propertyId}`: one settings object, or `operations[]` with their own dates and values (at most 731 operations and 731 distinct nights; every property gets every operation), and optionally `channels` to limit the push (the calendar is written either way). `synced.channels[]` reports each property on each channel; `operations` says how many operations were applied.  Ownership is checked before anything is written: a batch containing a property from another workspace is refused as a whole and names the offending ids, rather than being partially applied.  **Booking.com rate plans, different values per listing: `items[]`.** Instead of `propertyIds`, send `items: [{ propertyId, ratePlanId, dates, … }]` — each item is the body of `PUT /v1/availability/{propertyId}` with `ratePlanId` — plus an optional top-level `verify`. Items are grouped by Booking.com property and each property gets ONE price write and ONE rooms-to-sell/restrictions write, the same Booking.com requests `PUT /v1/channels/booking/availability` sends for the same updates. Every item is checked and resolved before anything is sent; one bad item refuses the batch, named as `items[i]…`. The answer lists each item (`hotelId`, `roomId`, `applied`, and its positions in that property's `rates` / `availability` reports) and each property's reports under `hotels`.  Returns `403 listing_inactive` naming every inactive listing when any listing in the request is inactive; nothing is written.  **Nights a reservation holds are not opened.** `available: true` (or `availableUnits` above 0) on a night a reservation holds leaves that night unchanged, because a second guest could book it. Each such night is listed in `keptClosed` with the reservation, and `warning` is set; every other night is applied as asked. **Room types with several rooms are counted, not closed:** on a Booking.com room type that sells more than one room, `availableUnits` is the rooms to sell that night, and Repull sends at most the rooms left (the room count minus the bookings Repull holds for that night). A night with a booking therefore still takes a lower or equal count and is not listed in `keptClosed`; a higher count is sent as the rooms left. Channels without a room count for the listing (Vrbo, Airbnb without multi-unit) get the night open while at least one room is left. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AvailabilityApi.new
batch_update_availability_request = Repull::AvailabilityBatchWriteRequest.new({dates: [Date.today], property_ids: [37]}) # BatchUpdateAvailabilityRequest | 

begin
  # Update availability across many properties
  result = api_instance.batch_update_availability(batch_update_availability_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->batch_update_availability: #{e}"
end
```

#### Using the batch_update_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<BatchUpdateAvailability200Response>, Integer, Hash)> batch_update_availability_with_http_info(batch_update_availability_request)

```ruby
begin
  # Update availability across many properties
  data, status_code, headers = api_instance.batch_update_availability_with_http_info(batch_update_availability_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <BatchUpdateAvailability200Response>
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->batch_update_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **batch_update_availability_request** | [**BatchUpdateAvailabilityRequest**](BatchUpdateAvailabilityRequest.md) |  |  |

### Return type

[**BatchUpdateAvailability200Response**](BatchUpdateAvailability200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## get_availability

> <GetAvailability200Response> get_availability(property_id, from, to, opts)

Get property availability

Channel-agnostic day-by-day availability calendar for a property over a date window. Returns a thin per-date shape — `{ date, available, price, minNights, availableUnits }` — projected from the property calendar. `availableUnits` is 1 or 0 for a single home, and the units left for a listing with units (a Mews or Cloudbeds room type, a Guesty multi-unit listing). On such a listing each day also carries `units: [{ id, available }]` — which unit is free that night, with the ids of the listing's `units[]` and a reservation's `unit`.  The `from` and `to` query params are **required** (ISO `YYYY-MM-DD`, inclusive) — omitting or malforming either returns 422. The window is capped at 366 days; longer ranges are truncated to the first 366 days.  **`days` contains only the dates we actually hold calendar data for.** Requested dates with no calendar row are listed in `coverage.missingDates` — their availability is unknown. Never treat a missing date as bookable: this endpoint deliberately does not synthesise availability, because a fabricated open date can be double-booked. A property with no calendar still returns a real 200 (`days: []`, every date in `coverage.missingDates`), never a 404 — 404 means the property id does not exist or belongs to a different workspace.  Each day carries availability, units left, price, min-nights, `maxNights`, `closedToArrival`, `closedToDeparture`, `availabilityType` (`available`, `booked` or `blocked`), the night's `notes` and `fullStayRequired`. `price` is the rate the night sells at: for a property on Airbnb, the price Airbnb charges for it — the night's own price when it has one, otherwise the listing's weekend price on Friday and Saturday nights, otherwise its base price. The response also carries `storedWindow` (the first and last date Repull holds for the property) and, for a property on Airbnb, `dataFreshness` (when its Airbnb calendar was last synced; `stale: true` with `reason: never_synced` and `lastSyncedAt: null` when the listing's calendar was never imported from Airbnb, for example because it was connected while unlisted). That is everything the Airbnb channel read (`GET /v1/channels/airbnb/listings/{id}/availability`) returned with dates, from the same rows. To **write** calendar values — price, availability, minimum and maximum stay, closed to arrival and closed to departure — use `PUT /v1/availability/{propertyId}` (or `PATCH /v1/availability/batch`), which updates the property calendar and pushes to its connected channels; channel-only settings stay on the channel routes.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  **`source=channel`** reads Booking.com live for the listing's room instead of the stored calendar — the read `GET /v1/channels/booking/availability` makes: one Booking.com call for up to 31 days, and for a longer window (up to 366 days) consecutive 31-day calls merged into one calendar, since Booking.com answers at most 31 days per read. Each day keeps the fields above and adds `roomsToSell`, `booked` and `rates`: per rate plan `ratePlanId` (`booking:<id>`), `price`, `occupancyPrices`, `closed`, `minNights`, `maxNights`, `minNightsArrival`, `maxNightsArrival`, `closedToArrival`, `closedToDeparture`, `booked`. The read is room level by default; `room_level=false` asks Booking.com per rate plan. `include=channel_data` adds Booking.com's answer as it came. A listing whose Booking.com room is not mapped answers `422 channel_source_not_available`, naming `POST /v1/channels/booking/listings/map`. For several listings (a whole Booking.com property in one Booking.com call per 31 days) use `GET /v1/availability?listing_ids=…`.  On a **Vrbo** listing `source=channel` reads Vrbo's calendar live — the read `GET /v1/channels/vrbo/listings/{id}/availability` makes, one Vrbo read for the window: each day has the fields above (`maxNights` is always `null`, Vrbo has none) plus `availabilityType`, `blockedBy` (`reservation`, `block`, `ical`) and `reservationRef`. When Vrbo does not return the bookings and blocks, `available` is `null` and `warning` says so. `include=channel_data` adds Vrbo's answer. A listing on Booking.com and Vrbo needs `channel=booking` or `channel=vrbo` (`422 ambiguous_channel`).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AvailabilityApi.new
property_id = 56 # Integer | Repull property id (equal to `listings.id`; the same integer used as `propertyId` on availability and `listingId` on reservations).
from = Date.parse('2013-10-20') # Date | Start of the window (inclusive), ISO `YYYY-MM-DD`. Required — missing/malformed returns 422. `startDate` and `start_date` are accepted as aliases.
to = Date.parse('2013-10-20') # Date | End of the window (inclusive), ISO `YYYY-MM-DD`. Required — missing/malformed returns 422. `endDate` and `end_date` are accepted as aliases, or give `number_of_days` instead.
opts = {
  number_of_days: 56, # Integer | Window length in days counted from `from`, instead of `to` — the parameter `GET /v1/channels/booking/availability` takes.
  source: 'stored', # String | `stored` (default): Repull's calendar. `channel`: Booking.com live, per rate plan.
  room_level: true, # Boolean | With `source=channel`: `false` asks Booking.com for its per-rate-plan read instead of the room-level one.
  include: 'channel_data', # String | With `source=channel`, `include=channel_data` adds Booking.com's answer as it came, under `channelData`.
  channel: 'booking', # String | With `source=channel`: which channel to read, when the listing is on both Booking.com and Vrbo.
  vrbo_listing_number: 'vrbo_listing_number_example', # String | With `source=channel` on Vrbo, and with `channels: [\"vrbo\"]` writes: the Vrbo listing number, when the listing is linked to more than one Vrbo unit.
  hotel_id: 'hotel_id_example' # String | With `source=channel`: the Booking.com property, when the listing is published under several.
}

begin
  # Get property availability
  result = api_instance.get_availability(property_id, from, to, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->get_availability: #{e}"
end
```

#### Using the get_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAvailability200Response>, Integer, Hash)> get_availability_with_http_info(property_id, from, to, opts)

```ruby
begin
  # Get property availability
  data, status_code, headers = api_instance.get_availability_with_http_info(property_id, from, to, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAvailability200Response>
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->get_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **Integer** | Repull property id (equal to &#x60;listings.id&#x60;; the same integer used as &#x60;propertyId&#x60; on availability and &#x60;listingId&#x60; on reservations). |  |
| **from** | **Date** | Start of the window (inclusive), ISO &#x60;YYYY-MM-DD&#x60;. Required — missing/malformed returns 422. &#x60;startDate&#x60; and &#x60;start_date&#x60; are accepted as aliases. |  |
| **to** | **Date** | End of the window (inclusive), ISO &#x60;YYYY-MM-DD&#x60;. Required — missing/malformed returns 422. &#x60;endDate&#x60; and &#x60;end_date&#x60; are accepted as aliases, or give &#x60;number_of_days&#x60; instead. |  |
| **number_of_days** | **Integer** | Window length in days counted from &#x60;from&#x60;, instead of &#x60;to&#x60; — the parameter &#x60;GET /v1/channels/booking/availability&#x60; takes. | [optional] |
| **source** | **String** | &#x60;stored&#x60; (default): Repull&#39;s calendar. &#x60;channel&#x60;: Booking.com live, per rate plan. | [optional][default to &#39;stored&#39;] |
| **room_level** | **Boolean** | With &#x60;source&#x3D;channel&#x60;: &#x60;false&#x60; asks Booking.com for its per-rate-plan read instead of the room-level one. | [optional][default to true] |
| **include** | **String** | With &#x60;source&#x3D;channel&#x60;, &#x60;include&#x3D;channel_data&#x60; adds Booking.com&#39;s answer as it came, under &#x60;channelData&#x60;. | [optional] |
| **channel** | **String** | With &#x60;source&#x3D;channel&#x60;: which channel to read, when the listing is on both Booking.com and Vrbo. | [optional] |
| **vrbo_listing_number** | **String** | With &#x60;source&#x3D;channel&#x60; on Vrbo, and with &#x60;channels: [\&quot;vrbo\&quot;]&#x60; writes: the Vrbo listing number, when the listing is linked to more than one Vrbo unit. | [optional] |
| **hotel_id** | **String** | With &#x60;source&#x3D;channel&#x60;: the Booking.com property, when the listing is published under several. | [optional] |

### Return type

[**GetAvailability200Response**](GetAvailability200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_availability_job

> <GetAvailabilityJob200Response> get_availability_job(property_id, job_id, opts)

Get a channel calendar write job

The status of a write `PUT /v1/availability/{propertyId}` with `channels: [\"vrbo\"]` queued — the URL is its `Location` header. Vrbo takes calendar writes at a pace of its own: `queued`, then `done`, `partial` (some nights not written; `stats` says which and why) or `failed`. Same answer as `GET /v1/channels/vrbo/listings/{id}/availability?jobId=`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AvailabilityApi.new
property_id = 56 # Integer | 
job_id = 'job_id_example' # String | The `jobId` the write returned.
opts = {
  vrbo_listing_number: 'vrbo_listing_number_example' # String | The Vrbo listing number, when the listing is linked to more than one Vrbo unit.
}

begin
  # Get a channel calendar write job
  result = api_instance.get_availability_job(property_id, job_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->get_availability_job: #{e}"
end
```

#### Using the get_availability_job_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetAvailabilityJob200Response>, Integer, Hash)> get_availability_job_with_http_info(property_id, job_id, opts)

```ruby
begin
  # Get a channel calendar write job
  data, status_code, headers = api_instance.get_availability_job_with_http_info(property_id, job_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetAvailabilityJob200Response>
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->get_availability_job_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **Integer** |  |  |
| **job_id** | **String** | The &#x60;jobId&#x60; the write returned. |  |
| **vrbo_listing_number** | **String** | The Vrbo listing number, when the listing is linked to more than one Vrbo unit. | [optional] |

### Return type

[**GetAvailabilityJob200Response**](GetAvailabilityJob200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_base_rates

> <GetVrboListingRates200Response> get_listing_base_rates(id, opts)

Get the listing's base rates (Vrbo)

Per night over a date range: the nightly rate, its weekday, the weekly (7–27 nights) and monthly (28+ nights) stay discounts and the minimum stay, read live from Vrbo. Same Vrbo calls and the same answer as `/v1/channels/vrbo/listings/{id}/rates`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AvailabilityApi.new
id = 'id_example' # String | Repull listing id (numeric string) of a listing linked to Vrbo.
opts = {
  vrbo_listing_number: 'vrbo_listing_number_example', # String | The Vrbo listing number to work on, when the listing is linked to more than one Vrbo unit.
  from: Date.parse('2013-10-20'), # Date | First night (default today). `start` is accepted.
  to: Date.parse('2013-10-20'), # Date | Last night (default today + 13 days; at most 3 years). `end` is accepted.
  channel: 'vrbo' # String | The channel whose base rates to read or write. Weekday base rates and stay discounts are Vrbo's; any other value is `422 channel_not_supported`.
}

begin
  # Get the listing's base rates (Vrbo)
  result = api_instance.get_listing_base_rates(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->get_listing_base_rates: #{e}"
end
```

#### Using the get_listing_base_rates_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetVrboListingRates200Response>, Integer, Hash)> get_listing_base_rates_with_http_info(id, opts)

```ruby
begin
  # Get the listing's base rates (Vrbo)
  data, status_code, headers = api_instance.get_listing_base_rates_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetVrboListingRates200Response>
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->get_listing_base_rates_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string) of a listing linked to Vrbo. |  |
| **vrbo_listing_number** | **String** | The Vrbo listing number to work on, when the listing is linked to more than one Vrbo unit. | [optional] |
| **from** | **Date** | First night (default today). &#x60;start&#x60; is accepted. | [optional] |
| **to** | **Date** | Last night (default today + 13 days; at most 3 years). &#x60;end&#x60; is accepted. | [optional] |
| **channel** | **String** | The channel whose base rates to read or write. Weekday base rates and stay discounts are Vrbo&#39;s; any other value is &#x60;422 channel_not_supported&#x60;. | [optional][default to &#39;vrbo&#39;] |

### Return type

[**GetVrboListingRates200Response**](GetVrboListingRates200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_availability

> <ListAvailability200Response> list_availability(listing_ids, from, to, opts)

Get availability for several properties

The calendars of up to 50 listings in one call. Each entry of `data` is what `GET /v1/availability/{propertyId}` returns for that listing; a listing that cannot be read is listed in `errors` with the status and error it would get alone, and the others still answer.  With `source=channel`, listings in the same Booking.com property are read in ONE Booking.com call — a whole property costs what `GET /v1/channels/booking/availability` costs, not one call per room.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AvailabilityApi.new
listing_ids = '12345,98701,98702' # String | Comma-separated listing ids, at most 50.
from = Date.parse('2013-10-20') # Date | Start of the window (inclusive). `start_date` is accepted as an alias.
to = Date.parse('2013-10-20') # Date | End of the window (inclusive). `end_date` is accepted, or give `number_of_days`.
opts = {
  number_of_days: 56, # Integer | Window length counted from `from`, instead of `to`.
  source: 'stored', # String | `stored` (default): Repull's calendar. `channel`: Booking.com live, per rate plan.
  room_level: true, # Boolean | With `source=channel`: `false` asks Booking.com for its per-rate-plan read.
  include: 'channel_data', # String | With `source=channel`: add Booking.com's answer as it came.
  hotel_id: 'hotel_id_example', # String | With `source=channel`: the Booking.com property, when a listing is published under several.
  channel: 'booking' # String | With `source=channel`: which channel to read for a listing on both Booking.com and Vrbo. Without it, such a listing is reported in `errors[]` (`ambiguous_channel`).
}

begin
  # Get availability for several properties
  result = api_instance.list_availability(listing_ids, from, to, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->list_availability: #{e}"
end
```

#### Using the list_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListAvailability200Response>, Integer, Hash)> list_availability_with_http_info(listing_ids, from, to, opts)

```ruby
begin
  # Get availability for several properties
  data, status_code, headers = api_instance.list_availability_with_http_info(listing_ids, from, to, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListAvailability200Response>
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->list_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_ids** | **String** | Comma-separated listing ids, at most 50. |  |
| **from** | **Date** | Start of the window (inclusive). &#x60;start_date&#x60; is accepted as an alias. |  |
| **to** | **Date** | End of the window (inclusive). &#x60;end_date&#x60; is accepted, or give &#x60;number_of_days&#x60;. |  |
| **number_of_days** | **Integer** | Window length counted from &#x60;from&#x60;, instead of &#x60;to&#x60;. | [optional] |
| **source** | **String** | &#x60;stored&#x60; (default): Repull&#39;s calendar. &#x60;channel&#x60;: Booking.com live, per rate plan. | [optional][default to &#39;stored&#39;] |
| **room_level** | **Boolean** | With &#x60;source&#x3D;channel&#x60;: &#x60;false&#x60; asks Booking.com for its per-rate-plan read. | [optional][default to true] |
| **include** | **String** | With &#x60;source&#x3D;channel&#x60;: add Booking.com&#39;s answer as it came. | [optional] |
| **hotel_id** | **String** | With &#x60;source&#x3D;channel&#x60;: the Booking.com property, when a listing is published under several. | [optional] |
| **channel** | **String** | With &#x60;source&#x3D;channel&#x60;: which channel to read for a listing on both Booking.com and Vrbo. Without it, such a listing is reported in &#x60;errors[]&#x60; (&#x60;ambiguous_channel&#x60;). | [optional] |

### Return type

[**ListAvailability200Response**](ListAvailability200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## update_availability

> <UpdateAvailability200Response> update_availability(property_id, update_availability_request)

Set prices, block or unblock dates

Writes the calendar for one property and pushes it to its connected channels — one write path: Repull's calendar is written and Repull's calendar service sends the change to every channel (or the ones `channels` names). A write that only changed our copy would leave the OTA calendars stale and eventually double-book a guest.  **One value set, or different values per night (`operations[]`).** The top-level fields apply to every date in `dates`. To give nights different values — a year of nightly prices, say — send `operations[]` in ONE call, on every channel: each operation has its own nights (`dates`, or `startDate` + `endDate`, inclusive) and its own `available`, `price`, `minNights`, `maxNights`, `closedToArrival`, `closedToDeparture`, `availableUnits`. `dates` entries may also be inclusive ranges (`2026-09-15:2026-09-20`). A night named by two operations takes the later one's values, field by field. Limits: at most 731 operations and 731 distinct nights per call (Airbnb refuses calendar writes spanning more); over either is `422 invalid_params` naming `operations` or `dates`, and nothing is written. With `operations`, every other field goes inside the operations (only `channels` stays at the top).  **How far ahead: 1,095 days.** Repull keeps every listing's calendar up to today + 1,095 days, the same for every channel: a write is stored and pushed for the nights up to that day. Nights after it are not written: the answer counts only the nights written (`dates`; `data.nights` on a Vrbo-only write) and `warning` says how many were left out, on every answer shape. A write whose nights are all later is `422 invalid_params` on `dates` and nothing is written. Send those nights once they come within 1,095 days. A channel's own booking window (how far ahead guests may book) is set on the channel and is separate.  **How each channel gets it.** Repull's calendar is written once and each connected channel gets ONE push for the whole write: Airbnb one calendar batch with every night's values; Booking.com up to 31 nights per request, the requests sent in parallel; Vrbo one calendar job (`queued`); Expedia the room type's nights, recomputed from all its units and sent by its rates & availability push shortly after, consecutive nights with equal values as one range (`queued`) — this is the Expedia write that holds, since the listing calendar is what every later push sends. `synced.channels[]` reports each listing on each channel (`accepted`, `queued`, `failed` with the channel's reason, or `skipped` with why) and `operations` how many operations were applied. `closedToArrival` and `closedToDeparture` reach Airbnb, Booking.com, Vrbo and Expedia. `maxNights` reaches Airbnb and Booking.com; Vrbo and Expedia take no per-night maximum stay.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing's data is kept, but it cannot be read or changed through the API until it is activated. Activating it imports anything it is missing, including its calendar.  **Nights a reservation holds are not opened.** `available: true` (or `availableUnits` above 0) on a night a reservation holds leaves that night unchanged, on every channel, because a second guest could book it. Each such night is listed in `keptClosed` with the reservation, and `warning` is set; every other night is applied as asked. **Room types with several rooms are counted, not closed:** on a Booking.com room type that sells more than one room, `availableUnits` is the rooms to sell that night, and Repull sends at most the rooms left (the room count minus the bookings Repull holds for that night). A night with a booking therefore still takes a lower or equal count and is not listed in `keptClosed`; a higher count is sent as the rooms left. Channels without a room count for the listing (Vrbo, Airbnb without multi-unit) get the night open while at least one room is left. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).  **Limiting the push (`channels`).** `channels: [\"airbnb\", \"vrbo\", …]` sends the change to those channels only. Repull's calendar is still written, so the other channels get the new values on their next push. A `price` on such a write is the price those channels show (their markup is not added). A channel the listing is not on is refused before anything is written. Airbnb-only fields: `busySubtype` on a blocked night (`BLOCKED_BY_HOST`, the default, or `OUTSIDE_RESERVATION`), `notes`, and `minNights` / `maxNights` of -1 (back to the listing default, with `channels: [\"airbnb\"]` only); `availableUnits` on Airbnb multi-unit listings.  **Airbnb only (`channels: [\"airbnb\"]`)** answers as Airbnb's calendar write did: `{ success, keptClosed }`. Airbnb refuses calendar writes on a listing with no pricing model set: on a Full access connection Repull then sets STANDARD (Airbnb's default per-night model) once and the write goes through, with `pricingModelSet: \"STANDARD\"` and a `warning`; when that is not possible the answer is `422 airbnb_pricing_model_required`, whose `fix` is the call that sets the model. This replaces `PUT /v1/channels/airbnb/listings/{id}/availability` with `type: \"calendar\"`, which is now an alias of it.  **Vrbo only (`channels: [\"vrbo\"]`)** answers with the Vrbo calendar job: `202`, the `jobId` and a `Location` header (`GET /v1/availability/{propertyId}/jobs/{jobId}`). Fields: `available`, `price`, `minNights`, `closedToArrival`, `closedToDeparture`. This replaces `PUT /v1/channels/vrbo/listings/{id}/availability`, now an alias of it. Weekday prices and stay discounts: `PUT /v1/listings/{id}/base-rates`.  **One Booking.com rate plan.** With `ratePlanId` (`booking:<id>`) the write goes to that rate plan on Booking.com only — the write `PUT /v1/channels/booking/availability` makes, with the same answer under `rates` and `availability`: `price` or `occupancyPrices`, `minNights`, `maxNights`, `minNightsArrival`, `maxNightsArrival`, the advance booking window `minAdvanceRes` / `maxAdvanceRes` (`\"2D\"`, `\"12H\"`, `\"1D6H\"`, at most `\"360D\"`; `\"0D\"` removes it), `closedToArrival`, `closedToDeparture`, `available` / `closed` (stop-sell), `availableUnits` (rooms to sell), `currency` and `verify` (read back, default `true`). Rate-plan and per-occupancy values are Booking.com's own, so Repull's calendar is not changed by it. `occupancyPrices`, `minNightsArrival`, `maxNightsArrival`, `closed`, `currency` and `verify` need `ratePlanId`. A listing whose Booking.com room is not mapped answers `422 booking_room_not_mapped`, naming `POST /v1/channels/booking/listings/map`. Many listings and rate plans in one call: `PATCH /v1/availability/batch` with `items[]`. Occupancy rules (derived pricing) are on `PATCH /v1/listings/{id}/rate-plans/{ratePlanId}` (`occupancyRules`).  **One Expedia rate plan.** With `ratePlanId: \"expedia:<id>\"` (a plan of the listing's Expedia room type, from `GET /v1/listings/{id}/rate-plans`) the write goes to that plan in Partner Central only and is read back: `occupancyPrices` — a rate per guest count, from 1 to the room type's maximum — on a property that prices by occupancy (`pricingModel: occupancy_based` on the plan), or `price` on one that prices per day (`per_day`); plus `minNights` / `maxNights` (1–28), `closedToArrival`, `closedToDeparture` and `closed` / `available`. `occupancyPrices` on a per-day property, or `price` on an occupancy-based one, is `422 pricing_model_not_supported`, naming the property's `pricingModel` and how to switch. `availableUnits` (the room type's units come from the listing calendar), arrival-based stays, advance windows and `currency` are not Expedia rate-plan values (`422`). The answer has `applied` (`verified`, `mismatch` with the nights in `mismatches`, `partial`, `rejected`) and each range sent. Repull's calendar is not changed, so while the property's rates & availability sync is on the next push of those nights sends the calendar's values (`warning`).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AvailabilityApi.new
property_id = 56 # Integer | 
update_availability_request = Repull::AirbnbOnlyAvailabilityWrite.new({channels: ["airbnb"]}) # UpdateAvailabilityRequest | 

begin
  # Set prices, block or unblock dates
  result = api_instance.update_availability(property_id, update_availability_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->update_availability: #{e}"
end
```

#### Using the update_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateAvailability200Response>, Integer, Hash)> update_availability_with_http_info(property_id, update_availability_request)

```ruby
begin
  # Set prices, block or unblock dates
  data, status_code, headers = api_instance.update_availability_with_http_info(property_id, update_availability_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateAvailability200Response>
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->update_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **Integer** |  |  |
| **update_availability_request** | [**UpdateAvailabilityRequest**](UpdateAvailabilityRequest.md) |  |  |

### Return type

[**UpdateAvailability200Response**](UpdateAvailability200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_listing_base_rates

> <UpdateVrboListingRates200Response> update_listing_base_rates(id, update_listing_base_rates_request, opts)

Set the listing's base rates (Vrbo)

`startDate`, `endDate` (at most 3 years) and any of `nightlyRate` (one price), `weekdayPrices` (`{ sunday … saturday }`; `nightlyRates` is accepted), `weeklyDiscountPercent`, `monthlyDiscountPercent` (0–99). Written to Vrbo and read back. Nightly prices for every channel belong to `PUT /v1/availability/{propertyId}`, whose push to Vrbo may put back a price set here; use base rates for the weekday prices, the stay discounts and nights the calendar does not manage. Same Vrbo calls and the same answer as `/v1/channels/vrbo/listings/{id}/rates`. While the listing's calendar push is writing, the answer is `409 vrbo_calendar_busy` with `retry_after` and nothing is changed.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::AvailabilityApi.new
id = 'id_example' # String | Repull listing id (numeric string) of a listing linked to Vrbo.
update_listing_base_rates_request = Repull::UpdateListingBaseRatesRequest.new({start_date: Date.today, end_date: Date.today}) # UpdateListingBaseRatesRequest | 
opts = {
  vrbo_listing_number: 'vrbo_listing_number_example', # String | The Vrbo listing number to work on, when the listing is linked to more than one Vrbo unit.
  channel: 'vrbo' # String | The channel whose base rates to read or write. Weekday base rates and stay discounts are Vrbo's; any other value is `422 channel_not_supported`.
}

begin
  # Set the listing's base rates (Vrbo)
  result = api_instance.update_listing_base_rates(id, update_listing_base_rates_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->update_listing_base_rates: #{e}"
end
```

#### Using the update_listing_base_rates_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateVrboListingRates200Response>, Integer, Hash)> update_listing_base_rates_with_http_info(id, update_listing_base_rates_request, opts)

```ruby
begin
  # Set the listing's base rates (Vrbo)
  data, status_code, headers = api_instance.update_listing_base_rates_with_http_info(id, update_listing_base_rates_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateVrboListingRates200Response>
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->update_listing_base_rates_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Repull listing id (numeric string) of a listing linked to Vrbo. |  |
| **update_listing_base_rates_request** | [**UpdateListingBaseRatesRequest**](UpdateListingBaseRatesRequest.md) |  |  |
| **vrbo_listing_number** | **String** | The Vrbo listing number to work on, when the listing is linked to more than one Vrbo unit. | [optional] |
| **channel** | **String** | The channel whose base rates to read or write. Weekday base rates and stay discounts are Vrbo&#39;s; any other value is &#x60;422 channel_not_supported&#x60;. | [optional][default to &#39;vrbo&#39;] |

### Return type

[**UpdateVrboListingRates200Response**](UpdateVrboListingRates200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json

