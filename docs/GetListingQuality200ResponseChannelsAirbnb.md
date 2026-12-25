# Repull::GetListingQuality200ResponseChannelsAirbnb

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** | &#x60;ok&#x60;: the rest of the entry is the channel&#39;s answer. &#x60;pending&#x60;: the channel&#39;s read is still running (&#x60;jobId&#x60;, &#x60;poll&#x60;). &#x60;unavailable&#x60;: the channel could not be read; &#x60;error&#x60; says why. |  |
| **data** | **Object** | Shape depends on &#x60;type&#x60;, as on the Airbnb route. | [optional] |
| **host** | [**GetAirbnbListingQuality200ResponseHost**](GetAirbnbListingQuality200ResponseHost.md) |  | [optional] |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  | [optional] |
| **http_status** | **Integer** | &#x60;unavailable&#x60; only: the status the channel&#39;s own route answered with. | [optional] |
| **error** | [**GetListingQuality200ResponseChannelsAirbnbError**](GetListingQuality200ResponseChannelsAirbnbError.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingQuality200ResponseChannelsAirbnb.new(
  status: null,
  data: null,
  host: null,
  data_freshness: null,
  http_status: 422,
  error: null
)
```

