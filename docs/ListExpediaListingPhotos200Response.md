# Repull::ListExpediaListingPhotos200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**ListExpediaListingPhotos200ResponseData**](ListExpediaListingPhotos200ResponseData.md) |  | [optional] |
| **expedia** | [**CreateExpediaAlteration201ResponseExpedia**](CreateExpediaAlteration201ResponseExpedia.md) |  | [optional] |
| **job_id** | **String** | The Partner Central job that answered. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListExpediaListingPhotos200Response.new(
  data: null,
  expedia: null,
  job_id: null
)
```

