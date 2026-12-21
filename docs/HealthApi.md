# Repull::HealthApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**get_auth_health**](HealthApi.md#get_auth_health) | **GET** /v1/health/auth | API-key authentication path health |
| [**get_channel_health**](HealthApi.md#get_channel_health) | **GET** /v1/health/channels/{channel} | Per-channel connectivity health |
| [**get_channel_logins_health**](HealthApi.md#get_channel_logins_health) | **GET** /v1/health/channel-logins | Channel sign-in health |
| [**get_mcp_health**](HealthApi.md#get_mcp_health) | **GET** /v1/health/mcp | MCP server reachability |
| [**get_webhooks_health**](HealthApi.md#get_webhooks_health) | **GET** /v1/health/webhooks | Webhook delivery pipeline health |


## get_auth_health

> Hash&lt;String, Object&gt; get_auth_health

API-key authentication path health

Component-level probe. `GET /v1/health` reports the API as a whole; this reports one dependency so an incident can be localised without guessing.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::HealthApi.new

begin
  # API-key authentication path health
  result = api_instance.get_auth_health
  p result
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_auth_health: #{e}"
end
```

#### Using the get_auth_health_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(Hash&lt;String, Object&gt;, Integer, Hash)> get_auth_health_with_http_info

```ruby
begin
  # API-key authentication path health
  data, status_code, headers = api_instance.get_auth_health_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => Hash&lt;String, Object&gt;
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_auth_health_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

**Hash&lt;String, Object&gt;**

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_channel_health

> <GetChannelHealth200Response> get_channel_health(channel)

Per-channel connectivity health

Reports reachability and auth state for one channel (`airbnb`, `booking`, `vrbo`). Use it to tell \"the channel is down\" apart from \"this workspace's connection expired\". `200` when `status` is `ok`, `503` when `degraded` or `down` (the body's `status` and `message` say which and why). `unknown` (`200`) means the health numbers could not be read at that moment; `message` gives the reason.  **`vrbo`** reports the connector's own signals in a `vrbo` block: connected accounts, accounts VRBO signed out (their bookings, messages and calendar stop until reconnected — `down`), accounts whose inbox sync is late (`degraded`), and the calendar push queue backlog and its oldest wait (`degraded` past 3 hours). Its rate is calendar pushes VRBO refused over finished ones in the last 3 hours; failures inside Repull's own connector are reported apart as `vrbo.connector_errors` and do not count (`vrbo.window_hours`; `refresh_attempts_24h` / `refresh_rejections_24h` count that window for VRBO), judged only once at least 50 pushes finished and at least 5 failed — VRBO pushes run in bursts, so a day-long window would keep reporting a problem already fixed.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::HealthApi.new
channel = 'airbnb' # String | 

begin
  # Per-channel connectivity health
  result = api_instance.get_channel_health(channel)
  p result
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_channel_health: #{e}"
end
```

#### Using the get_channel_health_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<GetChannelHealth200Response>, Integer, Hash)> get_channel_health_with_http_info(channel)

```ruby
begin
  # Per-channel connectivity health
  data, status_code, headers = api_instance.get_channel_health_with_http_info(channel)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <GetChannelHealth200Response>
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_channel_health_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  |  |

### Return type

[**GetChannelHealth200Response**](GetChannelHealth200Response.md)

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_channel_logins_health

> Hash&lt;String, Object&gt; get_channel_logins_health

Channel sign-in health

Component-level probe for hosts signing in to Vrbo and Booking.com through Repull, from real sign-in attempts in the last 60 minutes. Returns 503 when a sign-in stopped on a screen the connector does not recognise, or when sign-ins failing on Repull's or the channel's side reach 3 accounts or 30% of attempts (with at least 3 attempts). Wrong passwords and wrong or expired codes never count. Counts only — no account data. No auth required.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::HealthApi.new

begin
  # Channel sign-in health
  result = api_instance.get_channel_logins_health
  p result
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_channel_logins_health: #{e}"
end
```

#### Using the get_channel_logins_health_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(Hash&lt;String, Object&gt;, Integer, Hash)> get_channel_logins_health_with_http_info

```ruby
begin
  # Channel sign-in health
  data, status_code, headers = api_instance.get_channel_logins_health_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => Hash&lt;String, Object&gt;
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_channel_logins_health_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

**Hash&lt;String, Object&gt;**

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_mcp_health

> Hash&lt;String, Object&gt; get_mcp_health

MCP server reachability

Component-level probe. `GET /v1/health` reports the API as a whole; this reports one dependency so an incident can be localised without guessing.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::HealthApi.new

begin
  # MCP server reachability
  result = api_instance.get_mcp_health
  p result
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_mcp_health: #{e}"
end
```

#### Using the get_mcp_health_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(Hash&lt;String, Object&gt;, Integer, Hash)> get_mcp_health_with_http_info

```ruby
begin
  # MCP server reachability
  data, status_code, headers = api_instance.get_mcp_health_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => Hash&lt;String, Object&gt;
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_mcp_health_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

**Hash&lt;String, Object&gt;**

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## get_webhooks_health

> Hash&lt;String, Object&gt; get_webhooks_health

Webhook delivery pipeline health

Component-level probe. `GET /v1/health` reports the API as a whole; this reports one dependency so an incident can be localised without guessing.

### Examples

```ruby
require 'time'
require 'repull'

api_instance = Repull::HealthApi.new

begin
  # Webhook delivery pipeline health
  result = api_instance.get_webhooks_health
  p result
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_webhooks_health: #{e}"
end
```

#### Using the get_webhooks_health_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(Hash&lt;String, Object&gt;, Integer, Hash)> get_webhooks_health_with_http_info

```ruby
begin
  # Webhook delivery pipeline health
  data, status_code, headers = api_instance.get_webhooks_health_with_http_info
  p status_code # => 2xx
  p headers # => { ... }
  p data # => Hash&lt;String, Object&gt;
rescue Repull::ApiError => e
  puts "Error when calling HealthApi->get_webhooks_health_with_http_info: #{e}"
end
```

### Parameters

This endpoint does not need any parameter.

### Return type

**Hash&lt;String, Object&gt;**

### Authorization

No authorization required

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json

