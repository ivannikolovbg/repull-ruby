# Repull::GetListingQuality200ResponseChannelsExpedia

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** | &#x60;ok&#x60;: the rest of the entry is the channel&#39;s answer. &#x60;pending&#x60;: the channel&#39;s read is still running (&#x60;jobId&#x60;, &#x60;poll&#x60;). &#x60;unavailable&#x60;: the channel could not be read; &#x60;error&#x60; says why. |  |
| **data** | [**GetListingQuality200ResponseChannelsExpediaData**](GetListingQuality200ResponseChannelsExpediaData.md) |  | [optional] |
| **expedia** | **Hash&lt;String, Object&gt;** |  | [optional] |
| **job_id** | **String** |  | [optional] |
| **poll** | **String** | &#x60;pending&#x60; only: where to read the outcome. | [optional] |
| **http_status** | **Integer** | &#x60;unavailable&#x60; only: the status the channel&#39;s own route answered with. | [optional] |
| **error** | [**GetListingQuality200ResponseChannelsAirbnbError**](GetListingQuality200ResponseChannelsAirbnbError.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingQuality200ResponseChannelsExpedia.new(
  status: null,
  data: null,
  expedia: null,
  job_id: null,
  poll: null,
  http_status: 422,
  error: null
)
```

