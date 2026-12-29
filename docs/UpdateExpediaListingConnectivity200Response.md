# Repull::UpdateExpediaListingConnectivity200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**UpdateExpediaListingConnectivity200ResponseData**](UpdateExpediaListingConnectivity200ResponseData.md) |  | [optional] |
| **expedia** | [**CreateExpediaAlteration201ResponseExpedia**](CreateExpediaAlteration201ResponseExpedia.md) |  | [optional] |
| **job_id** | **String** | The Partner Central job that answered. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingConnectivity200Response.new(
  data: null,
  expedia: null,
  job_id: null
)
```

