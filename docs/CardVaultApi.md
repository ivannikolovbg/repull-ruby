# Repull::CardVaultApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**delete_card**](CardVaultApi.md#delete_card) | **DELETE** /v1/cards/{token} | Delete a vaulted card |
| [**get_card**](CardVaultApi.md#get_card) | **GET** /v1/cards/{token} | Get a vaulted card |
| [**get_workspace_settings**](CardVaultApi.md#get_workspace_settings) | **GET** /v1/workspace/settings | Get workspace settings |
| [**list_cards**](CardVaultApi.md#list_cards) | **GET** /v1/cards | List vaulted cards |
| [**reveal_card**](CardVaultApi.md#reveal_card) | **POST** /v1/cards/{token}/reveal | Create a one-time reveal link |
| [**update_workspace_settings**](CardVaultApi.md#update_workspace_settings) | **PATCH** /v1/workspace/settings | Update workspace settings |


## delete_card

> <ListCards200ResponseDataInner> delete_card(token)

Delete a vaulted card

Wipes the card's number and security code from storage. The masked card stays (`status: \"deleted\"`), the reservation's `card.status` becomes `deleted`, and `reservation.card.deleted` fires. Reveal links already issued stop working. A second delete answers `410 card_deleted`. Free. Cards are also deleted automatically `deleteAfterDays` after check-out (`PATCH /v1/workspace/settings`).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::CardVaultApi.new
token = 'card_7Hq2LmX9pR4tVb8KzN3wYc6D' # String | The card token: `card.token` on `GET /v1/reservations/{id}`, or from `GET /v1/cards`.

begin
  # Delete a vaulted card
  result = api_instance.delete_card(token)
  p result
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->delete_card: #{e}"
end
```

#### Using the delete_card_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListCards200ResponseDataInner>, Integer, Hash)> delete_card_with_http_info(token)

```ruby
begin
  # Delete a vaulted card
  data, status_code, headers = api_instance.delete_card_with_http_info(token)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListCards200ResponseDataInner>
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->delete_card_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **token** | **String** | The card token: &#x60;card.token&#x60; on &#x60;GET /v1/reservations/{id}&#x60;, or from &#x60;GET /v1/cards&#x60;. |  |

### Return type

[**ListCards200ResponseDataInner**](ListCards200ResponseDataInner.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_card

> <GetCard200Response> get_card(token)

Get a vaulted card

One card from the card vault, masked, with its reveal history (who asked for a reveal link, when, and when and from where it was opened). Never the number or security code.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::CardVaultApi.new
token = 'card_7Hq2LmX9pR4tVb8KzN3wYc6D' # String | The card token: `card.token` on `GET /v1/reservations/{id}`, or from `GET /v1/cards`.

begin
  # Get a vaulted card
  result = api_instance.get_card(token)
  p result
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->get_card: #{e}"
end
```

#### Using the get_card_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetCard200Response>, Integer, Hash)> get_card_with_http_info(token)

```ruby
begin
  # Get a vaulted card
  data, status_code, headers = api_instance.get_card_with_http_info(token)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetCard200Response>
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->get_card_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **token** | **String** | The card token: &#x60;card.token&#x60; on &#x60;GET /v1/reservations/{id}&#x60;, or from &#x60;GET /v1/cards&#x60;. |  |

### Return type

[**GetCard200Response**](GetCard200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_workspace_settings

> <GetWorkspaceSettings200Response> get_workspace_settings

Get workspace settings

The workspace's settings. Today: the card vault (`cardVault`) — whether it is on, its status, the auto-delete window, its price and usage. A sub-workspace (`X-Workspace-Id`) reads its parent's setting.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::CardVaultApi.new

begin
  # Get workspace settings
  result = api_instance.get_workspace_settings
  p result
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->get_workspace_settings: #{e}"
end
```

#### Using the get_workspace_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetWorkspaceSettings200Response>, Integer, Hash)> get_workspace_settings_with_http_info

```ruby
begin
  # Get workspace settings
  data, status_code, headers = api_instance.get_workspace_settings_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetWorkspaceSettings200Response>
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->get_workspace_settings_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**GetWorkspaceSettings200Response**](GetWorkspaceSettings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_cards

> <ListCards200Response> list_cards(opts)

List vaulted cards

The cards in this workspace's card vault, newest first, masked (never a number or security code). Filter by `reservationId` or `status`. Every reservation also carries its card as `card`. Needs the card vault on (`403 card_vault_disabled` otherwise).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::CardVaultApi.new
opts = {
  reservation_id: 56, # Integer | Only the cards of this reservation.
  status: 'active', # String | Only cards in this state.
  limit: 56, # Integer | 
  cursor: 'cursor_example' # String | The cursor from the previous page (`pagination`).
}

begin
  # List vaulted cards
  result = api_instance.list_cards(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->list_cards: #{e}"
end
```

#### Using the list_cards_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListCards200Response>, Integer, Hash)> list_cards_with_http_info(opts)

```ruby
begin
  # List vaulted cards
  data, status_code, headers = api_instance.list_cards_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListCards200Response>
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->list_cards_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reservation_id** | **Integer** | Only the cards of this reservation. | [optional] |
| **status** | **String** | Only cards in this state. | [optional] |
| **limit** | **Integer** |  | [optional][default to 50] |
| **cursor** | **String** | The cursor from the previous page (&#x60;pagination&#x60;). | [optional] |

### Return type

[**ListCards200Response**](ListCards200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## reveal_card

> <RevealCard201Response> reveal_card(token, opts)

Create a one-time reveal link

A single-use link, valid 10 minutes, to a page on `vault.repull.dev` that shows the card number, expiry, holder and — once per card — the security code. Open it in a browser (or an iframe) and press **Show card**; after that the link answers `410`. The API never returns the card number itself. Every reveal is logged (`GET /v1/cards/{token}` → `reveals`). Free. Optional body `{ \"show\": [\"card\"] }` to leave the security code out (default `[\"card\", \"cvc\"]`).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::CardVaultApi.new
token = 'card_7Hq2LmX9pR4tVb8KzN3wYc6D' # String | The card token: `card.token` on `GET /v1/reservations/{id}`, or from `GET /v1/cards`.
opts = {
  reveal_card_request: Repull::RevealCardRequest.new # RevealCardRequest | 
}

begin
  # Create a one-time reveal link
  result = api_instance.reveal_card(token, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->reveal_card: #{e}"
end
```

#### Using the reveal_card_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RevealCard201Response>, Integer, Hash)> reveal_card_with_http_info(token, opts)

```ruby
begin
  # Create a one-time reveal link
  data, status_code, headers = api_instance.reveal_card_with_http_info(token, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RevealCard201Response>
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->reveal_card_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **token** | **String** | The card token: &#x60;card.token&#x60; on &#x60;GET /v1/reservations/{id}&#x60;, or from &#x60;GET /v1/cards&#x60;. |  |
| **reveal_card_request** | [**RevealCardRequest**](RevealCardRequest.md) |  | [optional] |

### Return type

[**RevealCard201Response**](RevealCard201Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json


## update_workspace_settings

> <GetWorkspaceSettings200Response> update_workspace_settings(update_workspace_settings_request)

Update workspace settings

Turn the card vault on or off, or set how long cards are kept after check-out.  `{ \"cardVault\": { \"enabled\": true } }` turns it on: every card that arrives on this workspace's (and its sub-workspaces') reservations from then on is tokenized, and the stored cards for current and future stays are tokenized at once (`tokenizedNow`; `GET` shows `cardsToTokenize` beforehand). **$0.03 per tokenized card**, once, on the monthly Repull invoice; reveals and deletes are free. It needs a paid Repull plan (`409 plan_required`) with a saved payment method (`409 payment_method_required`); nothing is created or billed when refused. `{ \"cardVault\": { \"enabled\": false } }` stops new tokens and charges; existing tokens stay and can still be deleted. `deleteAfterDays`: days after check-out before a card is deleted automatically (default 30, `null` = keep). Set on the parent workspace: a sub-workspace answers `403 forbidden`.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::CardVaultApi.new
update_workspace_settings_request = Repull::UpdateWorkspaceSettingsRequest.new({card_vault: Repull::UpdateWorkspaceSettingsRequestCardVault.new}) # UpdateWorkspaceSettingsRequest | 

begin
  # Update workspace settings
  result = api_instance.update_workspace_settings(update_workspace_settings_request)
  p result
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->update_workspace_settings: #{e}"
end
```

#### Using the update_workspace_settings_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetWorkspaceSettings200Response>, Integer, Hash)> update_workspace_settings_with_http_info(update_workspace_settings_request)

```ruby
begin
  # Update workspace settings
  data, status_code, headers = api_instance.update_workspace_settings_with_http_info(update_workspace_settings_request)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetWorkspaceSettings200Response>
rescue Repull::ApiError => e
  puts "Error when calling CardVaultApi->update_workspace_settings_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **update_workspace_settings_request** | [**UpdateWorkspaceSettingsRequest**](UpdateWorkspaceSettingsRequest.md) |  |  |

### Return type

[**GetWorkspaceSettings200Response**](GetWorkspaceSettings200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json

