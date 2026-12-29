# Repull::GetExpediaListingConnectivity200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**GetExpediaListingConnectivity200ResponseData**](GetExpediaListingConnectivity200ResponseData.md) |  | [optional] |
| **expedia** | [**CreateExpediaAlteration201ResponseExpedia**](CreateExpediaAlteration201ResponseExpedia.md) |  | [optional] |
| **job_id** | **String** | The Partner Central job that answered. | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaListingConnectivity200Response.new(
  data: null,
  expedia: null,
  job_id: null,
  import_notice: null
)
```

