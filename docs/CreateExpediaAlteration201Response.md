# Repull::CreateExpediaAlteration201Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | **Hash&lt;String, Object&gt;** |  | [optional] |
| **expedia** | [**CreateExpediaAlteration201ResponseExpedia**](CreateExpediaAlteration201ResponseExpedia.md) |  | [optional] |
| **job_id** | **String** | The Partner Central job that answered. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::CreateExpediaAlteration201Response.new(
  data: null,
  expedia: null,
  job_id: null
)
```

