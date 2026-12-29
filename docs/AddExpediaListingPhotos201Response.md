# Repull::AddExpediaListingPhotos201Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**AddExpediaListingPhotos201ResponseData**](AddExpediaListingPhotos201ResponseData.md) |  | [optional] |
| **expedia** | [**CreateExpediaAlteration201ResponseExpedia**](CreateExpediaAlteration201ResponseExpedia.md) |  | [optional] |
| **job_id** | **String** | The Partner Central job that answered. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AddExpediaListingPhotos201Response.new(
  data: null,
  expedia: null,
  job_id: null
)
```

