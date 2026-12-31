# Repull::WorkspacesApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**create_sandbox**](WorkspacesApi.md#create_sandbox) | **POST** /v1/sandbox | Open a demo sandbox |
| [**deactivate_workspace**](WorkspacesApi.md#deactivate_workspace) | **POST** /v1/workspaces/{workspaceId}/deactivate | Deactivate a workspace |
| [**get_sandbox**](WorkspacesApi.md#get_sandbox) | **GET** /v1/sandbox | Get the demo sandbox |
| [**list_workspaces**](WorkspacesApi.md#list_workspaces) | **GET** /v1/workspaces | List workspaces |
| [**reactivate_workspace**](WorkspacesApi.md#reactivate_workspace) | **POST** /v1/workspaces/{workspaceId}/reactivate | Reactivate a workspace |


## create_sandbox

> <CreateSandbox200Response> create_sandbox

Open a demo sandbox

Opens a demo sandbox for this workspace, so you (or your coding agent) can build before connecting a real account: three listings with a year of calendar, about 190 reservations with guests, conversations and messages, reviews, inquiries and payouts, all made up. Returns the existing sandbox when there is one (200), so calling it again is safe; a new one is 201. Read it with your own API key plus `X-Workspace-Id: <workspaceId>`. It is read-only: every write is refused with `403 sandbox_read_only`, which names the real connect step, and every response from it carries `isDemo: true` and the `X-Repull-Demo: true` header. A sandbox is not a sub-workspace: it is not on your plan and its listings are never billed.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::WorkspacesApi.new

begin
  # Open a demo sandbox
  result = api_instance.create_sandbox
  p result
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->create_sandbox: #{e}"
end
```

#### Using the create_sandbox_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<CreateSandbox200Response>, Integer, Hash)> create_sandbox_with_http_info

```ruby
begin
  # Open a demo sandbox
  data, status_code, headers = api_instance.create_sandbox_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <CreateSandbox200Response>
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->create_sandbox_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**CreateSandbox200Response**](CreateSandbox200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## deactivate_workspace

> <DeactivateWorkspace200Response> deactivate_workspace(workspace_id)

Deactivate a workspace

Offboard one of your customers. Disconnects every account still connected in the sub-workspace (Airbnb hosts, Booking.com properties, Booking.com Extranet logins, Vrbo sign-ins, Expedia logins, PMSs), deactivates its listings so they stop counting toward your plan, and marks the workspace inactive. Nothing is deleted: its listings, reservations and conversations are kept, and it stays in `GET /v1/workspaces` with `active: false` and `deactivatedAt`. Nothing else is changed on the channels themselves, except that each Airbnb listing is released on Airbnb, as `DELETE /v1/connect/airbnb` does: Airbnb stops syncing it with Repull, and the listing stays live there. Calling it again is safe. Undo it with `POST /v1/workspaces/{workspaceId}/reactivate`. Workspace names don't have to be unique; the `workspaceId` (or your own `externalRef`) identifies a workspace.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::WorkspacesApi.new
workspace_id = 'workspace_id_example' # String | A `workspaceId` from `GET /v1/workspaces`.

begin
  # Deactivate a workspace
  result = api_instance.deactivate_workspace(workspace_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->deactivate_workspace: #{e}"
end
```

#### Using the deactivate_workspace_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<DeactivateWorkspace200Response>, Integer, Hash)> deactivate_workspace_with_http_info(workspace_id)

```ruby
begin
  # Deactivate a workspace
  data, status_code, headers = api_instance.deactivate_workspace_with_http_info(workspace_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <DeactivateWorkspace200Response>
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->deactivate_workspace_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **workspace_id** | **String** | A &#x60;workspaceId&#x60; from &#x60;GET /v1/workspaces&#x60;. |  |

### Return type

[**DeactivateWorkspace200Response**](DeactivateWorkspace200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_sandbox

> <GetSandbox200Response> get_sandbox

Get the demo sandbox

The demo sandbox this workspace opened with `POST /v1/sandbox`, or `404` when it has none. Call it on your own workspace (no `X-Workspace-Id`).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::WorkspacesApi.new

begin
  # Get the demo sandbox
  result = api_instance.get_sandbox
  p result
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->get_sandbox: #{e}"
end
```

#### Using the get_sandbox_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetSandbox200Response>, Integer, Hash)> get_sandbox_with_http_info

```ruby
begin
  # Get the demo sandbox
  data, status_code, headers = api_instance.get_sandbox_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetSandbox200Response>
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->get_sandbox_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

[**GetSandbox200Response**](GetSandbox200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## list_workspaces

> <ListWorkspaces200Response> list_workspaces(opts)

List workspaces

Every sub-workspace your workspace has opened, newest first: one per customer of yours, created by `POST /v1/connect` with `workspace` (or by Repull Migrate). Read or write a workspace's data by sending its `workspaceId` as `X-Workspace-Id`. Its webhook events arrive on your own webhook endpoints, tagged with `workspaceId`. Page with `pagination.nextCursor`.  **Deactivated workspaces are hidden by default** (changed 2026-12-15; before then every workspace was listed). Pass `?active=false` to list only deactivated workspaces, or `?active=all` to list both. A lookup by `externalRef` without `active` still finds a deactivated workspace. The filter applies before paging, so `pagination.total` and `nextCursor` count only the workspaces that match.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::WorkspacesApi.new
opts = {
  limit: 56, # Integer | 
  cursor: 'cursor_example', # String | `pagination.nextCursor` from the previous page.
  external_ref: 'external_ref_example', # String | Only the workspace you tagged with this `externalRef` (your own id for the customer). Without `active`, this finds the workspace even when it is deactivated; pass `active` to filter the lookup too.
  active: 'true' # String | `true` lists active workspaces only, `false` only deactivated ones, `all` both. Left out, it works as `true`, except with `externalRef`, which then finds the workspace whether it is active or not. The default changed on 2026-12-15: before then deactivated workspaces were always listed. Any other value returns 422 `invalid_params` with `field: active`.
}

begin
  # List workspaces
  result = api_instance.list_workspaces(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->list_workspaces: #{e}"
end
```

#### Using the list_workspaces_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListWorkspaces200Response>, Integer, Hash)> list_workspaces_with_http_info(opts)

```ruby
begin
  # List workspaces
  data, status_code, headers = api_instance.list_workspaces_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListWorkspaces200Response>
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->list_workspaces_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **limit** | **Integer** |  | [optional][default to 25] |
| **cursor** | **String** | &#x60;pagination.nextCursor&#x60; from the previous page. | [optional] |
| **external_ref** | **String** | Only the workspace you tagged with this &#x60;externalRef&#x60; (your own id for the customer). Without &#x60;active&#x60;, this finds the workspace even when it is deactivated; pass &#x60;active&#x60; to filter the lookup too. | [optional] |
| **active** | **String** | &#x60;true&#x60; lists active workspaces only, &#x60;false&#x60; only deactivated ones, &#x60;all&#x60; both. Left out, it works as &#x60;true&#x60;, except with &#x60;externalRef&#x60;, which then finds the workspace whether it is active or not. The default changed on 2026-12-15: before then deactivated workspaces were always listed. Any other value returns 422 &#x60;invalid_params&#x60; with &#x60;field: active&#x60;. | [optional] |

### Return type

[**ListWorkspaces200Response**](ListWorkspaces200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## reactivate_workspace

> <ReactivateWorkspace200Response> reactivate_workspace(workspace_id)

Reactivate a workspace

Undo `POST /v1/workspaces/{workspaceId}/deactivate`. The workspace is active again and the listings the deactivation switched off are switched back on; listings that were already inactive before it stay inactive. Reactivated listings count toward your plan again, so a reactivation that would exceed your plan's listing cap is refused with `402 listings_limit_exceeded` and nothing changes. Accounts stay disconnected: have your customer reconnect each one through Connect (`POST /v1/connect` with `X-Workspace-Id` set to this workspace). Calling it on an active workspace changes nothing.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::WorkspacesApi.new
workspace_id = 'workspace_id_example' # String | A `workspaceId` from `GET /v1/workspaces`.

begin
  # Reactivate a workspace
  result = api_instance.reactivate_workspace(workspace_id)
  p result
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->reactivate_workspace: #{e}"
end
```

#### Using the reactivate_workspace_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ReactivateWorkspace200Response>, Integer, Hash)> reactivate_workspace_with_http_info(workspace_id)

```ruby
begin
  # Reactivate a workspace
  data, status_code, headers = api_instance.reactivate_workspace_with_http_info(workspace_id)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ReactivateWorkspace200Response>
rescue Repull::ApiError => e
  puts "Error when calling WorkspacesApi->reactivate_workspace_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **workspace_id** | **String** | A &#x60;workspaceId&#x60; from &#x60;GET /v1/workspaces&#x60;. |  |

### Return type

[**ReactivateWorkspace200Response**](ReactivateWorkspace200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json

