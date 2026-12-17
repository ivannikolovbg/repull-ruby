# Repull::AvailabilityApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**batch_update_availability**](AvailabilityApi.md#batch_update_availability) | **PATCH** /v1/availability/batch | Update availability across many properties |
| [**get_availability**](AvailabilityApi.md#get_availability) | **GET** /v1/availability/{propertyId} | Get property availability |
| [**update_availability**](AvailabilityApi.md#update_availability) | **PUT** /v1/availability/{propertyId} | Set prices, block or unblock dates |


## batch_update_availability

> <AvailabilityWriteResult> batch_update_availability(availability_batch_write_request)

Update availability across many properties

Applies ONE settings object across up to 500 properties and pushes the result to every connected channel.  Ownership is checked before anything is written: a batch containing a property from another workspace is refused as a whole and names the offending ids, rather than being partially applied.  Per-property *different* values are separate calls — presenting them as one request would be a false claim about atomicity.  Returns `403 listing_inactive` naming every inactive listing when any listing in the request is inactive; nothing is written.  **Nights a reservation holds are not opened.** `available: true` (or `availableUnits` above 0) on a night a reservation holds leaves that night unchanged, because a second guest could book it. Each such night is listed in `keptClosed` with the reservation, and `warning` is set; every other night is applied as asked. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).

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
availability_batch_write_request = Repull::AvailabilityBatchWriteRequest.new({dates: [Date.today], property_ids: [37]}) # AvailabilityBatchWriteRequest | 

begin
  # Update availability across many properties
  result = api_instance.batch_update_availability(availability_batch_write_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->batch_update_availability: #{e}"
end
```

#### Using the batch_update_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AvailabilityWriteResult>, Integer, Hash)> batch_update_availability_with_http_info(availability_batch_write_request)

```ruby
begin
  # Update availability across many properties
  data, status_code, headers = api_instance.batch_update_availability_with_http_info(availability_batch_write_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AvailabilityWriteResult>
rescue Repull::ApiError => e
  puts "Error when calling AvailabilityApi->batch_update_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **availability_batch_write_request** | [**AvailabilityBatchWriteRequest**](AvailabilityBatchWriteRequest.md) |  |  |

### Return type

[**AvailabilityWriteResult**](AvailabilityWriteResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## get_availability

> <PropertyAvailability> get_availability(property_id, from, to, opts)

Get property availability

Channel-agnostic day-by-day availability calendar for a property over a date window. Returns a thin per-date shape — `{ date, available, price, minNights, availableUnits }` — projected from the property calendar. `availableUnits` is 1 or 0 for a single home, and the units left for a listing with units (a Mews or Cloudbeds room type, a Guesty multi-unit listing). On such a listing each day also carries `units: [{ id, available }]` — which unit is free that night, with the ids of the listing's `units[]` and a reservation's `unit`.  The `from` and `to` query params are **required** (ISO `YYYY-MM-DD`, inclusive) — omitting or malforming either returns 422. The window is capped at 366 days; longer ranges are truncated to the first 366 days.  **`days` contains only the dates we actually hold calendar data for.** Requested dates with no calendar row are listed in `coverage.missingDates` — their availability is unknown. Never treat a missing date as bookable: this endpoint deliberately does not synthesise availability, because a fabricated open date can be double-booked. A property with no calendar still returns a real 200 (`days: []`, every date in `coverage.missingDates`), never a 404 — 404 means the property id does not exist or belongs to a different workspace.  Each day carries availability, units left, price, min-nights, `maxNights`, `closedToArrival`, `closedToDeparture`, `availabilityType` (`available`, `booked` or `blocked`) and the night's `notes` — the stored calendar the Airbnb channel read (`GET /v1/channels/airbnb/listings/{id}/availability`) returned, from the same rows. It does not expose Booking.com's per-rate-plan restrictions or the dedicated stop-sell flag; for those per rate plan use the channel routes: `GET`/`PUT /v1/channels/booking/availability` (with the room + rate ids from `GET /v1/channels/booking/properties/{id}/rooms`). To **write** calendar values — price, availability, minimum and maximum stay, closed to arrival and closed to departure — use `PUT /v1/availability/{propertyId}` (or `PATCH /v1/availability/batch`), which updates the property calendar and pushes to its connected channels; channel-only settings stay on the channel routes.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing keeps syncing, but cannot be read or changed through the API until it is activated.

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
  number_of_days: 56 # Integer | Window length in days counted from `from`, instead of `to` — the parameter `GET /v1/channels/booking/availability` takes.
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

> <Array(<PropertyAvailability>, Integer, Hash)> get_availability_with_http_info(property_id, from, to, opts)

```ruby
begin
  # Get property availability
  data, status_code, headers = api_instance.get_availability_with_http_info(property_id, from, to, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <PropertyAvailability>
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

### Return type

[**PropertyAvailability**](PropertyAvailability.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## update_availability

> <UpdateAvailability200Response> update_availability(property_id, update_availability_request)

Set prices, block or unblock dates

Writes the calendar for one property AND pushes to every connected channel in the same step. A write that only changed our copy would leave the OTA calendars stale and eventually double-book a guest.  The fields apply to every date in `dates`; to give nights different values, send one request per group of nights. `closedToArrival` and `closedToDeparture` reach Airbnb, Booking.com and Vrbo. `maxNights` reaches Airbnb and Booking.com; Vrbo has no per-date maximum stay.  Returns `403 listing_inactive` when the listing is inactive. An inactive listing keeps syncing, but cannot be read or changed through the API until it is activated.  **Nights a reservation holds are not opened.** `available: true` (or `availableUnits` above 0) on a night a reservation holds leaves that night unchanged, because a second guest could book it. Each such night is listed in `keptClosed` with the reservation, and `warning` is set; every other night is applied as asked. To release a booked night, cancel the reservation: `POST /v1/reservations/{id}/cancel` (with `scope: \"repull\"` for a channel booking).  **Airbnb only (`channels: [\"airbnb\"]`).** Writes Airbnb's calendar without touching other channels, with everything Airbnb's calendar takes: date ranges (`startDate` + `endDate`, inclusive, or ranges inside `dates` as `2026-09-15:2026-09-20`), `busySubtype` on a blocked night (`BLOCKED_BY_HOST`, the default, or `OUTSIDE_RESERVATION`), `notes`, and several changes in one call (`operations[]`, each with its own dates). Fields per change: `available`, `price`, `minNights`, `maxNights` (-1 = back to the listing default), `closedToArrival`, `closedToDeparture`, `availableUnits` (Airbnb multi-unit listings). Repull's calendar is updated once Airbnb accepts; a night a reservation holds stays closed in Repull's calendar and is listed in `keptClosed`. Like any channel-only change, the next calendar push from Repull sends Repull's own values to Airbnb again. This replaces `PUT /v1/channels/airbnb/listings/{id}/availability` with `type: \"calendar\"`.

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

