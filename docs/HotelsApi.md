# Repull::HotelsApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**create_group_hold**](HotelsApi.md#create_group_hold) | **POST** /v1/group-holds | Create a group hold |
| [**create_unit_block**](HotelsApi.md#create_unit_block) | **POST** /v1/unit-blocks | Block units |
| [**delete_group_hold**](HotelsApi.md#delete_group_hold) | **DELETE** /v1/group-holds/{id} | Release a group hold |
| [**delete_unit_block**](HotelsApi.md#delete_unit_block) | **DELETE** /v1/unit-blocks/{id} | Remove a unit block |
| [**get_group_hold**](HotelsApi.md#get_group_hold) | **GET** /v1/group-holds/{id} | Get a group hold |
| [**get_hotel**](HotelsApi.md#get_hotel) | **GET** /v1/hotels/{id} | Get a hotel |
| [**get_unit_block**](HotelsApi.md#get_unit_block) | **GET** /v1/unit-blocks/{id} | Get a unit block |
| [**list_group_holds**](HotelsApi.md#list_group_holds) | **GET** /v1/group-holds | List group holds |
| [**list_hotels**](HotelsApi.md#list_hotels) | **GET** /v1/hotels | List hotels |
| [**list_unit_blocks**](HotelsApi.md#list_unit_blocks) | **GET** /v1/unit-blocks | List unit blocks |


## create_group_hold

> <GroupHold> create_group_hold(group_hold_create_request)

Create a group hold

Holds `quantity` units of each listing (room type) for every night from `startDate` to the night before `endDate` (a line may narrow its own dates), in the property's PMS first, then here. `status`: `confirmed` (contracted), `tentative` (default) or `inquiry` (a lead). Book the group's rooms with `POST /v1/reservations` → `groupHoldId`; release what is left with `DELETE /v1/group-holds/{id}`.  ### Providers  | Provider | Group holds | |---|---| | Cloudbeds | ✓ (allotment blocks). Each hold belongs to a Cloudbeds group: send its `groupCode`, or one is created where the account allows it — otherwise `422 pms_rejected` says to create the group in Cloudbeds. | | Mews, Booking.com, tiket.com, vacation-rental PMSs | `422 pms_write_unsupported` |  `GET /v1/listings/{id}` → `capabilities.inventory.groupHolds` says what each listing supports.  The connection's write policy applies: with `reservations.api` off, `409 pms_writes_off`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new
group_hold_create_request = Repull::GroupHoldCreateRequest.new({name: 'Feather offsite', start_date: Date.parse('Wed Mar 10 00:00:00 UTC 2027'), end_date: Date.parse('Fri Mar 12 00:00:00 UTC 2027'), units: [Repull::GroupHoldCreateRequestUnitsInner.new({listing_id: 30908, quantity: 5})]}) # GroupHoldCreateRequest | 

begin
  # Create a group hold
  result = api_instance.create_group_hold(group_hold_create_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->create_group_hold: #{e}"
end
```

#### Using the create_group_hold_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GroupHold>, Integer, Hash)> create_group_hold_with_http_info(group_hold_create_request)

```ruby
begin
  # Create a group hold
  data, status_code, headers = api_instance.create_group_hold_with_http_info(group_hold_create_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GroupHold>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->create_group_hold_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **group_hold_create_request** | [**GroupHoldCreateRequest**](GroupHoldCreateRequest.md) |  |  |

### Return type

[**GroupHold**](GroupHold.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## create_unit_block

> <UnitBlock> create_unit_block(unit_block_create_request)

Block units

Takes units out of sale in the property's PMS, then records the block here. One block may cover units of several room types of one property.  - `blocked` — out of sale (owner stay, event). - `out_of_service` — out of order (maintenance). - `hold` — kept for a guest (`guest`) for `holdHours`; when it lapses the PMS releases the units.  `endDate` is exclusive, like a checkout date. Units come from `GET /v1/listings/{id}/units`.  ### Providers  | Provider | `blocked` / `out_of_service` | `hold` | |---|---|---| | Cloudbeds | ✓ (room blocks) | ✓ (courtesy hold; needs `guest.email` and `guest.phone`, up to 8,760 hours) | | Mews, Booking.com, tiket.com, vacation-rental PMSs | `422 pms_write_unsupported` | `422 pms_write_unsupported` |  `GET /v1/listings/{id}` → `capabilities.inventory` says what each listing supports.  The connection's write policy applies: with `reservations.api` off, `409 pms_writes_off`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new
unit_block_create_request = Repull::UnitBlockCreateRequest.new({type: 'type_example', start_date: Date.parse('Wed Mar 10 00:00:00 UTC 2027'), end_date: Date.parse('Fri Mar 12 00:00:00 UTC 2027'), units: [Repull::UnitBlockCreateRequestUnitsInner.new({listing_id: 30908, unit_id: '679314-2'})]}) # UnitBlockCreateRequest | 

begin
  # Block units
  result = api_instance.create_unit_block(unit_block_create_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->create_unit_block: #{e}"
end
```

#### Using the create_unit_block_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UnitBlock>, Integer, Hash)> create_unit_block_with_http_info(unit_block_create_request)

```ruby
begin
  # Block units
  data, status_code, headers = api_instance.create_unit_block_with_http_info(unit_block_create_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UnitBlock>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->create_unit_block_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **unit_block_create_request** | [**UnitBlockCreateRequest**](UnitBlockCreateRequest.md) |  |  |

### Return type

[**UnitBlock**](UnitBlock.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## delete_group_hold

> <InventoryDeleted> delete_group_hold(id)

Release a group hold

Releases the hold's unbooked units back to sale: in the PMS first, then here. Bookings already made against it stay. Refused with `422 pms_write_unsupported` where the provider cannot, and `409 pms_writes_off` when the connection's write policy turns API writes off. Refused with `403 listing_inactive` while the hold covers a listing that is inactive in Repull.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new
id = 'id_example' # String | 

begin
  # Release a group hold
  result = api_instance.delete_group_hold(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->delete_group_hold: #{e}"
end
```

#### Using the delete_group_hold_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<InventoryDeleted>, Integer, Hash)> delete_group_hold_with_http_info(id)

```ruby
begin
  # Release a group hold
  data, status_code, headers = api_instance.delete_group_hold_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <InventoryDeleted>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->delete_group_hold_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |

### Return type

[**InventoryDeleted**](InventoryDeleted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## delete_unit_block

> <InventoryDeleted> delete_unit_block(id)

Remove a unit block

Puts the block's units back on sale: removed in the PMS first, then here. A block the PMS no longer has is removed here too. Refused with `422 pms_write_unsupported` where the provider cannot remove blocks, and `409 pms_writes_off` when the connection's write policy turns API writes off. Refused with `403 listing_inactive` while the block covers a listing that is inactive in Repull.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new
id = 'id_example' # String | 

begin
  # Remove a unit block
  result = api_instance.delete_unit_block(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->delete_unit_block: #{e}"
end
```

#### Using the delete_unit_block_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<InventoryDeleted>, Integer, Hash)> delete_unit_block_with_http_info(id)

```ruby
begin
  # Remove a unit block
  data, status_code, headers = api_instance.delete_unit_block_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <InventoryDeleted>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->delete_unit_block_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  |  |

### Return type

[**InventoryDeleted**](InventoryDeleted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_group_hold

> <GroupHold> get_group_hold(id)

Get a group hold

One hold with units held and booked per listing and night. Units on listings that are inactive in Repull are left out; a hold only on inactive listings answers `403 listing_inactive`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new
id = 'id_example' # String | The hold id — the code bookings reference (`groupHoldId`).

begin
  # Get a group hold
  result = api_instance.get_group_hold(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->get_group_hold: #{e}"
end
```

#### Using the get_group_hold_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GroupHold>, Integer, Hash)> get_group_hold_with_http_info(id)

```ruby
begin
  # Get a group hold
  data, status_code, headers = api_instance.get_group_hold_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GroupHold>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->get_group_hold_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The hold id — the code bookings reference (&#x60;groupHoldId&#x60;). |  |

### Return type

[**GroupHold**](GroupHold.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_hotel

> <GetHotel200Response> get_hotel(id)

Get a hotel

One hotel with its room types. `id` is from `GET /v1/hotels`, or a listing's `hotel.id`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new
id = 'booking:255832' # String | A hotel id from `GET /v1/hotels`, or a listing's `hotel.id`: a Repull hotel id (`30910`), `booking:<hotelId>` for a Booking.com property, or `airbnb:<propertyId>` for an Airbnb property.

begin
  # Get a hotel
  result = api_instance.get_hotel(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->get_hotel: #{e}"
end
```

#### Using the get_hotel_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetHotel200Response>, Integer, Hash)> get_hotel_with_http_info(id)

```ruby
begin
  # Get a hotel
  data, status_code, headers = api_instance.get_hotel_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetHotel200Response>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->get_hotel_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | A hotel id from &#x60;GET /v1/hotels&#x60;, or a listing&#39;s &#x60;hotel.id&#x60;: a Repull hotel id (&#x60;30910&#x60;), &#x60;booking:&lt;hotelId&gt;&#x60; for a Booking.com property, or &#x60;airbnb:&lt;propertyId&gt;&#x60; for an Airbnb property. |  |

### Return type

[**GetHotel200Response**](GetHotel200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_unit_block

> <UnitBlock> get_unit_block(id)

Get a unit block

One block with every unit it covers. Units on listings that are inactive in Repull are left out; a block only on inactive listings answers `403 listing_inactive`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new
id = 'id_example' # String | The block id (the PMS's id, e.g. a Cloudbeds room block id).

begin
  # Get a unit block
  result = api_instance.get_unit_block(id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->get_unit_block: #{e}"
end
```

#### Using the get_unit_block_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<UnitBlock>, Integer, Hash)> get_unit_block_with_http_info(id)

```ruby
begin
  # Get a unit block
  data, status_code, headers = api_instance.get_unit_block_with_http_info(id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <UnitBlock>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->get_unit_block_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The block id (the PMS&#39;s id, e.g. a Cloudbeds room block id). |  |

### Return type

[**UnitBlock**](UnitBlock.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_group_holds

> <ListGroupHolds200Response> list_group_holds(opts)

List group holds

Inventory held for groups (weddings, tours, events): per listing (room type) and night, how many units are held and how many are already booked against the hold. Holds made in the PMS appear too, refreshed on every sync. Book against a hold with `POST /v1/reservations` → `groupHoldId`. See the Multi-unit bookings, blocks & holds guide. Units on listings that are inactive in Repull are left out, and a hold only on inactive listings is not listed.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new
opts = {
  listing_id: 56, # Integer | Only holds on this listing (room type).
  hotel_id: 'hotel_id_example', # String | Only holds on this hotel's room types (`GET /v1/hotels`).
  start_date: Date.parse('2013-10-20'), # Date | Holds that end after this date.
  end_date: Date.parse('2013-10-20'), # Date | Holds that start before this date.
  status: 'confirmed', # String | 
  limit: 56, # Integer | Max items per page (cap is 100; over-cap returns 422).
  cursor: 'cursor_example' # String | Opaque base64 cursor returned in the previous response's `pagination.nextCursor`. Omit to fetch the first page.
}

begin
  # List group holds
  result = api_instance.list_group_holds(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->list_group_holds: #{e}"
end
```

#### Using the list_group_holds_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListGroupHolds200Response>, Integer, Hash)> list_group_holds_with_http_info(opts)

```ruby
begin
  # List group holds
  data, status_code, headers = api_instance.list_group_holds_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListGroupHolds200Response>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->list_group_holds_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **Integer** | Only holds on this listing (room type). | [optional] |
| **hotel_id** | **String** | Only holds on this hotel&#39;s room types (&#x60;GET /v1/hotels&#x60;). | [optional] |
| **start_date** | **Date** | Holds that end after this date. | [optional] |
| **end_date** | **Date** | Holds that start before this date. | [optional] |
| **status** | **String** |  | [optional] |
| **limit** | **Integer** | Max items per page (cap is 100; over-cap returns 422). | [optional][default to 25] |
| **cursor** | **String** | Opaque base64 cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page. | [optional] |

### Return type

[**ListGroupHolds200Response**](ListGroupHolds200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_hotels

> <ListHotels200Response> list_hotels

List hotels

Your workspace's hotels: hotels from a hotel PMS (Cloudbeds, Mews), Booking.com properties with several room types or rooms, and Airbnb multi-unit properties (id `airbnb:<propertyId>`, with `name`, `status` and `hostId`; a property with no rooms yet is listed too). Each room type is a listing — `GET /v1/hotels/{id}` lists them with their room counts. A hotel itself is never booked: availability, prices and reservations live on its room types. See the Hotels & multi-unit guide.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new

begin
  # List hotels
  result = api_instance.list_hotels
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->list_hotels: #{e}"
end
```

#### Using the list_hotels_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListHotels200Response>, Integer, Hash)> list_hotels_with_http_info

```ruby
begin
  # List hotels
  data, status_code, headers = api_instance.list_hotels_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListHotels200Response>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->list_hotels_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**ListHotels200Response**](ListHotels200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_unit_blocks

> <ListUnitBlocks200Response> list_unit_blocks(opts)

List unit blocks

Units taken out of sale for a date range: `blocked` (owner stays, events, house use), `out_of_service` (maintenance) and `hold` (kept for a named guest until it lapses). Blocks made in the PMS appear too, refreshed on every sync. One entry per block, with every unit it covers. Overlapping filter: `startDate`/`endDate` return blocks that touch the range. Blocked units count as taken in `GET /v1/availability/{propertyId}` → `units`. See the Multi-unit bookings, blocks & holds guide. Units on listings that are inactive in Repull are left out, and a block only on inactive listings is not listed.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::HotelsApi.new
opts = {
  listing_id: 56, # Integer | Only blocks on this listing (room type).
  hotel_id: 'hotel_id_example', # String | Only blocks on this hotel's room types (`GET /v1/hotels`).
  start_date: Date.parse('2013-10-20'), # Date | Blocks that end after this date.
  end_date: Date.parse('2013-10-20'), # Date | Blocks that start before this date.
  type: 'blocked', # String | 
  limit: 56, # Integer | Max items per page (cap is 100; over-cap returns 422).
  cursor: 'cursor_example' # String | Opaque base64 cursor returned in the previous response's `pagination.nextCursor`. Omit to fetch the first page.
}

begin
  # List unit blocks
  result = api_instance.list_unit_blocks(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->list_unit_blocks: #{e}"
end
```

#### Using the list_unit_blocks_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListUnitBlocks200Response>, Integer, Hash)> list_unit_blocks_with_http_info(opts)

```ruby
begin
  # List unit blocks
  data, status_code, headers = api_instance.list_unit_blocks_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListUnitBlocks200Response>
rescue Repull::ApiError => e
  puts "Error when calling HotelsApi->list_unit_blocks_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **Integer** | Only blocks on this listing (room type). | [optional] |
| **hotel_id** | **String** | Only blocks on this hotel&#39;s room types (&#x60;GET /v1/hotels&#x60;). | [optional] |
| **start_date** | **Date** | Blocks that end after this date. | [optional] |
| **end_date** | **Date** | Blocks that start before this date. | [optional] |
| **type** | **String** |  | [optional] |
| **limit** | **Integer** | Max items per page (cap is 100; over-cap returns 422). | [optional][default to 25] |
| **cursor** | **String** | Opaque base64 cursor returned in the previous response&#39;s &#x60;pagination.nextCursor&#x60;. Omit to fetch the first page. | [optional] |

### Return type

[**ListUnitBlocks200Response**](ListUnitBlocks200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json

