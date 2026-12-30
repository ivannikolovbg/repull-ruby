# Repull::ExpediaApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**act_on_expedia_reservation**](ExpediaApi.md#act_on_expedia_reservation) | **POST** /v1/channels/expedia/reservations/{code} | Act on an Expedia booking |
| [**add_expedia_listing_photos**](ExpediaApi.md#add_expedia_listing_photos) | **POST** /v1/channels/expedia/listings/{id}/photos | Add photos |
| [**add_expedia_listing_video**](ExpediaApi.md#add_expedia_listing_video) | **POST** /v1/channels/expedia/listings/{id}/videos | Add the property video |
| [**add_expedia_photos**](ExpediaApi.md#add_expedia_photos) | **POST** /v1/channels/expedia/properties/{propertyId}/photos | Add photos to an Expedia property |
| [**bulk_update_expedia_listing_rates**](ExpediaApi.md#bulk_update_expedia_listing_rates) | **POST** /v1/channels/expedia/listings/{id}/rates/bulk | Bulk rates &amp; restrictions |
| [**create_expedia_alteration**](ExpediaApi.md#create_expedia_alteration) | **POST** /v1/channels/expedia/alterations | Change an Expedia booking&#39;s dates |
| [**create_expedia_listing_cancellation_policy**](ExpediaApi.md#create_expedia_listing_cancellation_policy) | **POST** /v1/channels/expedia/listings/{id}/cancellation | Create a cancellation policy |
| [**create_expedia_listing_closure**](ExpediaApi.md#create_expedia_listing_closure) | **POST** /v1/channels/expedia/listings/{id}/closures | Close the property temporarily |
| [**create_expedia_listing_rate_plan**](ExpediaApi.md#create_expedia_listing_rate_plan) | **POST** /v1/channels/expedia/listings/{id}/rates | Create a rate plan |
| [**create_expedia_property**](ExpediaApi.md#create_expedia_property) | **POST** /v1/channels/expedia/properties | Create an Expedia property |
| [**delete_expedia_listing_photos**](ExpediaApi.md#delete_expedia_listing_photos) | **DELETE** /v1/channels/expedia/listings/{id}/photos | Delete photos |
| [**delete_expedia_listing_rate_plan**](ExpediaApi.md#delete_expedia_listing_rate_plan) | **DELETE** /v1/channels/expedia/listings/{id}/rates/{ratePlanId} | Delete a rate plan |
| [**delete_expedia_listing_room**](ExpediaApi.md#delete_expedia_listing_room) | **DELETE** /v1/channels/expedia/listings/{id}/rooms | Delete the room type on Expedia |
| [**delete_expedia_listing_video**](ExpediaApi.md#delete_expedia_listing_video) | **DELETE** /v1/channels/expedia/listings/{id}/videos | Delete the property video |
| [**get_expedia_connection**](ExpediaApi.md#get_expedia_connection) | **GET** /v1/channels/expedia/connection | Get the Expedia connection state |
| [**get_expedia_job**](ExpediaApi.md#get_expedia_job) | **GET** /v1/channels/expedia/jobs/{jobId} | Get an Expedia job |
| [**get_expedia_listing_amenities**](ExpediaApi.md#get_expedia_listing_amenities) | **GET** /v1/channels/expedia/listings/{id}/amenities | Read the amenities |
| [**get_expedia_listing_availability**](ExpediaApi.md#get_expedia_listing_availability) | **GET** /v1/channels/expedia/listings/{id}/availability | Get the listing&#39;s Expedia availability |
| [**get_expedia_listing_booking_settings**](ExpediaApi.md#get_expedia_listing_booking_settings) | **GET** /v1/channels/expedia/listings/{id}/booking-settings | Read the booking settings |
| [**get_expedia_listing_checkin_guide**](ExpediaApi.md#get_expedia_listing_checkin_guide) | **GET** /v1/channels/expedia/listings/{id}/checkin-guide | Read the check-in / check-out guide |
| [**get_expedia_listing_checkout_guide**](ExpediaApi.md#get_expedia_listing_checkout_guide) | **GET** /v1/channels/expedia/listings/{id}/checkout-guide | Read the check-out instructions |
| [**get_expedia_listing_closures**](ExpediaApi.md#get_expedia_listing_closures) | **GET** /v1/channels/expedia/listings/{id}/closures | Read the closures |
| [**get_expedia_listing_connectivity**](ExpediaApi.md#get_expedia_listing_connectivity) | **GET** /v1/channels/expedia/listings/{id}/connectivity | Read the connectivity settings |
| [**get_expedia_listing_content**](ExpediaApi.md#get_expedia_listing_content) | **GET** /v1/channels/expedia/listings/{id}/content | Read every content section of the Expedia property |
| [**get_expedia_listing_descriptions**](ExpediaApi.md#get_expedia_listing_descriptions) | **GET** /v1/channels/expedia/listings/{id}/descriptions | Descriptions (not editable on Expedia) |
| [**get_expedia_listing_details**](ExpediaApi.md#get_expedia_listing_details) | **GET** /v1/channels/expedia/listings/{id}/details | Read the property details |
| [**get_expedia_listing_fees**](ExpediaApi.md#get_expedia_listing_fees) | **GET** /v1/channels/expedia/listings/{id}/fees | Read the fees |
| [**get_expedia_listing_house_rules**](ExpediaApi.md#get_expedia_listing_house_rules) | **GET** /v1/channels/expedia/listings/{id}/house-rules | Read the house rules |
| [**get_expedia_listing_location**](ExpediaApi.md#get_expedia_listing_location) | **GET** /v1/channels/expedia/listings/{id}/location | Read the property location |
| [**get_expedia_listing_payment_terms**](ExpediaApi.md#get_expedia_listing_payment_terms) | **GET** /v1/channels/expedia/listings/{id}/payment-terms | Read the payment terms |
| [**get_expedia_listing_permits**](ExpediaApi.md#get_expedia_listing_permits) | **GET** /v1/channels/expedia/listings/{id}/permits | Read the registration / permits |
| [**get_expedia_listing_points_of_interest**](ExpediaApi.md#get_expedia_listing_points_of_interest) | **GET** /v1/channels/expedia/listings/{id}/points-of-interest | Read the points of interest |
| [**get_expedia_listing_pricing**](ExpediaApi.md#get_expedia_listing_pricing) | **GET** /v1/channels/expedia/listings/{id}/pricing | Get the listing&#39;s Expedia prices |
| [**get_expedia_listing_quality**](ExpediaApi.md#get_expedia_listing_quality) | **GET** /v1/channels/expedia/listings/{id}/quality | Read the content score |
| [**get_expedia_listing_rate_insights**](ExpediaApi.md#get_expedia_listing_rate_insights) | **GET** /v1/channels/expedia/listings/{id}/rate-insights | Read rate insights |
| [**get_expedia_listing_rate_plan**](ExpediaApi.md#get_expedia_listing_rate_plan) | **GET** /v1/channels/expedia/listings/{id}/rates/{ratePlanId} | Read a rate plan |
| [**get_expedia_listing_room**](ExpediaApi.md#get_expedia_listing_room) | **GET** /v1/channels/expedia/listings/{id}/rooms | Read the room type |
| [**get_expedia_property**](ExpediaApi.md#get_expedia_property) | **GET** /v1/channels/expedia/properties/{propertyId} | Get an Expedia property |
| [**get_expedia_reservation**](ExpediaApi.md#get_expedia_reservation) | **GET** /v1/channels/expedia/reservations/{code} | Read an Expedia booking |
| [**get_expedia_reservation_access_instructions**](ExpediaApi.md#get_expedia_reservation_access_instructions) | **GET** /v1/channels/expedia/reservations/{code}/access-instructions | Read the arrival instructions |
| [**list_expedia_listing_cancellation_policies**](ExpediaApi.md#list_expedia_listing_cancellation_policies) | **GET** /v1/channels/expedia/listings/{id}/cancellation | List the cancellation policies |
| [**list_expedia_listing_photos**](ExpediaApi.md#list_expedia_listing_photos) | **GET** /v1/channels/expedia/listings/{id}/photos | List the Expedia photos |
| [**list_expedia_listing_rate_plans**](ExpediaApi.md#list_expedia_listing_rate_plans) | **GET** /v1/channels/expedia/listings/{id}/rates | List the rate plans |
| [**list_expedia_listing_videos**](ExpediaApi.md#list_expedia_listing_videos) | **GET** /v1/channels/expedia/listings/{id}/videos | Read the property video |
| [**list_expedia_properties**](ExpediaApi.md#list_expedia_properties) | **GET** /v1/channels/expedia/properties | List Expedia properties |
| [**list_expedia_transactions**](ExpediaApi.md#list_expedia_transactions) | **GET** /v1/channels/expedia/transactions | Payments from Expedia |
| [**patch_expedia_listing_connectivity**](ExpediaApi.md#patch_expedia_listing_connectivity) | **PATCH** /v1/channels/expedia/listings/{id}/connectivity | Turn Rate Auto-Renewal off or on (PATCH) |
| [**refresh_expedia_property**](ExpediaApi.md#refresh_expedia_property) | **POST** /v1/channels/expedia/properties/{propertyId}/refresh | Re-read an Expedia property |
| [**remove_expedia_listing_closure**](ExpediaApi.md#remove_expedia_listing_closure) | **DELETE** /v1/channels/expedia/listings/{id}/closures | Remove the temporary closure |
| [**reorder_expedia_listing_photos**](ExpediaApi.md#reorder_expedia_listing_photos) | **PUT** /v1/channels/expedia/listings/{id}/photos/order | Reorder the photos |
| [**request_expedia_listing_details_change**](ExpediaApi.md#request_expedia_listing_details_change) | **PUT** /v1/channels/expedia/listings/{id}/details | Request a name or phone change |
| [**request_expedia_listing_location_change**](ExpediaApi.md#request_expedia_listing_location_change) | **PUT** /v1/channels/expedia/listings/{id}/location | Request an address change |
| [**request_expedia_review**](ExpediaApi.md#request_expedia_review) | **POST** /v1/channels/expedia/reviews/{id}/request-review | Ask a guest for a review |
| [**save_expedia_room_type**](ExpediaApi.md#save_expedia_room_type) | **POST** /v1/channels/expedia/properties/{propertyId}/room-types | Create or update an Expedia room type |
| [**set_expedia_listing_cover_photo**](ExpediaApi.md#set_expedia_listing_cover_photo) | **PUT** /v1/channels/expedia/listings/{id}/photos/cover | Set the cover photo |
| [**set_expedia_listing_rate_plan_status**](ExpediaApi.md#set_expedia_listing_rate_plan_status) | **PUT** /v1/channels/expedia/listings/{id}/rates/{ratePlanId}/status | Activate or deactivate a rate plan |
| [**set_expedia_property_offline**](ExpediaApi.md#set_expedia_property_offline) | **POST** /v1/channels/expedia/properties/{propertyId}/offline | Close the property&#39;s room types |
| [**set_expedia_property_online**](ExpediaApi.md#set_expedia_property_online) | **POST** /v1/channels/expedia/properties/{propertyId}/online | Reopen the property&#39;s room types |
| [**set_expedia_reservation_access_instructions**](ExpediaApi.md#set_expedia_reservation_access_instructions) | **PUT** /v1/channels/expedia/reservations/{code}/access-instructions | Set the arrival instructions |
| [**set_expedia_sync**](ExpediaApi.md#set_expedia_sync) | **PUT** /v1/channels/expedia/properties/{propertyId}/sync | Turn Expedia rates &amp; availability sync on or off |
| [**update_expedia_listing_amenities**](ExpediaApi.md#update_expedia_listing_amenities) | **PUT** /v1/channels/expedia/listings/{id}/amenities | Update an amenity module |
| [**update_expedia_listing_availability**](ExpediaApi.md#update_expedia_listing_availability) | **PUT** /v1/channels/expedia/listings/{id}/availability | Set the listing&#39;s Expedia availability |
| [**update_expedia_listing_booking_settings**](ExpediaApi.md#update_expedia_listing_booking_settings) | **PUT** /v1/channels/expedia/listings/{id}/booking-settings | Update the booking settings |
| [**update_expedia_listing_cancellation_policy**](ExpediaApi.md#update_expedia_listing_cancellation_policy) | **PUT** /v1/channels/expedia/listings/{id}/cancellation | Update a cancellation policy |
| [**update_expedia_listing_checkin_guide**](ExpediaApi.md#update_expedia_listing_checkin_guide) | **PUT** /v1/channels/expedia/listings/{id}/checkin-guide | Update the check-in / check-out guide |
| [**update_expedia_listing_connectivity**](ExpediaApi.md#update_expedia_listing_connectivity) | **PUT** /v1/channels/expedia/listings/{id}/connectivity | Turn Rate Auto-Renewal off or on |
| [**update_expedia_listing_descriptions**](ExpediaApi.md#update_expedia_listing_descriptions) | **PUT** /v1/channels/expedia/listings/{id}/descriptions | Descriptions (not editable on Expedia) |
| [**update_expedia_listing_fees**](ExpediaApi.md#update_expedia_listing_fees) | **PUT** /v1/channels/expedia/listings/{id}/fees | Update a fee |
| [**update_expedia_listing_house_rules**](ExpediaApi.md#update_expedia_listing_house_rules) | **PUT** /v1/channels/expedia/listings/{id}/house-rules | Update the house rules |
| [**update_expedia_listing_payment_terms**](ExpediaApi.md#update_expedia_listing_payment_terms) | **PUT** /v1/channels/expedia/listings/{id}/payment-terms | Update the payment methods |
| [**update_expedia_listing_permits**](ExpediaApi.md#update_expedia_listing_permits) | **PUT** /v1/channels/expedia/listings/{id}/permits | Update the registration / permits |
| [**update_expedia_listing_photo**](ExpediaApi.md#update_expedia_listing_photo) | **PATCH** /v1/channels/expedia/listings/{id}/photos | Update a photo |
| [**update_expedia_listing_points_of_interest**](ExpediaApi.md#update_expedia_listing_points_of_interest) | **PUT** /v1/channels/expedia/listings/{id}/points-of-interest | Set the points of interest |
| [**update_expedia_listing_pricing**](ExpediaApi.md#update_expedia_listing_pricing) | **PUT** /v1/channels/expedia/listings/{id}/pricing | Set the listing&#39;s Expedia prices |
| [**update_expedia_listing_rate_plan**](ExpediaApi.md#update_expedia_listing_rate_plan) | **PUT** /v1/channels/expedia/listings/{id}/rates/{ratePlanId} | Update a rate plan |
| [**update_expedia_listing_room**](ExpediaApi.md#update_expedia_listing_room) | **PUT** /v1/channels/expedia/listings/{id}/rooms | Update the room type |
| [**update_expedia_property**](ExpediaApi.md#update_expedia_property) | **PATCH** /v1/channels/expedia/properties/{propertyId} | Update Expedia property policies |


## act_on_expedia_reservation

> <CreateExpediaAlteration201Response> act_on_expedia_reservation(code, act_on_expedia_reservation_request, opts)

Act on an Expedia booking

`action`: accept / decline (booking requests), cancel (`reason`: guestRequested | propertyClosure), confirm (`confirmation_code`: the property's own number) — these change the booking at once and Expedia notifies the guest, so they take no `preview` — and no_show, mark_cancelled, refund (`amount`, `reason`), charge (`amount`), cancel_payment / resend_payment_request (`payment_id`), vr_cancel (`refund_level`), which Partner Central allows from check-in day and previews with `preview: true`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
code = 'code_example' # String | The Expedia booking: its confirmation code (`EXP-…`) or Expedia reservation number.
act_on_expedia_reservation_request = Repull::ActOnExpediaReservationRequest.new({action: 'accept'}) # ActOnExpediaReservationRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Act on an Expedia booking
  result = api_instance.act_on_expedia_reservation(code, act_on_expedia_reservation_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->act_on_expedia_reservation: #{e}"
end
```

#### Using the act_on_expedia_reservation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> act_on_expedia_reservation_with_http_info(code, act_on_expedia_reservation_request, opts)

```ruby
begin
  # Act on an Expedia booking
  data, status_code, headers = api_instance.act_on_expedia_reservation_with_http_info(code, act_on_expedia_reservation_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->act_on_expedia_reservation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** | The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number. |  |
| **act_on_expedia_reservation_request** | [**ActOnExpediaReservationRequest**](ActOnExpediaReservationRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## add_expedia_listing_photos

> <AddExpediaListingPhotos201Response> add_expedia_listing_photos(id, add_expedia_listing_photos_request, opts)

Add photos

Uploads photos from https URLs. By default they are put on this listing's room type; `room_type: false` adds them to the property only. Expedia writes captions itself on processing — set one afterwards with PATCH. The answer lists each photo Partner Central created under `added` with its `id` — the `photo_id` PATCH, DELETE, `…/photos/order` and `…/photos/cover` take — and the photos it did not take under `failed`. A `202` (Partner Central still working) carries the job: its result at `GET /v1/channels/expedia/jobs/{jobId}` has the same `added` and `failed`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
add_expedia_listing_photos_request = Repull::AddExpediaListingPhotosRequest.new({photos: [Repull::UpdateBookingContentRequestPhotosInner.new({url: 'url_example'})]}) # AddExpediaListingPhotosRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Add photos
  result = api_instance.add_expedia_listing_photos(id, add_expedia_listing_photos_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->add_expedia_listing_photos: #{e}"
end
```

#### Using the add_expedia_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<AddExpediaListingPhotos201Response>, Integer, Hash)> add_expedia_listing_photos_with_http_info(id, add_expedia_listing_photos_request, opts)

```ruby
begin
  # Add photos
  data, status_code, headers = api_instance.add_expedia_listing_photos_with_http_info(id, add_expedia_listing_photos_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <AddExpediaListingPhotos201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->add_expedia_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **add_expedia_listing_photos_request** | [**AddExpediaListingPhotosRequest**](AddExpediaListingPhotosRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**AddExpediaListingPhotos201Response**](AddExpediaListingPhotos201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## add_expedia_listing_video

> <CreateExpediaAlteration201Response> add_expedia_listing_video(id, add_expedia_listing_video_request, opts)

Add the property video

Uploads the video at `url` (MP4/MOV/WEBM/AVI, < 5 GB). Expedia reviews it (up to 10 days).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
add_expedia_listing_video_request = Repull::AddExpediaListingVideoRequest.new({url: 'url_example'}) # AddExpediaListingVideoRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Add the property video
  result = api_instance.add_expedia_listing_video(id, add_expedia_listing_video_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->add_expedia_listing_video: #{e}"
end
```

#### Using the add_expedia_listing_video_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> add_expedia_listing_video_with_http_info(id, add_expedia_listing_video_request, opts)

```ruby
begin
  # Add the property video
  data, status_code, headers = api_instance.add_expedia_listing_video_with_http_info(id, add_expedia_listing_video_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->add_expedia_listing_video_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **add_expedia_listing_video_request** | [**AddExpediaListingVideoRequest**](AddExpediaListingVideoRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## add_expedia_photos

> <ExpediaJobAccepted> add_expedia_photos(property_id, add_expedia_photos_request)

Add photos to an Expedia property

Add photos by public URL, to the property or to one room type. Async: returns a `jobId`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
property_id = 'property_id_example' # String | Expedia property ID (Partner Central).
add_expedia_photos_request = Repull::AddExpediaPhotosRequest.new({photos: [Repull::AddExpediaPhotosRequestPhotosInner.new({url: 'url_example'})]}) # AddExpediaPhotosRequest | 

begin
  # Add photos to an Expedia property
  result = api_instance.add_expedia_photos(property_id, add_expedia_photos_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->add_expedia_photos: #{e}"
end
```

#### Using the add_expedia_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ExpediaJobAccepted>, Integer, Hash)> add_expedia_photos_with_http_info(property_id, add_expedia_photos_request)

```ruby
begin
  # Add photos to an Expedia property
  data, status_code, headers = api_instance.add_expedia_photos_with_http_info(property_id, add_expedia_photos_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ExpediaJobAccepted>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->add_expedia_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Expedia property ID (Partner Central). |  |
| **add_expedia_photos_request** | [**AddExpediaPhotosRequest**](AddExpediaPhotosRequest.md) |  |  |

### Return type

[**ExpediaJobAccepted**](ExpediaJobAccepted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## bulk_update_expedia_listing_rates

> <CreateExpediaAlteration201Response> bulk_update_expedia_listing_rates(id, bulk_update_expedia_listing_rates_request, opts)

Bulk rates & restrictions

**Deprecated** — use `PUT /v1/availability/{id} with `operations[]` (each with its own dates, price, minNights, maxNights, available, closedToArrival, closedToDeparture)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates-bulk). It is removed only once no one calls it.  Rates, min/max stay, closed, closed to arrival / departure straight onto rate plans over date ranges (default: this room type's plans), read back from Partner Central's calendar. While sync is on, the next push of the same nights from the listing calendar overwrites these.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
bulk_update_expedia_listing_rates_request = Repull::BulkUpdateExpediaListingRatesRequest.new({updates: [Repull::BulkUpdateExpediaListingRatesRequestUpdatesInner.new({start: Date.today, _end: Date.today})]}) # BulkUpdateExpediaListingRatesRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Bulk rates & restrictions
  result = api_instance.bulk_update_expedia_listing_rates(id, bulk_update_expedia_listing_rates_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->bulk_update_expedia_listing_rates: #{e}"
end
```

#### Using the bulk_update_expedia_listing_rates_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> bulk_update_expedia_listing_rates_with_http_info(id, bulk_update_expedia_listing_rates_request, opts)

```ruby
begin
  # Bulk rates & restrictions
  data, status_code, headers = api_instance.bulk_update_expedia_listing_rates_with_http_info(id, bulk_update_expedia_listing_rates_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->bulk_update_expedia_listing_rates_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **bulk_update_expedia_listing_rates_request** | [**BulkUpdateExpediaListingRatesRequest**](BulkUpdateExpediaListingRatesRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_expedia_alteration

> <CreateExpediaAlteration201Response> create_expedia_alteration(create_expedia_alteration_request, opts)

Change an Expedia booking's dates

Same number of nights: Expedia moves the stay (it rebooks under a new number, which the reservation follows) at once — no preview. A shorter range inside the stay: Expedia's \"remove nights\" with a refund (`reason` required; `preview: true` for the review step; allowed from check-in day). Guests and price are not changeable by the host on Expedia.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
create_expedia_alteration_request = Repull::CreateExpediaAlterationRequest.new({confirmation_code: 'confirmation_code_example', check_in: Date.today}) # CreateExpediaAlterationRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Change an Expedia booking's dates
  result = api_instance.create_expedia_alteration(create_expedia_alteration_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_alteration: #{e}"
end
```

#### Using the create_expedia_alteration_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> create_expedia_alteration_with_http_info(create_expedia_alteration_request, opts)

```ruby
begin
  # Change an Expedia booking's dates
  data, status_code, headers = api_instance.create_expedia_alteration_with_http_info(create_expedia_alteration_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_alteration_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **create_expedia_alteration_request** | [**CreateExpediaAlterationRequest**](CreateExpediaAlterationRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_expedia_listing_cancellation_policy

> <CreateExpediaAlteration201Response> create_expedia_listing_cancellation_policy(id, create_expedia_listing_cancellation_policy_request, opts)

Create a cancellation policy

A new policy applied to rate plans (default: this room type's). Partner Central keeps a policy only while a rate plan uses it; there is no delete.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
create_expedia_listing_cancellation_policy_request = Repull::CreateExpediaListingCancellationPolicyRequest.new({name: 'name_example', window: nil}) # CreateExpediaListingCancellationPolicyRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Create a cancellation policy
  result = api_instance.create_expedia_listing_cancellation_policy(id, create_expedia_listing_cancellation_policy_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_listing_cancellation_policy: #{e}"
end
```

#### Using the create_expedia_listing_cancellation_policy_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> create_expedia_listing_cancellation_policy_with_http_info(id, create_expedia_listing_cancellation_policy_request, opts)

```ruby
begin
  # Create a cancellation policy
  data, status_code, headers = api_instance.create_expedia_listing_cancellation_policy_with_http_info(id, create_expedia_listing_cancellation_policy_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_listing_cancellation_policy_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **create_expedia_listing_cancellation_policy_request** | [**CreateExpediaListingCancellationPolicyRequest**](CreateExpediaListingCancellationPolicyRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_expedia_listing_closure

> <CreateExpediaAlteration201Response> create_expedia_listing_closure(id, create_expedia_listing_closure_request, opts)

Close the property temporarily

Closes the WHOLE property for `start`–`end`: it shows closed, the calendar is blocked, and Partner Central emails every guest with a stay in those dates (not reversible). Requires `confirm: true`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
create_expedia_listing_closure_request = Repull::CreateExpediaListingClosureRequest.new({start: Date.today, _end: Date.today, confirm: false}) # CreateExpediaListingClosureRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Close the property temporarily
  result = api_instance.create_expedia_listing_closure(id, create_expedia_listing_closure_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_listing_closure: #{e}"
end
```

#### Using the create_expedia_listing_closure_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> create_expedia_listing_closure_with_http_info(id, create_expedia_listing_closure_request, opts)

```ruby
begin
  # Close the property temporarily
  data, status_code, headers = api_instance.create_expedia_listing_closure_with_http_info(id, create_expedia_listing_closure_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_listing_closure_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **create_expedia_listing_closure_request** | [**CreateExpediaListingClosureRequest**](CreateExpediaListingClosureRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_expedia_listing_rate_plan

> <CreateExpediaAlteration201Response> create_expedia_listing_rate_plan(id, create_expedia_listing_rate_plan_request, opts)

Create a rate plan

**Deprecated** — use `POST /v1/listings/{id}/rate-plans`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  A new rate plan on the room type: Partner Central makes the standalone plan and its linked package plan (10% package discount by default). Names may not contain \"_\".

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
create_expedia_listing_rate_plan_request = Repull::CreateExpediaListingRatePlanRequest.new({name: 'name_example', base_rate: 3.56}) # CreateExpediaListingRatePlanRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Create a rate plan
  result = api_instance.create_expedia_listing_rate_plan(id, create_expedia_listing_rate_plan_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_listing_rate_plan: #{e}"
end
```

#### Using the create_expedia_listing_rate_plan_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> create_expedia_listing_rate_plan_with_http_info(id, create_expedia_listing_rate_plan_request, opts)

```ruby
begin
  # Create a rate plan
  data, status_code, headers = api_instance.create_expedia_listing_rate_plan_with_http_info(id, create_expedia_listing_rate_plan_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_listing_rate_plan_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **create_expedia_listing_rate_plan_request** | [**CreateExpediaListingRatePlanRequest**](CreateExpediaListingRatePlanRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_expedia_property

> <ExpediaJobAccepted> create_expedia_property(expedia_create_property_request)

Create an Expedia property

Creates the property in Expedia Partner Central and submits it for Expedia's review (usually 2–3 business days): address, room types with their unit counts and base rates, photos, policies, taxes, compliance and the contract, in one call.  Expedia Partner Central lists properties with **2 or more units** — a single home is listed through Vrbo. Each unit later maps to one of your listings (`POST /v1/connections/{id}/mappings`), and rates & availability then follow those listings' calendars.  Async: returns a `jobId`; the job's `result.propertyId` is the new property. Inventory stays closed until you turn on sync, so nothing sells before it is mapped.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
expedia_create_property_request = Repull::ExpediaCreatePropertyRequest.new({property: Repull::ExpediaCreatePropertyRequestProperty.new({name: 'Sable Ridge Resort', address: Repull::ExpediaCreatePropertyRequestPropertyAllOfAddress.new({line1: 'line1_example', city: 'city_example', country: 'country_example'}), currency: 'CAD', legal_entity: Repull::ExpediaCreatePropertyRequestPropertyAllOfLegalEntity.new({name: 'name_example', type: 'BUSINESS'}), room_types: [Repull::ExpediaRoomTypeInput.new({units: 37, max_occupancy: 37, spaces: [Repull::ExpediaRoomTypeInputSpacesInner.new({space: 'Bedroom', beds: [Repull::ExpediaRoomTypeInputSpacesInnerBedsInner.new]})]})], tax: Repull::ExpediaCreatePropertyRequestPropertyAllOfTax.new({legal_name: 'legal_name_example', registered: false})})}) # ExpediaCreatePropertyRequest | 

begin
  # Create an Expedia property
  result = api_instance.create_expedia_property(expedia_create_property_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_property: #{e}"
end
```

#### Using the create_expedia_property_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ExpediaJobAccepted>, Integer, Hash)> create_expedia_property_with_http_info(expedia_create_property_request)

```ruby
begin
  # Create an Expedia property
  data, status_code, headers = api_instance.create_expedia_property_with_http_info(expedia_create_property_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ExpediaJobAccepted>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->create_expedia_property_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **expedia_create_property_request** | [**ExpediaCreatePropertyRequest**](ExpediaCreatePropertyRequest.md) |  |  |

### Return type

[**ExpediaJobAccepted**](ExpediaJobAccepted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## delete_expedia_listing_photos

> <CreateExpediaAlteration201Response> delete_expedia_listing_photos(id, delete_expedia_listing_photos_request, opts)

Delete photos

Removes photos from the gallery (Partner Central keeps them restorable).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
delete_expedia_listing_photos_request = Repull::DeleteExpediaListingPhotosRequest.new # DeleteExpediaListingPhotosRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Delete photos
  result = api_instance.delete_expedia_listing_photos(id, delete_expedia_listing_photos_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->delete_expedia_listing_photos: #{e}"
end
```

#### Using the delete_expedia_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> delete_expedia_listing_photos_with_http_info(id, delete_expedia_listing_photos_request, opts)

```ruby
begin
  # Delete photos
  data, status_code, headers = api_instance.delete_expedia_listing_photos_with_http_info(id, delete_expedia_listing_photos_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->delete_expedia_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **delete_expedia_listing_photos_request** | [**DeleteExpediaListingPhotosRequest**](DeleteExpediaListingPhotosRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## delete_expedia_listing_rate_plan

> <CreateExpediaAlteration201Response> delete_expedia_listing_rate_plan(id, rate_plan_id, opts)

Delete a rate plan

Deletes the plan on Expedia. The linked package plan Partner Central creates with a standard plan (`packageRatePlanId` in the create answer) is a plan of its own and stays until it is deleted too (seen live Dec 1).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
rate_plan_id = 'rate_plan_id_example' # String | Expedia rate plan id (GET …/rates).
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Delete a rate plan
  result = api_instance.delete_expedia_listing_rate_plan(id, rate_plan_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->delete_expedia_listing_rate_plan: #{e}"
end
```

#### Using the delete_expedia_listing_rate_plan_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> delete_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, opts)

```ruby
begin
  # Delete a rate plan
  data, status_code, headers = api_instance.delete_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->delete_expedia_listing_rate_plan_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **rate_plan_id** | **String** | Expedia rate plan id (GET …/rates). |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## delete_expedia_listing_room

> <CreateExpediaAlteration201Response> delete_expedia_listing_room(id, delete_expedia_listing_room_request, opts)

Delete the room type on Expedia

Deletes the room type — and its rate plans — on Expedia, for EVERY unit mapped to it. Requires `confirm: true`. To stop selling only this listing use POST /v1/listings/{id}/offline.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
delete_expedia_listing_room_request = Repull::DeleteExpediaListingRoomRequest.new({confirm: false}) # DeleteExpediaListingRoomRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Delete the room type on Expedia
  result = api_instance.delete_expedia_listing_room(id, delete_expedia_listing_room_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->delete_expedia_listing_room: #{e}"
end
```

#### Using the delete_expedia_listing_room_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> delete_expedia_listing_room_with_http_info(id, delete_expedia_listing_room_request, opts)

```ruby
begin
  # Delete the room type on Expedia
  data, status_code, headers = api_instance.delete_expedia_listing_room_with_http_info(id, delete_expedia_listing_room_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->delete_expedia_listing_room_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **delete_expedia_listing_room_request** | [**DeleteExpediaListingRoomRequest**](DeleteExpediaListingRoomRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## delete_expedia_listing_video

> <CreateExpediaAlteration201Response> delete_expedia_listing_video(id, delete_expedia_listing_video_request, opts)

Delete the property video

Deletes the video.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
delete_expedia_listing_video_request = Repull::DeleteExpediaListingVideoRequest.new({video_id: 'video_id_example'}) # DeleteExpediaListingVideoRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Delete the property video
  result = api_instance.delete_expedia_listing_video(id, delete_expedia_listing_video_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->delete_expedia_listing_video: #{e}"
end
```

#### Using the delete_expedia_listing_video_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> delete_expedia_listing_video_with_http_info(id, delete_expedia_listing_video_request, opts)

```ruby
begin
  # Delete the property video
  data, status_code, headers = api_instance.delete_expedia_listing_video_with_http_info(id, delete_expedia_listing_video_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->delete_expedia_listing_video_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **delete_expedia_listing_video_request** | [**DeleteExpediaListingVideoRequest**](DeleteExpediaListingVideoRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## get_expedia_connection

> <GetExpediaConnection200Response> get_expedia_connection

Get the Expedia connection state

Whether the workspace's Expedia Partner Central logins are still signed in — the Expedia counterpart of `GET /v1/channels/vrbo/connection`, with the same `status` values: `connected` (every login), `reconnect_required` (some), `disconnected` (none), `never_connected` (no Expedia login). `fixUrl` is set whenever a login needs to be reconnected.  Per login: its `accountId` (the `connectionId` the Expedia routes take), sign-in state and last error, its properties and how many sync rates & availability, the listings mapped as units, and when it last synced.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new

begin
  # Get the Expedia connection state
  result = api_instance.get_expedia_connection
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_connection: #{e}"
end
```

#### Using the get_expedia_connection_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaConnection200Response>, Integer, Hash)> get_expedia_connection_with_http_info

```ruby
begin
  # Get the Expedia connection state
  data, status_code, headers = api_instance.get_expedia_connection_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaConnection200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_connection_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**GetExpediaConnection200Response**](GetExpediaConnection200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_job

> <ExpediaJob> get_expedia_job(job_id)

Get an Expedia job

The outcome of an Expedia job. `status` is `running` until Partner Central has answered, then `succeeded` with `result`, or `failed` with `error`. Kept for 24 hours.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
job_id = 'job_id_example' # String | 

begin
  # Get an Expedia job
  result = api_instance.get_expedia_job(job_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_job: #{e}"
end
```

#### Using the get_expedia_job_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ExpediaJob>, Integer, Hash)> get_expedia_job_with_http_info(job_id)

```ruby
begin
  # Get an Expedia job
  data, status_code, headers = api_instance.get_expedia_job_with_http_info(job_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ExpediaJob>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_job_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **job_id** | **String** |  |  |

### Return type

[**ExpediaJob**](ExpediaJob.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_amenities

> <GetExpediaListingAmenities200Response> get_expedia_listing_amenities(id, opts)

Read the amenities

`property`: every answered amenity per module (moduleId → amenities). `room`: this room type's room amenities.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the amenities
  result = api_instance.get_expedia_listing_amenities(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_amenities: #{e}"
end
```

#### Using the get_expedia_listing_amenities_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_amenities_with_http_info(id, opts)

```ruby
begin
  # Read the amenities
  data, status_code, headers = api_instance.get_expedia_listing_amenities_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_amenities_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_availability

> <GetExpediaListingAvailability200Response> get_expedia_listing_availability(id, opts)

Get the listing's Expedia availability

**Deprecated** — use `GET /v1/availability/{id}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-availability). It is removed only once no one calls it.  The listing's nights as they are sold on Expedia. Expedia sells a room type, not a listing: each night its units are the mapped listings that are free, its rate the rate-source listing's price (or the lowest free unit's). So this listing's calendar is its Expedia inventory. `coverage.missingDates` lists nights with no calendar row; a `warning` says when sync is off for the property.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id (mapped as a unit of an Expedia room type).
opts = {
  start_date: Date.parse('2013-10-20'), # Date | First night (default today).
  end_date: Date.parse('2013-10-20') # Date | Last night (default 30 nights from `start_date`; at most 366 nights).
}

begin
  # Get the listing's Expedia availability
  result = api_instance.get_expedia_listing_availability(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_availability: #{e}"
end
```

#### Using the get_expedia_listing_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAvailability200Response>, Integer, Hash)> get_expedia_listing_availability_with_http_info(id, opts)

```ruby
begin
  # Get the listing's Expedia availability
  data, status_code, headers = api_instance.get_expedia_listing_availability_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAvailability200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id (mapped as a unit of an Expedia room type). |  |
| **start_date** | **Date** | First night (default today). | [optional] |
| **end_date** | **Date** | Last night (default 30 nights from &#x60;start_date&#x60;; at most 366 nights). | [optional] |

### Return type

[**GetExpediaListingAvailability200Response**](GetExpediaListingAvailability200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_booking_settings

> <GetExpediaListingAmenities200Response> get_expedia_listing_booking_settings(id, opts)

Read the booking settings

Check-in/out times and options, the cancellation and same-day booking cutoff times, and the minimum check-in age.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the booking settings
  result = api_instance.get_expedia_listing_booking_settings(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_booking_settings: #{e}"
end
```

#### Using the get_expedia_listing_booking_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_booking_settings_with_http_info(id, opts)

```ruby
begin
  # Read the booking settings
  data, status_code, headers = api_instance.get_expedia_listing_booking_settings_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_booking_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_checkin_guide

> <GetExpediaListingAmenities200Response> get_expedia_listing_checkin_guide(id, opts)

Read the check-in / check-out guide

Check-in/out settings and the check-out instructions guests see.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the check-in / check-out guide
  result = api_instance.get_expedia_listing_checkin_guide(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_checkin_guide: #{e}"
end
```

#### Using the get_expedia_listing_checkin_guide_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_checkin_guide_with_http_info(id, opts)

```ruby
begin
  # Read the check-in / check-out guide
  data, status_code, headers = api_instance.get_expedia_listing_checkin_guide_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_checkin_guide_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_checkout_guide

> <GetExpediaListingAmenities200Response> get_expedia_listing_checkout_guide(id, opts)

Read the check-out instructions

The check-out tasks (checked or not) and free-text instructions guests see. Written with PUT …/checkin-guide `checkOut`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the check-out instructions
  result = api_instance.get_expedia_listing_checkout_guide(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_checkout_guide: #{e}"
end
```

#### Using the get_expedia_listing_checkout_guide_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_checkout_guide_with_http_info(id, opts)

```ruby
begin
  # Read the check-out instructions
  data, status_code, headers = api_instance.get_expedia_listing_checkout_guide_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_checkout_guide_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_closures

> <GetExpediaListingAmenities200Response> get_expedia_listing_closures(id, opts)

Read the closures

The property's temporary closure and renovations.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the closures
  result = api_instance.get_expedia_listing_closures(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_closures: #{e}"
end
```

#### Using the get_expedia_listing_closures_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_closures_with_http_info(id, opts)

```ruby
begin
  # Read the closures
  data, status_code, headers = api_instance.get_expedia_listing_closures_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_closures_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_connectivity

> <GetExpediaListingConnectivity200Response> get_expedia_listing_connectivity(id, opts)

Read the connectivity settings

Which channel manager Partner Central has connected (if any), whether automatic rate match is offered, and Rate Auto-Renewal (`rateAutoRenewal`): whether Expedia extends the property's rates and availability forward by itself. A part Partner Central could not read comes back as `{error}`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the connectivity settings
  result = api_instance.get_expedia_listing_connectivity(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_connectivity: #{e}"
end
```

#### Using the get_expedia_listing_connectivity_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingConnectivity200Response>, Integer, Hash)> get_expedia_listing_connectivity_with_http_info(id, opts)

```ruby
begin
  # Read the connectivity settings
  data, status_code, headers = api_instance.get_expedia_listing_connectivity_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingConnectivity200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_connectivity_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingConnectivity200Response**](GetExpediaListingConnectivity200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_content

> <GetExpediaListingAmenities200Response> get_expedia_listing_content(id, opts)

Read every content section of the Expedia property

Photos, labels, video, amenities (property and rooms), room types (with rate plans, edit form and name options), fees & policies, guest & occupancy fees, check-out instructions, check-in/out, regulatory, points of interest, closures and the content score — one Partner Central read. A section Partner Central could not read comes back as `{error}`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read every content section of the Expedia property
  result = api_instance.get_expedia_listing_content(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_content: #{e}"
end
```

#### Using the get_expedia_listing_content_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_content_with_http_info(id, opts)

```ruby
begin
  # Read every content section of the Expedia property
  data, status_code, headers = api_instance.get_expedia_listing_content_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_content_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_descriptions

> <GetExpediaListingAmenities200Response> get_expedia_listing_descriptions(id)

Descriptions (not editable on Expedia)

Always `422 not_editable_on_expedia`: Expedia writes the property description itself; Partner Central has no description field.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.

begin
  # Descriptions (not editable on Expedia)
  result = api_instance.get_expedia_listing_descriptions(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_descriptions: #{e}"
end
```

#### Using the get_expedia_listing_descriptions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_descriptions_with_http_info(id)

```ruby
begin
  # Descriptions (not editable on Expedia)
  data, status_code, headers = api_instance.get_expedia_listing_descriptions_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_descriptions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_details

> <GetExpediaListingAmenities200Response> get_expedia_listing_details(id)

Read the property details

Name, status, business model and currency of the property, and the listing's room type.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.

begin
  # Read the property details
  result = api_instance.get_expedia_listing_details(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_details: #{e}"
end
```

#### Using the get_expedia_listing_details_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_details_with_http_info(id)

```ruby
begin
  # Read the property details
  data, status_code, headers = api_instance.get_expedia_listing_details_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_details_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_fees

> <GetExpediaListingAmenities200Response> get_expedia_listing_fees(id, opts)

Read the fees

Mandatory and optional fees (fee modules), deposits, guest & occupancy fees, and taxes (read only — Partner Central changes taxes through support).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the fees
  result = api_instance.get_expedia_listing_fees(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_fees: #{e}"
end
```

#### Using the get_expedia_listing_fees_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_fees_with_http_info(id, opts)

```ruby
begin
  # Read the fees
  data, status_code, headers = api_instance.get_expedia_listing_fees_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_fees_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_house_rules

> <GetExpediaListingAmenities200Response> get_expedia_listing_house_rules(id, opts)

Read the house rules

Expedia's equivalent of house rules: \"other policies\" (smoking, events, …), age restrictions and groups catered to, health & safety. Free-text house rules do not exist on Expedia.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the house rules
  result = api_instance.get_expedia_listing_house_rules(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_house_rules: #{e}"
end
```

#### Using the get_expedia_listing_house_rules_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_house_rules_with_http_info(id, opts)

```ruby
begin
  # Read the house rules
  data, status_code, headers = api_instance.get_expedia_listing_house_rules_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_house_rules_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_location

> <GetExpediaListingAmenities200Response> get_expedia_listing_location(id)

Read the property location

Where the property is, as Repull holds it. Partner Central does not let a live property edit its address.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.

begin
  # Read the property location
  result = api_instance.get_expedia_listing_location(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_location: #{e}"
end
```

#### Using the get_expedia_listing_location_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_location_with_http_info(id)

```ruby
begin
  # Read the property location
  data, status_code, headers = api_instance.get_expedia_listing_location_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_location_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_payment_terms

> <GetExpediaListingAmenities200Response> get_expedia_listing_payment_terms(id, opts)

Read the payment terms

The payment methods the property accepts and its deposits.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the payment terms
  result = api_instance.get_expedia_listing_payment_terms(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_payment_terms: #{e}"
end
```

#### Using the get_expedia_listing_payment_terms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_payment_terms_with_http_info(id, opts)

```ruby
begin
  # Read the payment terms
  data, status_code, headers = api_instance.get_expedia_listing_payment_terms_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_payment_terms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_permits

> <GetExpediaListingAmenities200Response> get_expedia_listing_permits(id, opts)

Read the registration / permits

The property's regulatory form (registration numbers per room type, host declarations) as Partner Central holds it.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the registration / permits
  result = api_instance.get_expedia_listing_permits(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_permits: #{e}"
end
```

#### Using the get_expedia_listing_permits_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_permits_with_http_info(id, opts)

```ruby
begin
  # Read the registration / permits
  data, status_code, headers = api_instance.get_expedia_listing_permits_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_permits_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_points_of_interest

> <GetExpediaListingAmenities200Response> get_expedia_listing_points_of_interest(id, opts)

Read the points of interest

The points of interest shown with the property (up to 10).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the points of interest
  result = api_instance.get_expedia_listing_points_of_interest(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_points_of_interest: #{e}"
end
```

#### Using the get_expedia_listing_points_of_interest_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_points_of_interest_with_http_info(id, opts)

```ruby
begin
  # Read the points of interest
  data, status_code, headers = api_instance.get_expedia_listing_points_of_interest_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_points_of_interest_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_pricing

> <GetExpediaListingPricing200Response> get_expedia_listing_pricing(id, opts)

Get the listing's Expedia prices

The listing's nights as they are sold on Expedia. Expedia sells a room type, not a listing: each night its units are the mapped listings that are free, its rate the rate-source listing's price (or the lowest free unit's). So this listing's calendar is its Expedia inventory, priced as the Expedia push prices it. `coverage.missingDates` lists nights with no calendar row; a `warning` says when sync is off for the property.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id (mapped as a unit of an Expedia room type).
opts = {
  start_date: Date.parse('2013-10-20'), # Date | First night (default today).
  end_date: Date.parse('2013-10-20') # Date | Last night (default 30 nights from `start_date`; at most 366 nights).
}

begin
  # Get the listing's Expedia prices
  result = api_instance.get_expedia_listing_pricing(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_pricing: #{e}"
end
```

#### Using the get_expedia_listing_pricing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingPricing200Response>, Integer, Hash)> get_expedia_listing_pricing_with_http_info(id, opts)

```ruby
begin
  # Get the listing's Expedia prices
  data, status_code, headers = api_instance.get_expedia_listing_pricing_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingPricing200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_pricing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id (mapped as a unit of an Expedia room type). |  |
| **start_date** | **Date** | First night (default today). | [optional] |
| **end_date** | **Date** | Last night (default 30 nights from &#x60;start_date&#x60;; at most 366 nights). | [optional] |

### Return type

[**GetExpediaListingPricing200Response**](GetExpediaListingPricing200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_quality

> <GetExpediaListingAmenities200Response> get_expedia_listing_quality(id, opts)

Read the content score

Partner Central's content score (out of 100), next steps and subscores.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the content score
  result = api_instance.get_expedia_listing_quality(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_quality: #{e}"
end
```

#### Using the get_expedia_listing_quality_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_quality_with_http_info(id, opts)

```ruby
begin
  # Read the content score
  data, status_code, headers = api_instance.get_expedia_listing_quality_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_quality_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_rate_insights

> <GetExpediaListingAmenities200Response> get_expedia_listing_rate_insights(id, opts)

Read rate insights

Per date: your rate, the compset's, market demand.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  adults: 56, # Integer | 
  length_of_stay: 56, # Integer | 
  country_code: 'country_code_example', # String | 
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read rate insights
  result = api_instance.get_expedia_listing_rate_insights(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_rate_insights: #{e}"
end
```

#### Using the get_expedia_listing_rate_insights_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_rate_insights_with_http_info(id, opts)

```ruby
begin
  # Read rate insights
  data, status_code, headers = api_instance.get_expedia_listing_rate_insights_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_rate_insights_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **adults** | **Integer** |  | [optional] |
| **length_of_stay** | **Integer** |  | [optional] |
| **country_code** | **String** |  | [optional] |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_rate_plan

> <GetExpediaListingAmenities200Response> get_expedia_listing_rate_plan(id, rate_plan_id, opts)

Read a rate plan

**Deprecated** — use `GET /v1/listings/{id}/rate-plans/expedia:{ratePlanId}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  The plan's settings: cancellation policy, occupancy, restrictions, value-adds.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
rate_plan_id = 'rate_plan_id_example' # String | Expedia rate plan id (GET …/rates).
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read a rate plan
  result = api_instance.get_expedia_listing_rate_plan(id, rate_plan_id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_rate_plan: #{e}"
end
```

#### Using the get_expedia_listing_rate_plan_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, opts)

```ruby
begin
  # Read a rate plan
  data, status_code, headers = api_instance.get_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_rate_plan_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **rate_plan_id** | **String** | Expedia rate plan id (GET …/rates). |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_listing_room

> <GetExpediaListingAmenities200Response> get_expedia_listing_room(id, opts)

Read the room type

This listing's room type: its rate plans, its edit form (occupancy, smoking, spaces with beds), the room-name picklist (`nameOptions`) and the listings mapped as its units.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the room type
  result = api_instance.get_expedia_listing_room(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_room: #{e}"
end
```

#### Using the get_expedia_listing_room_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_listing_room_with_http_info(id, opts)

```ruby
begin
  # Read the room type
  data, status_code, headers = api_instance.get_expedia_listing_room_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_listing_room_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_property

> <GetExpediaProperty200Response> get_expedia_property(property_id)

Get an Expedia property

The property with its room types, rate plans, unit counts and the listings mapped to each room type.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
property_id = 'property_id_example' # String | Expedia property ID (Partner Central).

begin
  # Get an Expedia property
  result = api_instance.get_expedia_property(property_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_property: #{e}"
end
```

#### Using the get_expedia_property_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaProperty200Response>, Integer, Hash)> get_expedia_property_with_http_info(property_id)

```ruby
begin
  # Get an Expedia property
  data, status_code, headers = api_instance.get_expedia_property_with_http_info(property_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaProperty200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_property_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Expedia property ID (Partner Central). |  |

### Return type

[**GetExpediaProperty200Response**](GetExpediaProperty200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_reservation

> <GetExpediaListingAmenities200Response> get_expedia_reservation(code, opts)

Read an Expedia booking

Re-reads the booking in Partner Central (guests, rate plan, amounts — guest total, Expedia's share, payout, taxes — payment lines, virtual card window, arrival time, requests, what Partner Central allows next) and applies it to the reservation. `?options=<action>`: Partner Central's pre-read for no_show, mark_cancelled, remove_nights, refund, charge, cancel_payment or resend_payment_request (original amount, reasons, refund limit) or why it refuses now.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
code = 'code_example' # String | The Expedia booking: its confirmation code (`EXP-…`) or Expedia reservation number.
opts = {
  options: 'options_example', # String | 
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read an Expedia booking
  result = api_instance.get_expedia_reservation(code, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_reservation: #{e}"
end
```

#### Using the get_expedia_reservation_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_reservation_with_http_info(code, opts)

```ruby
begin
  # Read an Expedia booking
  data, status_code, headers = api_instance.get_expedia_reservation_with_http_info(code, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_reservation_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** | The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number. |  |
| **options** | **String** |  | [optional] |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_expedia_reservation_access_instructions

> <GetExpediaListingAmenities200Response> get_expedia_reservation_access_instructions(code, opts)

Read the arrival instructions

The booking's access instructions. Expedia-model (hotel) bookings answer `supported: false`: Partner Central has them only for vacation-rental bookings.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
code = 'code_example' # String | The Expedia booking: its confirmation code (`EXP-…`) or Expedia reservation number.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the arrival instructions
  result = api_instance.get_expedia_reservation_access_instructions(code, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_reservation_access_instructions: #{e}"
end
```

#### Using the get_expedia_reservation_access_instructions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> get_expedia_reservation_access_instructions_with_http_info(code, opts)

```ruby
begin
  # Read the arrival instructions
  data, status_code, headers = api_instance.get_expedia_reservation_access_instructions_with_http_info(code, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->get_expedia_reservation_access_instructions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** | The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_expedia_listing_cancellation_policies

> <GetExpediaListingAmenities200Response> list_expedia_listing_cancellation_policies(id, opts)

List the cancellation policies

Every cancellation policy of the property (window, penalty, default flag, active or not) and the rate plans that use each.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # List the cancellation policies
  result = api_instance.list_expedia_listing_cancellation_policies(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_listing_cancellation_policies: #{e}"
end
```

#### Using the list_expedia_listing_cancellation_policies_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> list_expedia_listing_cancellation_policies_with_http_info(id, opts)

```ruby
begin
  # List the cancellation policies
  data, status_code, headers = api_instance.list_expedia_listing_cancellation_policies_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_listing_cancellation_policies_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_expedia_listing_photos

> <ListExpediaListingPhotos200Response> list_expedia_listing_photos(id, opts)

List the Expedia photos

The property's gallery: each photo with its label, caption (Expedia's alt text), cover flag, rank and the rooms it is on; `onRoomType` marks the ones on this listing's room type. `labels` are the label ids a photo can take.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # List the Expedia photos
  result = api_instance.list_expedia_listing_photos(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_listing_photos: #{e}"
end
```

#### Using the list_expedia_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListExpediaListingPhotos200Response>, Integer, Hash)> list_expedia_listing_photos_with_http_info(id, opts)

```ruby
begin
  # List the Expedia photos
  data, status_code, headers = api_instance.list_expedia_listing_photos_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListExpediaListingPhotos200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**ListExpediaListingPhotos200Response**](ListExpediaListingPhotos200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_expedia_listing_rate_plans

> <GetExpediaListingAmenities200Response> list_expedia_listing_rate_plans(id, opts)

List the rate plans

**Deprecated** — use `GET /v1/listings/{id}/rate-plans?channel=expedia`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  The rate plans of this listing's room type (`?withForms=true`: each plan's settings).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  with_forms: true, # Boolean | 
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # List the rate plans
  result = api_instance.list_expedia_listing_rate_plans(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_listing_rate_plans: #{e}"
end
```

#### Using the list_expedia_listing_rate_plans_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> list_expedia_listing_rate_plans_with_http_info(id, opts)

```ruby
begin
  # List the rate plans
  data, status_code, headers = api_instance.list_expedia_listing_rate_plans_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_listing_rate_plans_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **with_forms** | **Boolean** |  | [optional] |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_expedia_listing_videos

> <GetExpediaListingAmenities200Response> list_expedia_listing_videos(id, opts)

Read the property video

The property's one video and its review status.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Read the property video
  result = api_instance.list_expedia_listing_videos(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_listing_videos: #{e}"
end
```

#### Using the list_expedia_listing_videos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> list_expedia_listing_videos_with_http_info(id, opts)

```ruby
begin
  # Read the property video
  data, status_code, headers = api_instance.list_expedia_listing_videos_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_listing_videos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_expedia_properties

> <Array<ExpediaPropertyListItem>> list_expedia_properties

List Expedia properties

The workspace's Expedia properties, across every connected Partner Central login, each with its units: `units` (the total) and `roomTypes` (each room type with its units, the same counts `GET /v1/channels/expedia/properties/{propertyId}` gives). A room type's units are Partner Central's count for it, or, when Partner Central gives none, the listings mapped as its units. Read from what Repull holds, with no Partner Central call.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new

begin
  # List Expedia properties
  result = api_instance.list_expedia_properties
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_properties: #{e}"
end
```

#### Using the list_expedia_properties_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<Array<ExpediaPropertyListItem>>, Integer, Hash)> list_expedia_properties_with_http_info

```ruby
begin
  # List Expedia properties
  data, status_code, headers = api_instance.list_expedia_properties_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <Array<ExpediaPropertyListItem>>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_properties_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**Array&lt;ExpediaPropertyListItem&gt;**](ExpediaPropertyListItem.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_expedia_transactions

> <GetExpediaListingAmenities200Response> list_expedia_transactions(opts)

Payments from Expedia

**Deprecated** — use `GET /v1/transactions?platform=expedia (read again with POST /v1/transactions/refresh)`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-transactions). It is removed only once no one calls it.  Payments, invoices and statements from Partner Central's accounting pages (default: the last 12 months), read live. Pass `propertyId` when the workspace has several Expedia properties. They are Expedia's own documents and cannot be redacted, so the call answers `403 listing_inactive` while the property sells a listing that is inactive in Repull — activate it to read them.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
opts = {
  property_id: 'property_id_example', # String | 
  start_date: Date.parse('2013-10-20'), # Date | 
  end_date: Date.parse('2013-10-20'), # Date | 
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Payments from Expedia
  result = api_instance.list_expedia_transactions(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_transactions: #{e}"
end
```

#### Using the list_expedia_transactions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetExpediaListingAmenities200Response>, Integer, Hash)> list_expedia_transactions_with_http_info(opts)

```ruby
begin
  # Payments from Expedia
  data, status_code, headers = api_instance.list_expedia_transactions_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetExpediaListingAmenities200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->list_expedia_transactions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  | [optional] |
| **start_date** | **Date** |  | [optional] |
| **end_date** | **Date** |  | [optional] |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**GetExpediaListingAmenities200Response**](GetExpediaListingAmenities200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## patch_expedia_listing_connectivity

> <UpdateExpediaListingConnectivity200Response> patch_expedia_listing_connectivity(id, update_expedia_listing_connectivity_request, opts)

Turn Rate Auto-Renewal off or on (PATCH)

The same as PUT: `rateAutoRenewal` is the one connectivity setting Repull writes.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_connectivity_request = Repull::UpdateExpediaListingConnectivityRequest.new({rate_auto_renewal: false}) # UpdateExpediaListingConnectivityRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Turn Rate Auto-Renewal off or on (PATCH)
  result = api_instance.patch_expedia_listing_connectivity(id, update_expedia_listing_connectivity_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->patch_expedia_listing_connectivity: #{e}"
end
```

#### Using the patch_expedia_listing_connectivity_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateExpediaListingConnectivity200Response>, Integer, Hash)> patch_expedia_listing_connectivity_with_http_info(id, update_expedia_listing_connectivity_request, opts)

```ruby
begin
  # Turn Rate Auto-Renewal off or on (PATCH)
  data, status_code, headers = api_instance.patch_expedia_listing_connectivity_with_http_info(id, update_expedia_listing_connectivity_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateExpediaListingConnectivity200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->patch_expedia_listing_connectivity_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_connectivity_request** | [**UpdateExpediaListingConnectivityRequest**](UpdateExpediaListingConnectivityRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**UpdateExpediaListingConnectivity200Response**](UpdateExpediaListingConnectivity200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## refresh_expedia_property

> <ExpediaJobAccepted> refresh_expedia_property(property_id)

Re-read an Expedia property

Re-read the property, its room types and rate plans from Partner Central — after editing it in Partner Central directly. Async: returns a `jobId`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
property_id = 'property_id_example' # String | Expedia property ID (Partner Central).

begin
  # Re-read an Expedia property
  result = api_instance.refresh_expedia_property(property_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->refresh_expedia_property: #{e}"
end
```

#### Using the refresh_expedia_property_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ExpediaJobAccepted>, Integer, Hash)> refresh_expedia_property_with_http_info(property_id)

```ruby
begin
  # Re-read an Expedia property
  data, status_code, headers = api_instance.refresh_expedia_property_with_http_info(property_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ExpediaJobAccepted>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->refresh_expedia_property_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Expedia property ID (Partner Central). |  |

### Return type

[**ExpediaJobAccepted**](ExpediaJobAccepted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## remove_expedia_listing_closure

> <CreateExpediaAlteration201Response> remove_expedia_listing_closure(id, opts)

Remove the temporary closure

Reopens the property.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Remove the temporary closure
  result = api_instance.remove_expedia_listing_closure(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->remove_expedia_listing_closure: #{e}"
end
```

#### Using the remove_expedia_listing_closure_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> remove_expedia_listing_closure_with_http_info(id, opts)

```ruby
begin
  # Remove the temporary closure
  data, status_code, headers = api_instance.remove_expedia_listing_closure_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->remove_expedia_listing_closure_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## reorder_expedia_listing_photos

> <CreateExpediaAlteration201Response> reorder_expedia_listing_photos(id, reorder_expedia_listing_photos_request, opts)

Reorder the photos

Ranks the photos 1..n in this order. Partner Central stores the rank; for a live property Expedia may still order photos itself.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
reorder_expedia_listing_photos_request = Repull::ReorderExpediaListingPhotosRequest.new({photo_ids: ['photo_ids_example']}) # ReorderExpediaListingPhotosRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Reorder the photos
  result = api_instance.reorder_expedia_listing_photos(id, reorder_expedia_listing_photos_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->reorder_expedia_listing_photos: #{e}"
end
```

#### Using the reorder_expedia_listing_photos_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> reorder_expedia_listing_photos_with_http_info(id, reorder_expedia_listing_photos_request, opts)

```ruby
begin
  # Reorder the photos
  data, status_code, headers = api_instance.reorder_expedia_listing_photos_with_http_info(id, reorder_expedia_listing_photos_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->reorder_expedia_listing_photos_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **reorder_expedia_listing_photos_request** | [**ReorderExpediaListingPhotosRequest**](ReorderExpediaListingPhotosRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## request_expedia_listing_details_change

> <CreateExpediaAlteration202Response> request_expedia_listing_details_change(id, request_expedia_listing_details_change_request, opts)

Request a name or phone change

Opens a case with Expedia support for the property name (`kind: name`) or phone (`kind: phone`); Expedia answers by email.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
request_expedia_listing_details_change_request = Repull::RequestExpediaListingDetailsChangeRequest.new({kind: 'name', description: 'description_example'}) # RequestExpediaListingDetailsChangeRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Request a name or phone change
  result = api_instance.request_expedia_listing_details_change(id, request_expedia_listing_details_change_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->request_expedia_listing_details_change: #{e}"
end
```

#### Using the request_expedia_listing_details_change_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration202Response>, Integer, Hash)> request_expedia_listing_details_change_with_http_info(id, request_expedia_listing_details_change_request, opts)

```ruby
begin
  # Request a name or phone change
  data, status_code, headers = api_instance.request_expedia_listing_details_change_with_http_info(id, request_expedia_listing_details_change_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration202Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->request_expedia_listing_details_change_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **request_expedia_listing_details_change_request** | [**RequestExpediaListingDetailsChangeRequest**](RequestExpediaListingDetailsChangeRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration202Response**](CreateExpediaAlteration202Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## request_expedia_listing_location_change

> <CreateExpediaAlteration202Response> request_expedia_listing_location_change(id, request_expedia_listing_location_change_request, opts)

Request an address change

Opens a case with Expedia support (\"Request changes to basic property information\"); Expedia answers by email. `description`: what should change.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
request_expedia_listing_location_change_request = Repull::RequestExpediaListingLocationChangeRequest.new({description: 'description_example'}) # RequestExpediaListingLocationChangeRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Request an address change
  result = api_instance.request_expedia_listing_location_change(id, request_expedia_listing_location_change_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->request_expedia_listing_location_change: #{e}"
end
```

#### Using the request_expedia_listing_location_change_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration202Response>, Integer, Hash)> request_expedia_listing_location_change_with_http_info(id, request_expedia_listing_location_change_request, opts)

```ruby
begin
  # Request an address change
  data, status_code, headers = api_instance.request_expedia_listing_location_change_with_http_info(id, request_expedia_listing_location_change_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration202Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->request_expedia_listing_location_change_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **request_expedia_listing_location_change_request** | [**RequestExpediaListingLocationChangeRequest**](RequestExpediaListingLocationChangeRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration202Response**](CreateExpediaAlteration202Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## request_expedia_review

> <CreateExpediaAlteration201Response> request_expedia_review(id, request_expedia_review_request, opts)

Ask a guest for a review

Sends `message` with Expedia's review request to the guest of the stay.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull review id (GET /v1/reviews?platform=expedia).
request_expedia_review_request = Repull::RequestExpediaReviewRequest.new({message: 'message_example'}) # RequestExpediaReviewRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Ask a guest for a review
  result = api_instance.request_expedia_review(id, request_expedia_review_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->request_expedia_review: #{e}"
end
```

#### Using the request_expedia_review_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> request_expedia_review_with_http_info(id, request_expedia_review_request, opts)

```ruby
begin
  # Ask a guest for a review
  data, status_code, headers = api_instance.request_expedia_review_with_http_info(id, request_expedia_review_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->request_expedia_review_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull review id (GET /v1/reviews?platform&#x3D;expedia). |  |
| **request_expedia_review_request** | [**RequestExpediaReviewRequest**](RequestExpediaReviewRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## save_expedia_room_type

> <ExpediaJobAccepted> save_expedia_room_type(property_id, save_expedia_room_type_request)

Create or update an Expedia room type

Create a room type (or update one, with `roomType.roomTypeId`): layout, unit count, occupancy, base rate and amenities. Async: returns a `jobId`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
property_id = 'property_id_example' # String | Expedia property ID (Partner Central).
save_expedia_room_type_request = Repull::SaveExpediaRoomTypeRequest.new({room_type: Repull::ExpediaRoomTypeInput.new({units: 37, max_occupancy: 37, spaces: [Repull::ExpediaRoomTypeInputSpacesInner.new({space: 'Bedroom', beds: [Repull::ExpediaRoomTypeInputSpacesInnerBedsInner.new]})]})}) # SaveExpediaRoomTypeRequest | 

begin
  # Create or update an Expedia room type
  result = api_instance.save_expedia_room_type(property_id, save_expedia_room_type_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->save_expedia_room_type: #{e}"
end
```

#### Using the save_expedia_room_type_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ExpediaJobAccepted>, Integer, Hash)> save_expedia_room_type_with_http_info(property_id, save_expedia_room_type_request)

```ruby
begin
  # Create or update an Expedia room type
  data, status_code, headers = api_instance.save_expedia_room_type_with_http_info(property_id, save_expedia_room_type_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ExpediaJobAccepted>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->save_expedia_room_type_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Expedia property ID (Partner Central). |  |
| **save_expedia_room_type_request** | [**SaveExpediaRoomTypeRequest**](SaveExpediaRoomTypeRequest.md) |  |  |

### Return type

[**ExpediaJobAccepted**](ExpediaJobAccepted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_expedia_listing_cover_photo

> <CreateExpediaAlteration201Response> set_expedia_listing_cover_photo(id, set_expedia_listing_cover_photo_request, opts)

Set the cover photo

Partner Central's \"preferred primary photo\" of the property.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
set_expedia_listing_cover_photo_request = Repull::SetExpediaListingCoverPhotoRequest.new({photo_id: 'photo_id_example'}) # SetExpediaListingCoverPhotoRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Set the cover photo
  result = api_instance.set_expedia_listing_cover_photo(id, set_expedia_listing_cover_photo_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_listing_cover_photo: #{e}"
end
```

#### Using the set_expedia_listing_cover_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> set_expedia_listing_cover_photo_with_http_info(id, set_expedia_listing_cover_photo_request, opts)

```ruby
begin
  # Set the cover photo
  data, status_code, headers = api_instance.set_expedia_listing_cover_photo_with_http_info(id, set_expedia_listing_cover_photo_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_listing_cover_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **set_expedia_listing_cover_photo_request** | [**SetExpediaListingCoverPhotoRequest**](SetExpediaListingCoverPhotoRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_expedia_listing_rate_plan_status

> <CreateExpediaAlteration201Response> set_expedia_listing_rate_plan_status(id, rate_plan_id, set_expedia_listing_rate_plan_status_request, opts)

Activate or deactivate a rate plan

**Deprecated** — use `PATCH /v1/listings/{id}/rate-plans/expedia:{ratePlanId} with `active``, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  `active: false` deactivates, `true` reactivates. A linked package plan follows its parent.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
rate_plan_id = 'rate_plan_id_example' # String | Expedia rate plan id (GET …/rates).
set_expedia_listing_rate_plan_status_request = Repull::SetExpediaListingRatePlanStatusRequest.new({active: false}) # SetExpediaListingRatePlanStatusRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Activate or deactivate a rate plan
  result = api_instance.set_expedia_listing_rate_plan_status(id, rate_plan_id, set_expedia_listing_rate_plan_status_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_listing_rate_plan_status: #{e}"
end
```

#### Using the set_expedia_listing_rate_plan_status_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> set_expedia_listing_rate_plan_status_with_http_info(id, rate_plan_id, set_expedia_listing_rate_plan_status_request, opts)

```ruby
begin
  # Activate or deactivate a rate plan
  data, status_code, headers = api_instance.set_expedia_listing_rate_plan_status_with_http_info(id, rate_plan_id, set_expedia_listing_rate_plan_status_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_listing_rate_plan_status_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **rate_plan_id** | **String** | Expedia rate plan id (GET …/rates). |  |
| **set_expedia_listing_rate_plan_status_request** | [**SetExpediaListingRatePlanStatusRequest**](SetExpediaListingRatePlanStatusRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_expedia_property_offline

> <CreateExpediaAlteration201Response> set_expedia_property_offline(property_id, set_expedia_property_offline_request, opts)

Close the property's room types

Closes the room types (default: all) in Partner Central for two years (or `start`–`end`) — Partner Central's open/close rooms. Rates, restrictions and units are left alone; POST …/online reopens them.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
property_id = 'property_id_example' # String | 
set_expedia_property_offline_request = Repull::SetExpediaPropertyOfflineRequest.new # SetExpediaPropertyOfflineRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Close the property's room types
  result = api_instance.set_expedia_property_offline(property_id, set_expedia_property_offline_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_property_offline: #{e}"
end
```

#### Using the set_expedia_property_offline_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> set_expedia_property_offline_with_http_info(property_id, set_expedia_property_offline_request, opts)

```ruby
begin
  # Close the property's room types
  data, status_code, headers = api_instance.set_expedia_property_offline_with_http_info(property_id, set_expedia_property_offline_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_property_offline_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  |  |
| **set_expedia_property_offline_request** | [**SetExpediaPropertyOfflineRequest**](SetExpediaPropertyOfflineRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_expedia_property_online

> <CreateExpediaAlteration201Response> set_expedia_property_online(property_id, set_expedia_property_offline_request, opts)

Reopen the property's room types

Reopens the room types (default: all) closed with POST …/offline.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
property_id = 'property_id_example' # String | 
set_expedia_property_offline_request = Repull::SetExpediaPropertyOfflineRequest.new # SetExpediaPropertyOfflineRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Reopen the property's room types
  result = api_instance.set_expedia_property_online(property_id, set_expedia_property_offline_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_property_online: #{e}"
end
```

#### Using the set_expedia_property_online_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> set_expedia_property_online_with_http_info(property_id, set_expedia_property_offline_request, opts)

```ruby
begin
  # Reopen the property's room types
  data, status_code, headers = api_instance.set_expedia_property_online_with_http_info(property_id, set_expedia_property_offline_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_property_online_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  |  |
| **set_expedia_property_offline_request** | [**SetExpediaPropertyOfflineRequest**](SetExpediaPropertyOfflineRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_expedia_reservation_access_instructions

> <CreateExpediaAlteration201Response> set_expedia_reservation_access_instructions(code, set_expedia_reservation_access_instructions_request, opts)

Set the arrival instructions

Sets and reads back the booking's access instructions (`supported: false` on Expedia-model bookings).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
code = 'code_example' # String | The Expedia booking: its confirmation code (`EXP-…`) or Expedia reservation number.
set_expedia_reservation_access_instructions_request = Repull::SetExpediaReservationAccessInstructionsRequest.new({instructions: 'instructions_example'}) # SetExpediaReservationAccessInstructionsRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Set the arrival instructions
  result = api_instance.set_expedia_reservation_access_instructions(code, set_expedia_reservation_access_instructions_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_reservation_access_instructions: #{e}"
end
```

#### Using the set_expedia_reservation_access_instructions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> set_expedia_reservation_access_instructions_with_http_info(code, set_expedia_reservation_access_instructions_request, opts)

```ruby
begin
  # Set the arrival instructions
  data, status_code, headers = api_instance.set_expedia_reservation_access_instructions_with_http_info(code, set_expedia_reservation_access_instructions_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_reservation_access_instructions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** | The Expedia booking: its confirmation code (&#x60;EXP-…&#x60;) or Expedia reservation number. |  |
| **set_expedia_reservation_access_instructions_request** | [**SetExpediaReservationAccessInstructionsRequest**](SetExpediaReservationAccessInstructionsRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## set_expedia_sync

> <SetExpediaSync200Response> set_expedia_sync(property_id, set_expedia_sync_request)

Turn Expedia rates & availability sync on or off

On: the mapped listings' calendars (500 days) are pushed to Expedia, then kept in step as they change. Units for sale each night = mapped listings free that night; the rate is the room type's rate-source listing's price, or the lowest free unit's. Bookings come back as reservations on the unit they were assigned to.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
property_id = 'property_id_example' # String | Expedia property ID (Partner Central).
set_expedia_sync_request = Repull::SetExpediaSyncRequest.new({enabled: false}) # SetExpediaSyncRequest | 

begin
  # Turn Expedia rates & availability sync on or off
  result = api_instance.set_expedia_sync(property_id, set_expedia_sync_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_sync: #{e}"
end
```

#### Using the set_expedia_sync_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<SetExpediaSync200Response>, Integer, Hash)> set_expedia_sync_with_http_info(property_id, set_expedia_sync_request)

```ruby
begin
  # Turn Expedia rates & availability sync on or off
  data, status_code, headers = api_instance.set_expedia_sync_with_http_info(property_id, set_expedia_sync_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <SetExpediaSync200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->set_expedia_sync_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Expedia property ID (Partner Central). |  |
| **set_expedia_sync_request** | [**SetExpediaSyncRequest**](SetExpediaSyncRequest.md) |  |  |

### Return type

[**SetExpediaSync200Response**](SetExpediaSync200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_amenities

> <CreateExpediaAlteration201Response> update_expedia_listing_amenities(id, update_expedia_listing_amenities_request, opts)

Update an amenity module

Writes one amenity module (`moduleId`, e.g. `internet`, `parking`, `pets`) for the property, or (`scope: room`) only for this listing's room type. Each amenity: `amenityId`, `value`, and `exist: false` for Partner Central's \"no\". The read-back of the module is returned.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_amenities_request = Repull::UpdateExpediaListingAmenitiesRequest.new({module_id: 'module_id_example', amenities: [Repull::UpdateExpediaListingAmenitiesRequestAmenitiesInner.new({amenity_id: 'amenity_id_example'})]}) # UpdateExpediaListingAmenitiesRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update an amenity module
  result = api_instance.update_expedia_listing_amenities(id, update_expedia_listing_amenities_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_amenities: #{e}"
end
```

#### Using the update_expedia_listing_amenities_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_amenities_with_http_info(id, update_expedia_listing_amenities_request, opts)

```ruby
begin
  # Update an amenity module
  data, status_code, headers = api_instance.update_expedia_listing_amenities_with_http_info(id, update_expedia_listing_amenities_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_amenities_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_amenities_request** | [**UpdateExpediaListingAmenitiesRequest**](UpdateExpediaListingAmenitiesRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_availability

> <UpdateExpediaListingAvailability200Response> update_expedia_listing_availability(id, update_expedia_listing_availability_request)

Set the listing's Expedia availability

**Deprecated** — use `PUT /v1/availability/{id}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-availability). It is removed only once no one calls it.  An alias of `PUT /v1/availability/{propertyId}` (the same write and answer, plus `expedia`), which also takes `operations[]` with different values per night. `channels` can only be `[\"expedia\"]` here (any other is `422 invalid_params` on `channels`); without it the write goes to every channel the listing is on. Writes the listing's calendar for `dates` and marks its Expedia room type's nights for the next rates & availability push, which recomputes the room type from all its units. The calendar is the listing's own: every channel the listing is on gets the change. The `expedia` entry in `synced.channels` is `queued`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id (mapped as a unit of an Expedia room type).
update_expedia_listing_availability_request = Repull::UpdateExpediaListingAvailabilityRequest.new({dates: [Date.today]}) # UpdateExpediaListingAvailabilityRequest | 

begin
  # Set the listing's Expedia availability
  result = api_instance.update_expedia_listing_availability(id, update_expedia_listing_availability_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_availability: #{e}"
end
```

#### Using the update_expedia_listing_availability_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateExpediaListingAvailability200Response>, Integer, Hash)> update_expedia_listing_availability_with_http_info(id, update_expedia_listing_availability_request)

```ruby
begin
  # Set the listing's Expedia availability
  data, status_code, headers = api_instance.update_expedia_listing_availability_with_http_info(id, update_expedia_listing_availability_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateExpediaListingAvailability200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_availability_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id (mapped as a unit of an Expedia room type). |  |
| **update_expedia_listing_availability_request** | [**UpdateExpediaListingAvailabilityRequest**](UpdateExpediaListingAvailabilityRequest.md) |  |  |

### Return type

[**UpdateExpediaListingAvailability200Response**](UpdateExpediaListingAvailability200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_booking_settings

> <CreateExpediaAlteration201Response> update_expedia_listing_booking_settings(id, update_expedia_listing_booking_settings_request, opts)

Update the booking settings

Check-in window / check-out time (`checkInOut`) and cutoff times (`cutoffTimes`). The same-day booking cut-off (`cutoffTimes.bookingCutoffTime` / `bookingCutoffDay`) is a deprecated alias of `sameDayCutoff` on `PATCH /v1/listings/{id}/settings`: same Partner Central write.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_booking_settings_request = Repull::UpdateExpediaListingBookingSettingsRequest.new # UpdateExpediaListingBookingSettingsRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update the booking settings
  result = api_instance.update_expedia_listing_booking_settings(id, update_expedia_listing_booking_settings_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_booking_settings: #{e}"
end
```

#### Using the update_expedia_listing_booking_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_booking_settings_with_http_info(id, update_expedia_listing_booking_settings_request, opts)

```ruby
begin
  # Update the booking settings
  data, status_code, headers = api_instance.update_expedia_listing_booking_settings_with_http_info(id, update_expedia_listing_booking_settings_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_booking_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_booking_settings_request** | [**UpdateExpediaListingBookingSettingsRequest**](UpdateExpediaListingBookingSettingsRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_cancellation_policy

> <CreateExpediaAlteration201Response> update_expedia_listing_cancellation_policy(id, update_expedia_listing_cancellation_policy_request, opts)

Update a cancellation policy

Without `policyId`: the property's default policy — `window` 24, 48 or 72 (hours) or `nonrefundable`. With `policyId`: that policy's `name`, `window` (24h, 7d, 7d-14d, 14d-30d, nonrefundable, …) and `penalty` (first_night, two_nights, 50%, full, …). Partner Central offers each property its own set of windows.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_cancellation_policy_request = Repull::UpdateExpediaListingCancellationPolicyRequest.new({window: nil}) # UpdateExpediaListingCancellationPolicyRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update a cancellation policy
  result = api_instance.update_expedia_listing_cancellation_policy(id, update_expedia_listing_cancellation_policy_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_cancellation_policy: #{e}"
end
```

#### Using the update_expedia_listing_cancellation_policy_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_cancellation_policy_with_http_info(id, update_expedia_listing_cancellation_policy_request, opts)

```ruby
begin
  # Update a cancellation policy
  data, status_code, headers = api_instance.update_expedia_listing_cancellation_policy_with_http_info(id, update_expedia_listing_cancellation_policy_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_cancellation_policy_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_cancellation_policy_request** | [**UpdateExpediaListingCancellationPolicyRequest**](UpdateExpediaListingCancellationPolicyRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_checkin_guide

> <CreateExpediaAlteration201Response> update_expedia_listing_checkin_guide(id, update_expedia_listing_checkin_guide_request, opts)

Update the check-in / check-out guide

`checkInOut` (times, self check-in) and `checkOut`: the check-out tasks (`tasks`: ids from GET …/checkout-guide → true/false) and up to 3 free-text `instructions` (200 characters each; `[]` clears them). Shown publicly.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_checkin_guide_request = Repull::UpdateExpediaListingCheckinGuideRequest.new # UpdateExpediaListingCheckinGuideRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update the check-in / check-out guide
  result = api_instance.update_expedia_listing_checkin_guide(id, update_expedia_listing_checkin_guide_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_checkin_guide: #{e}"
end
```

#### Using the update_expedia_listing_checkin_guide_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_checkin_guide_with_http_info(id, update_expedia_listing_checkin_guide_request, opts)

```ruby
begin
  # Update the check-in / check-out guide
  data, status_code, headers = api_instance.update_expedia_listing_checkin_guide_with_http_info(id, update_expedia_listing_checkin_guide_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_checkin_guide_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_checkin_guide_request** | [**UpdateExpediaListingCheckinGuideRequest**](UpdateExpediaListingCheckinGuideRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_connectivity

> <UpdateExpediaListingConnectivity200Response> update_expedia_listing_connectivity(id, update_expedia_listing_connectivity_request, opts)

Turn Rate Auto-Renewal off or on

Partner Central's Rates and inventory → Auto renewal for the listing's Expedia property: `rateAutoRenewal: false` stops Expedia extending the rates and availability by itself (what you want while Repull pushes the calendar), `true` turns it back on. Read back from Partner Central before answering; already at that value → `changed: false` and nothing is sent. Works whether or not Repull manages the property's rates. The channel manager connection and automatic rate match are read only.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_connectivity_request = Repull::UpdateExpediaListingConnectivityRequest.new({rate_auto_renewal: false}) # UpdateExpediaListingConnectivityRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Turn Rate Auto-Renewal off or on
  result = api_instance.update_expedia_listing_connectivity(id, update_expedia_listing_connectivity_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_connectivity: #{e}"
end
```

#### Using the update_expedia_listing_connectivity_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateExpediaListingConnectivity200Response>, Integer, Hash)> update_expedia_listing_connectivity_with_http_info(id, update_expedia_listing_connectivity_request, opts)

```ruby
begin
  # Turn Rate Auto-Renewal off or on
  data, status_code, headers = api_instance.update_expedia_listing_connectivity_with_http_info(id, update_expedia_listing_connectivity_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateExpediaListingConnectivity200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_connectivity_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_connectivity_request** | [**UpdateExpediaListingConnectivityRequest**](UpdateExpediaListingConnectivityRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**UpdateExpediaListingConnectivity200Response**](UpdateExpediaListingConnectivity200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_descriptions

> <CreateExpediaAlteration201Response> update_expedia_listing_descriptions(id)

Descriptions (not editable on Expedia)

Always `422 not_editable_on_expedia`, with what to change instead.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.

begin
  # Descriptions (not editable on Expedia)
  result = api_instance.update_expedia_listing_descriptions(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_descriptions: #{e}"
end
```

#### Using the update_expedia_listing_descriptions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_descriptions_with_http_info(id)

```ruby
begin
  # Descriptions (not editable on Expedia)
  data, status_code, headers = api_instance.update_expedia_listing_descriptions_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_descriptions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## update_expedia_listing_fees

> <CreateExpediaAlteration201Response> update_expedia_listing_fees(id, update_expedia_listing_fees_request, opts)

Update a fee

A fee module (`moduleId`: mandatoryFeesFacilitiesAndServices, mandatoryFeesResortFee, parking, internet, breakfast, pets, …, with `amenities`), or a guest & occupancy fee (`guestFee`, with `FeeSetID` to update one). Partner Central has no delete for a guest fee: one on no rate plan is inactive.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_fees_request = Repull::UpdateExpediaListingFeesRequest.new # UpdateExpediaListingFeesRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update a fee
  result = api_instance.update_expedia_listing_fees(id, update_expedia_listing_fees_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_fees: #{e}"
end
```

#### Using the update_expedia_listing_fees_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_fees_with_http_info(id, update_expedia_listing_fees_request, opts)

```ruby
begin
  # Update a fee
  data, status_code, headers = api_instance.update_expedia_listing_fees_with_http_info(id, update_expedia_listing_fees_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_fees_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_fees_request** | [**UpdateExpediaListingFeesRequest**](UpdateExpediaListingFeesRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_house_rules

> <CreateExpediaAlteration201Response> update_expedia_listing_house_rules(id, update_expedia_listing_house_rules_request, opts)

Update the house rules

Writes the \"other policies\" module (`otherPolicies`) and / or the age policies & groups module (`ageAndGroups`), as amenity entries.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_house_rules_request = Repull::UpdateExpediaListingHouseRulesRequest.new # UpdateExpediaListingHouseRulesRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update the house rules
  result = api_instance.update_expedia_listing_house_rules(id, update_expedia_listing_house_rules_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_house_rules: #{e}"
end
```

#### Using the update_expedia_listing_house_rules_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_house_rules_with_http_info(id, update_expedia_listing_house_rules_request, opts)

```ruby
begin
  # Update the house rules
  data, status_code, headers = api_instance.update_expedia_listing_house_rules_with_http_info(id, update_expedia_listing_house_rules_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_house_rules_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_house_rules_request** | [**UpdateExpediaListingHouseRulesRequest**](UpdateExpediaListingHouseRulesRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_payment_terms

> <CreateExpediaAlteration201Response> update_expedia_listing_payment_terms(id, update_expedia_listing_payment_terms_request, opts)

Update the payment methods

The cards the property takes at the property (visa, mastercard, americanExpress, discover, jcb, dinersClub, carteBlanche, unionPay, debit) and cash.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_payment_terms_request = Repull::UpdateExpediaListingPaymentTermsRequest.new({cards: ['cards_example']}) # UpdateExpediaListingPaymentTermsRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update the payment methods
  result = api_instance.update_expedia_listing_payment_terms(id, update_expedia_listing_payment_terms_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_payment_terms: #{e}"
end
```

#### Using the update_expedia_listing_payment_terms_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_payment_terms_with_http_info(id, update_expedia_listing_payment_terms_request, opts)

```ruby
begin
  # Update the payment methods
  data, status_code, headers = api_instance.update_expedia_listing_payment_terms_with_http_info(id, update_expedia_listing_payment_terms_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_payment_terms_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_payment_terms_request** | [**UpdateExpediaListingPaymentTermsRequest**](UpdateExpediaListingPaymentTermsRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_permits

> <CreateExpediaAlteration201Response> update_expedia_listing_permits(id, update_expedia_listing_permits_request, opts)

Update the registration / permits

Saves Partner Central's regulatory settings (`settings`: the fields of GET …/permits with their values).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_permits_request = Repull::UpdateExpediaListingPermitsRequest.new({settings: { key: 3.56}}) # UpdateExpediaListingPermitsRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update the registration / permits
  result = api_instance.update_expedia_listing_permits(id, update_expedia_listing_permits_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_permits: #{e}"
end
```

#### Using the update_expedia_listing_permits_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_permits_with_http_info(id, update_expedia_listing_permits_request, opts)

```ruby
begin
  # Update the registration / permits
  data, status_code, headers = api_instance.update_expedia_listing_permits_with_http_info(id, update_expedia_listing_permits_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_permits_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_permits_request** | [**UpdateExpediaListingPermitsRequest**](UpdateExpediaListingPermitsRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_photo

> <CreateExpediaAlteration201Response> update_expedia_listing_photo(id, update_expedia_listing_photo_request, opts)

Update a photo

Caption (alt text), label (`labels` id; null clears), the room types the photo is on (`room_type_ids`; [] takes it off every room) and `room_cover: true` — the photo becomes the cover of this listing's room type (`rooms[].roomCover` in GET), and is put on the room type if it is not on it yet.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_photo_request = Repull::UpdateExpediaListingPhotoRequest.new({photo_id: 'photo_id_example'}) # UpdateExpediaListingPhotoRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update a photo
  result = api_instance.update_expedia_listing_photo(id, update_expedia_listing_photo_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_photo: #{e}"
end
```

#### Using the update_expedia_listing_photo_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_photo_with_http_info(id, update_expedia_listing_photo_request, opts)

```ruby
begin
  # Update a photo
  data, status_code, headers = api_instance.update_expedia_listing_photo_with_http_info(id, update_expedia_listing_photo_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_photo_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_photo_request** | [**UpdateExpediaListingPhotoRequest**](UpdateExpediaListingPhotoRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_points_of_interest

> <CreateExpediaAlteration201Response> update_expedia_listing_points_of_interest(id, update_expedia_listing_points_of_interest_request, opts)

Set the points of interest

The ids to show (Expedia place ids; up to 10). Ones left out are removed.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_points_of_interest_request = Repull::UpdateExpediaListingPointsOfInterestRequest.new({poi_ids: ['poi_ids_example']}) # UpdateExpediaListingPointsOfInterestRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Set the points of interest
  result = api_instance.update_expedia_listing_points_of_interest(id, update_expedia_listing_points_of_interest_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_points_of_interest: #{e}"
end
```

#### Using the update_expedia_listing_points_of_interest_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_points_of_interest_with_http_info(id, update_expedia_listing_points_of_interest_request, opts)

```ruby
begin
  # Set the points of interest
  data, status_code, headers = api_instance.update_expedia_listing_points_of_interest_with_http_info(id, update_expedia_listing_points_of_interest_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_points_of_interest_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_points_of_interest_request** | [**UpdateExpediaListingPointsOfInterestRequest**](UpdateExpediaListingPointsOfInterestRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_pricing

> <UpdateExpediaListingAvailability200Response> update_expedia_listing_pricing(id, update_expedia_listing_pricing_request)

Set the listing's Expedia prices

**Deprecated** — use `PUT /v1/availability/{id}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-availability). It is removed only once no one calls it.  An alias of `PUT /v1/availability/{propertyId}` (the same write and answer, plus `expedia`), which also takes `operations[]` with different values per night. `channels` can only be `[\"expedia\"]` here (any other is `422 invalid_params` on `channels`); without it the write goes to every channel the listing is on. Writes the listing's calendar for `dates` and marks its Expedia room type's nights for the next rates & availability push, which recomputes the room type from all its units. The calendar is the listing's own: every channel the listing is on gets the change. The `expedia` entry in `synced.channels` is `queued`. Open or close nights with `PUT /v1/channels/expedia/listings/{id}/availability`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id (mapped as a unit of an Expedia room type).
update_expedia_listing_pricing_request = Repull::UpdateExpediaListingPricingRequest.new({dates: [Date.today]}) # UpdateExpediaListingPricingRequest | 

begin
  # Set the listing's Expedia prices
  result = api_instance.update_expedia_listing_pricing(id, update_expedia_listing_pricing_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_pricing: #{e}"
end
```

#### Using the update_expedia_listing_pricing_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UpdateExpediaListingAvailability200Response>, Integer, Hash)> update_expedia_listing_pricing_with_http_info(id, update_expedia_listing_pricing_request)

```ruby
begin
  # Set the listing's Expedia prices
  data, status_code, headers = api_instance.update_expedia_listing_pricing_with_http_info(id, update_expedia_listing_pricing_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UpdateExpediaListingAvailability200Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_pricing_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id (mapped as a unit of an Expedia room type). |  |
| **update_expedia_listing_pricing_request** | [**UpdateExpediaListingPricingRequest**](UpdateExpediaListingPricingRequest.md) |  |  |

### Return type

[**UpdateExpediaListingAvailability200Response**](UpdateExpediaListingAvailability200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_rate_plan

> <CreateExpediaAlteration201Response> update_expedia_listing_rate_plan(id, rate_plan_id, update_expedia_listing_rate_plan_request, opts)

Update a rate plan

**Deprecated** — use `PATCH /v1/listings/{id}/rate-plans/expedia:{ratePlanId}`, which does the same for every channel. This endpoint keeps working; every response carries `Deprecation: true` and a `Link` to the [migration guide](https://repull.dev/docs/channel-endpoints-migration#expedia-rates). It is removed only once no one calls it.  Keys left out keep their value; null clears a restriction. The read-back and any field Partner Central did not take (`mismatches`) are returned.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
rate_plan_id = 'rate_plan_id_example' # String | Expedia rate plan id (GET …/rates).
update_expedia_listing_rate_plan_request = Repull::UpdateExpediaListingRatePlanRequest.new # UpdateExpediaListingRatePlanRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update a rate plan
  result = api_instance.update_expedia_listing_rate_plan(id, rate_plan_id, update_expedia_listing_rate_plan_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_rate_plan: #{e}"
end
```

#### Using the update_expedia_listing_rate_plan_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, update_expedia_listing_rate_plan_request, opts)

```ruby
begin
  # Update a rate plan
  data, status_code, headers = api_instance.update_expedia_listing_rate_plan_with_http_info(id, rate_plan_id, update_expedia_listing_rate_plan_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_rate_plan_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **rate_plan_id** | **String** | Expedia rate plan id (GET …/rates). |  |
| **update_expedia_listing_rate_plan_request** | [**UpdateExpediaListingRatePlanRequest**](UpdateExpediaListingRatePlanRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_listing_room

> <CreateExpediaAlteration201Response> update_expedia_listing_room(id, update_expedia_listing_room_request, opts)

Update the room type

Occupancy, smoking policy and spaces (bedrooms, beds), and the room name from Expedia's picklist (`name`: room type + up to 2 features — Expedia has no free-text room name). The unit count is never changed.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
id = 56 # Integer | Repull listing id, mapped as a unit of an Expedia room type.
update_expedia_listing_room_request = Repull::UpdateExpediaListingRoomRequest.new # UpdateExpediaListingRoomRequest | 
opts = {
  wait: true # Boolean | `false`: queue the Partner Central job and answer 202 at once.
}

begin
  # Update the room type
  result = api_instance.update_expedia_listing_room(id, update_expedia_listing_room_request, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_room: #{e}"
end
```

#### Using the update_expedia_listing_room_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateExpediaAlteration201Response>, Integer, Hash)> update_expedia_listing_room_with_http_info(id, update_expedia_listing_room_request, opts)

```ruby
begin
  # Update the room type
  data, status_code, headers = api_instance.update_expedia_listing_room_with_http_info(id, update_expedia_listing_room_request, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateExpediaAlteration201Response>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_listing_room_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **Integer** | Repull listing id, mapped as a unit of an Expedia room type. |  |
| **update_expedia_listing_room_request** | [**UpdateExpediaListingRoomRequest**](UpdateExpediaListingRoomRequest.md) |  |  |
| **wait** | **Boolean** | &#x60;false&#x60;: queue the Partner Central job and answer 202 at once. | [optional] |

### Return type

[**CreateExpediaAlteration201Response**](CreateExpediaAlteration201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_expedia_property

> <ExpediaJobAccepted> update_expedia_property(property_id, expedia_property_update)

Update Expedia property policies

Edit the property's policies and compliance in Partner Central. Send only what changes. Async: returns a `jobId`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::ExpediaApi.new
property_id = 'property_id_example' # String | Expedia property ID (Partner Central).
expedia_property_update = Repull::ExpediaPropertyUpdate.new # ExpediaPropertyUpdate | 

begin
  # Update Expedia property policies
  result = api_instance.update_expedia_property(property_id, expedia_property_update)
  p result
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_property: #{e}"
end
```

#### Using the update_expedia_property_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ExpediaJobAccepted>, Integer, Hash)> update_expedia_property_with_http_info(property_id, expedia_property_update)

```ruby
begin
  # Update Expedia property policies
  data, status_code, headers = api_instance.update_expedia_property_with_http_info(property_id, expedia_property_update)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ExpediaJobAccepted>
rescue Repull::ApiError => e
  puts "Error when calling ExpediaApi->update_expedia_property_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Expedia property ID (Partner Central). |  |
| **expedia_property_update** | [**ExpediaPropertyUpdate**](ExpediaPropertyUpdate.md) |  |  |

### Return type

[**ExpediaJobAccepted**](ExpediaJobAccepted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json

