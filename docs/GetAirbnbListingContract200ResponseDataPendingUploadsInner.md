# Repull::GetAirbnbListingContract200ResponseDataPendingUploadsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **upload_id** | **String** |  |  |
| **locale** | **String** |  |  |
| **state** | **String** |  |  |
| **original_file_name** | **String** |  |  |
| **replaces_active_file** | **Boolean** |  |  |
| **started_at** | **Time** |  |  |
| **next_check_at** | **Time** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingContract200ResponseDataPendingUploadsInner.new(
  upload_id: ctu_6f1c2a9d4b7e8a0c3d5f1e2b,
  locale: fr,
  state: null,
  original_file_name: null,
  replaces_active_file: null,
  started_at: null,
  next_check_at: null
)
```

