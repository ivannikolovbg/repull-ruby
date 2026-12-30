# Repull::RatePlansApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**create_listing_rate_plan**](RatePlansApi.md#create_listing_rate_plan) | **POST** /v1/listings/{id}/rate-plans | Create a rate plan |
| [**deactivate_listing_rate_plan**](RatePlansApi.md#deactivate_listing_rate_plan) | **DELETE** /v1/listings/{id}/rate-plans/{ratePlanId} | Deactivate a rate plan |
| [**get_listing_rate_plan**](RatePlansApi.md#get_listing_rate_plan) | **GET** /v1/listings/{id}/rate-plans/{ratePlanId} | Get a rate plan |
| [**get_listing_rate_plan_catalog**](RatePlansApi.md#get_listing_rate_plan_catalog) | **GET** /v1/listings/{id}/rate-plans/catalog | Rate plan catalog |
| [**list_listing_rate_plans**](RatePlansApi.md#list_listing_rate_plans) | **GET** /v1/listings/{id}/rate-plans | List a listing&#39;s rate plans |
| [**update_listing_rate_plan**](RatePlansApi.md#update_listing_rate_plan) | **PATCH** /v1/listings/{id}/rate-plans/{ratePlanId} | Update a rate plan |


## create_listing_rate_plan

> <RatePlanResponse> create_listing_rate_plan(id, rate_plan_create_request)

Create a rate plan

Creates a rate plan on the listing's Booking.com property or Expedia room type. Read `GET /v1/listings/{id}/rate-plans/catalog` first.  **Booking.com:** `type: standalone` or `derived`. A derived plan follows its parent's price with `adjustPercent` (-10 = 10% cheaper) and, by default, its restrictions and closed dates; it can't derive from another derived plan. Set `mealPlan` and `cancellationPolicy` (a property holds at most 7 cancellation policies). The plan is linked to the rooms of `listingIds` (default: this listing) and is sold there right away. The calendar keeps pricing the plan it already priced: a new plan never takes over the listing calendar.  **Expedia:** a standalone plan takes the fields of `POST /v1/channels/expedia/listings/{id}/rates` (`name`, `baseRate`, …). A derived plan takes the Booking.com shape — `type: derived`, `derived: { parentRatePlanId, adjustPercent, kind }` — and Partner Central makes it as a linked child of the parent (a standalone plan of the listing's room type): `kind: non_refundable` (sold to every traveler, non-refundable; `cancellationPolicy: \"non_refundable\"` alone means this kind) or `kind: package` (sold only in Expedia packages, under the parent's policy). It is priced at a percent off the parent (`adjustPercent` below 0, within Partner Central's limits for the property; there is no fixed-amount derived plan) and always follows the parent's rate, restrictions and closed dates. Partner Central names it after its parent (`name` is not applied; rename it with PATCH). **One discount per kind and room type:** a discount different from the one the room type's other plans of that kind use changes them too — send `confirm: true` (they are listed in `alsoChanged`), otherwise `422 confirmation_required`. Anything Partner Central can't do (a price above the parent, a fixed amount, unlinked restrictions, another cancellation policy, meal plans, other listings) is `422 invalid_params` naming the field; an ineligible parent is `422 parent_not_found`; a `non_refundable` plan on a room type with no refundable standalone plan is `422 no_refundable_parent`. Where Partner Central doesn't offer linked plans on the property right now (it answers with its own error), a derived create is `422 derived_not_available` and the catalog says `capabilities.derived: false` with `derived.reason`; set the plan up in Partner Central or try again later. When Partner Central can't say which plans are derived, `GET …/rate-plans` says so in `linkErrors` and `warnings`.  Refusals: `409 rate_plan_name_taken`, `422 rate_plan_limit` (200 active plans), `422 cancellation_policy_limit`, `422 parent_not_found`, `422 parent_is_derived`, `422 listings_not_same_property`, `422 not_available_on_extranet`, `422 rate_plans_not_supported` (Airbnb, Vrbo). `502 rate_plan_partial`: the plan was created but a room link failed — the plan is in `ratePlan`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::RatePlansApi.new
id = 56 # Integer | Listing ID
rate_plan_create_request = Repull::RatePlanCreateRequest.new({channel: 'channel_example', name: 'name_example'}) # RatePlanCreateRequest | 

begin
  # Create a rate plan
  result = api_instance.create_listing_rate_plan(id, rate_plan_create_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->create_listing_rate_plan: #{e}"
end
```

#### Using the create_listing_rate_plan_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RatePlanResponse>, Integer, Hash)> create_listing_rate_plan_with_http_info(id, rate_plan_create_request)

```ruby
begin
  # Create a rate plan
  data, status_code, headers = api_instance.create_listing_rate_plan_with_http_info(id, rate_plan_create_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RatePlanResponse>
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->create_listing_rate_plan_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |
| **rate_plan_create_request** | [**RatePlanCreateRequest**](RatePlanCreateRequest.md) |  |  |

### Return type

[**RatePlanResponse**](RatePlanResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## deactivate_listing_rate_plan

> <RatePlanResponse> deactivate_listing_rate_plan(id, rate_plan_id, opts)

Deactivate a rate plan

Deactivates the plan: the channel stops selling it and keeps it, inactive (list it with `status=inactive`; reactivate with `PATCH {\"active\": true}`). Returns the plan with `active: false`.  Refused with `409 rate_plan_has_reservations` while upcoming bookings (not yet checked out) were made on the plan — they are listed in `reservations` — and with `409 calendar_plan_protected` for the plan the listing calendar prices.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::RatePlansApi.new
id = 56 # Integer | Listing ID
rate_plan_id = 'rate_plan_id_example' # String | The plan's `id`, e.g. `booking:70596571` or `expedia:123`. A bare number works when the listing is on only one of the two channels.
opts = {
  property_id: 'property_id_example' # String | Booking.com property (Hotel ID), when the listing is on several.
}

begin
  # Deactivate a rate plan
  result = api_instance.deactivate_listing_rate_plan(id, rate_plan_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->deactivate_listing_rate_plan: #{e}"
end
```

#### Using the deactivate_listing_rate_plan_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RatePlanResponse>, Integer, Hash)> deactivate_listing_rate_plan_with_http_info(id, rate_plan_id, opts)

```ruby
begin
  # Deactivate a rate plan
  data, status_code, headers = api_instance.deactivate_listing_rate_plan_with_http_info(id, rate_plan_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RatePlanResponse>
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->deactivate_listing_rate_plan_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |
| **rate_plan_id** | **String** | The plan&#39;s &#x60;id&#x60;, e.g. &#x60;booking:70596571&#x60; or &#x60;expedia:123&#x60;. A bare number works when the listing is on only one of the two channels. |  |
| **property_id** | **String** | Booking.com property (Hotel ID), when the listing is on several. | [optional] |

### Return type

[**RatePlanResponse**](RatePlanResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_rate_plan

> <RatePlanResponse> get_listing_rate_plan(id, rate_plan_id, opts)

Get a rate plan

One rate plan of the listing, read live from the channel.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::RatePlansApi.new
id = 56 # Integer | Listing ID
rate_plan_id = 'rate_plan_id_example' # String | The plan's `id`, e.g. `booking:70596571` or `expedia:123`. A bare number works when the listing is on only one of the two channels.
opts = {
  property_id: 'property_id_example' # String | Booking.com property (Hotel ID), when the listing is on several.
}

begin
  # Get a rate plan
  result = api_instance.get_listing_rate_plan(id, rate_plan_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->get_listing_rate_plan: #{e}"
end
```

#### Using the get_listing_rate_plan_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RatePlanResponse>, Integer, Hash)> get_listing_rate_plan_with_http_info(id, rate_plan_id, opts)

```ruby
begin
  # Get a rate plan
  data, status_code, headers = api_instance.get_listing_rate_plan_with_http_info(id, rate_plan_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RatePlanResponse>
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->get_listing_rate_plan_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |
| **rate_plan_id** | **String** | The plan&#39;s &#x60;id&#x60;, e.g. &#x60;booking:70596571&#x60; or &#x60;expedia:123&#x60;. A bare number works when the listing is on only one of the two channels. |  |
| **property_id** | **String** | Booking.com property (Hotel ID), when the listing is on several. | [optional] |

### Return type

[**RatePlanResponse**](RatePlanResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_listing_rate_plan_catalog

> <RatePlanCatalogResponse> get_listing_rate_plan_catalog(id, opts)

Rate plan catalog

Per channel the listing is on (Booking.com, Expedia): what can be created, the meal plans and cancellation policies a plan can take (`onProperty`: the Booking.com property already holds that policy), the limits (200 active rate plans and 7 cancellation policies per Booking.com property) and the calendar plan.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::RatePlansApi.new
id = 56 # Integer | Listing ID
opts = {
  property_id: 'property_id_example' # String | Booking.com property (Hotel ID), when the listing is on several.
}

begin
  # Rate plan catalog
  result = api_instance.get_listing_rate_plan_catalog(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->get_listing_rate_plan_catalog: #{e}"
end
```

#### Using the get_listing_rate_plan_catalog_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RatePlanCatalogResponse>, Integer, Hash)> get_listing_rate_plan_catalog_with_http_info(id, opts)

```ruby
begin
  # Rate plan catalog
  data, status_code, headers = api_instance.get_listing_rate_plan_catalog_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RatePlanCatalogResponse>
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->get_listing_rate_plan_catalog_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |
| **property_id** | **String** | Booking.com property (Hotel ID), when the listing is on several. | [optional] |

### Return type

[**RatePlanCatalogResponse**](RatePlanCatalogResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_listing_rate_plans

> <RatePlanListResponse> list_listing_rate_plans(id, opts)

List a listing's rate plans

The Booking.com and Expedia rate plans of the listing, in one model. A Booking.com plan belongs to the property (`scope: property`) and is sold on the rooms in `rooms`; `isCalendarPlan` marks the plan the listing calendar prices. Derived plans follow their parent's price; standalone plans other than the calendar plan are priced with `PUT /v1/channels/booking/availability` (`rateId` = `channelRatePlanId`).  The id (`booking:70596571`) is the value reservations carry in `financials.ratePlan.id`.  Airbnb and Vrbo have no rate plans: `channel=airbnb` or `channel=vrbo` is `422 rate_plans_not_supported`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::RatePlansApi.new
id = 56 # Integer | Listing ID
opts = {
  channel: 'booking', # String | Only this channel's plans. Default: every channel the listing is on.
  status: 'active', # String | `active` (default), `inactive` (deactivated) or `all`.
  property_id: 'property_id_example' # String | Booking.com property (Hotel ID). Needed only when the listing has a room on several Booking.com properties.
}

begin
  # List a listing's rate plans
  result = api_instance.list_listing_rate_plans(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->list_listing_rate_plans: #{e}"
end
```

#### Using the list_listing_rate_plans_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RatePlanListResponse>, Integer, Hash)> list_listing_rate_plans_with_http_info(id, opts)

```ruby
begin
  # List a listing's rate plans
  data, status_code, headers = api_instance.list_listing_rate_plans_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RatePlanListResponse>
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->list_listing_rate_plans_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |
| **channel** | **String** | Only this channel&#39;s plans. Default: every channel the listing is on. | [optional] |
| **status** | **String** | &#x60;active&#x60; (default), &#x60;inactive&#x60; (deactivated) or &#x60;all&#x60;. | [optional][default to &#39;active&#39;] |
| **property_id** | **String** | Booking.com property (Hotel ID). Needed only when the listing has a room on several Booking.com properties. | [optional] |

### Return type

[**RatePlanListResponse**](RatePlanListResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## update_listing_rate_plan

> <RatePlanResponse> update_listing_rate_plan(id, rate_plan_id, rate_plan_update_request, opts)

Update a rate plan

Changes what you send. **Booking.com:** `name`; `derived` (merged into the current settings; a standalone plan other than the calendar plan becomes derived with `parentRatePlanId` and `adjustPercent`); `mealPlan` and `cancellationPolicy` (applied on every room the plan is sold on); `listingIds` (the full set of linked listings: new ones are linked, missing ones unlinked); `active` (`false` deactivates like DELETE, `true` reactivates and links the plan to its rooms again); `pricingType` (`standard`, `rlo`, `obp`, `los`, with `maxOccupancy` for `rlo`) on every room the plan is sold on.  **Changing the pricing type removes the plan's prices on Booking.com.** Booking.com deletes the existing prices of each room-rate whose pricing type changes. Send `\"confirm\": true` to go ahead; without it the request is refused with `422 confirmation_required` and nothing is sent. The answer's `pricingTypeChange` says which rooms changed and `pricesRemoved`; send the prices again afterwards (`PUT /v1/availability/{propertyId}`). `rlo` is one price with occupancy offsets (Booking.com sets it with the room-rate's max occupancy — the room's max adults unless you send `maxOccupancy`); `obp` and `los` work only where Booking.com has enabled them for the property (otherwise `422 booking_rejected` with Booking.com's reason). Sending the type a room already has changes nothing.  The calendar plan can't be made derived, unlinked from its room or deactivated: `409 calendar_plan_protected`.  **Occupancy rules (Booking.com):** `occupancyRules: { leadingOccupancy, occupancies: [{ persons, additional | percentage, round? }] }`, sent on its own, sets the prices for fewer guests (derived pricing) — the write `PUT /v1/channels/booking/availability` with `type: \"derived-pricing\"` makes. The list replaces the rate plan's rules; `leadingOccupancy` must be the rate plan's `maxPersons`. The answer has `applied` (`verified` when read back) and the rules Booking.com holds.  **Expedia:** the fields of `PUT /v1/channels/expedia/listings/{id}/rates/{ratePlanId}`, and `active`. On a derived plan, `derived: { adjustPercent }` sent on its own (with `confirm` at most) changes its discount; Partner Central keeps one discount per kind and room type, so while other plans of that kind use the old one it needs `confirm: true` (they move too and are listed in `alsoChanged`). A derived plan can't change parent or kind, and a standalone plan can't become derived (`422`): create a new derived plan instead.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::RatePlansApi.new
id = 56 # Integer | Listing ID
rate_plan_id = 'rate_plan_id_example' # String | The plan's `id`, e.g. `booking:70596571` or `expedia:123`. A bare number works when the listing is on only one of the two channels.
rate_plan_update_request = Repull::RatePlanUpdateRequest.new # RatePlanUpdateRequest | 
opts = {
  property_id: 'property_id_example' # String | Booking.com property (Hotel ID), when the listing is on several.
}

begin
  # Update a rate plan
  result = api_instance.update_listing_rate_plan(id, rate_plan_id, rate_plan_update_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->update_listing_rate_plan: #{e}"
end
```

#### Using the update_listing_rate_plan_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RatePlanResponse>, Integer, Hash)> update_listing_rate_plan_with_http_info(id, rate_plan_id, rate_plan_update_request, opts)

```ruby
begin
  # Update a rate plan
  data, status_code, headers = api_instance.update_listing_rate_plan_with_http_info(id, rate_plan_id, rate_plan_update_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RatePlanResponse>
rescue Repull::ApiError => e
  puts "Error when calling RatePlansApi->update_listing_rate_plan_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Listing ID |  |
| **rate_plan_id** | **String** | The plan&#39;s &#x60;id&#x60;, e.g. &#x60;booking:70596571&#x60; or &#x60;expedia:123&#x60;. A bare number works when the listing is on only one of the two channels. |  |
| **rate_plan_update_request** | [**RatePlanUpdateRequest**](RatePlanUpdateRequest.md) |  |  |
| **property_id** | **String** | Booking.com property (Hotel ID), when the listing is on several. | [optional] |

### Return type

[**RatePlanResponse**](RatePlanResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json

