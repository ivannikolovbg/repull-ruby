# Repull::GetExpediaListingAmenities202Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** |  | [optional] |
| **job_id** | **String** |  | [optional] |
| **poll** | **String** |  | [optional] |
| **expedia** | [**CreateExpediaAlteration201ResponseExpedia**](CreateExpediaAlteration201ResponseExpedia.md) |  | [optional] |
| **message** | **String** |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaListingAmenities202Response.new(
  status: null,
  job_id: null,
  poll: null,
  expedia: null,
  message: null,
  import_notice: null
)
```

