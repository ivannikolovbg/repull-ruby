# Repull::UploadAirbnbListingContract202ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **upload_id** | **String** | Names this upload on &#x60;listing.contract.status_changed&#x60; and in &#x60;pendingUploads&#x60;. |  |
| **state** | **String** |  |  |
| **locale** | **String** |  |  |
| **original_file_name** | **String** | The name guests see: &#x60;fileName&#x60;, else the last part of the URL. Always ends in &#x60;.pdf&#x60;. |  |
| **replaces_active_file** | **Boolean** | The language already had an active file. It stays live until the new one passes the check, then is replaced. |  |
| **reasons_applied** | **Boolean** | The &#x60;reasons&#x60; sent were set on the contract. |  |
| **airbnb_status** | **String** | Airbnb&#39;s status of the new file right after the upload. |  |
| **next_step** | **String** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::UploadAirbnbListingContract202ResponseData.new(
  upload_id: ctu_6f1c2a9d4b7e8a0c3d5f1e2b,
  state: null,
  locale: en,
  original_file_name: agreement.pdf,
  replaces_active_file: null,
  reasons_applied: null,
  airbnb_status: pending,
  next_step: null
)
```

