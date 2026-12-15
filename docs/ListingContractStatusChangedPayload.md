# Repull::ListingContractStatusChangedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **object** | [**ListingWebhookObject**](ListingWebhookObject.md) |  |  |
| **locale** | **String** | The language of the file. |  |
| **status** | **String** | &#x60;active&#x60;: guests see the file. &#x60;failed&#x60;: Airbnb did not approve it — upload a corrected file. &#x60;check_timed_out&#x60;: Airbnb had not finished 48 minutes after the upload; read &#x60;GET …/contracts&#x60; later. &#x60;deleted&#x60;: the language was removed. |  |
| **previous_status** | **String** | &#x60;in_review&#x60; for an upload; the file&#39;s status before a delete. |  |
| **upload_id** | **String** | The &#x60;uploadId&#x60; the upload answered with; &#x60;null&#x60; on &#x60;deleted&#x60;. |  |
| **original_file_name** | **String** |  |  |
| **serving_uri** | **String** | Where guests download the file (on &#x60;active&#x60;). |  |
| **replaced_active_file** | **Boolean** | On &#x60;active&#x60;: the new file replaced the language&#39;s previous file. |  |
| **contract_deleted** | **Boolean** | On &#x60;deleted&#x60;: this was the last file, so the listing has no contract any more. |  |
| **reason** | **String** | Why, on &#x60;failed&#x60; and &#x60;check_timed_out&#x60;. |  |
| **status_changed_at** | **Time** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ListingContractStatusChangedPayload.new(
  object: null,
  locale: en,
  status: null,
  previous_status: in_review,
  upload_id: ctu_6f1c2a9d4b7e8a0c3d5f1e2b,
  original_file_name: agreement.pdf,
  serving_uri: null,
  replaced_active_file: null,
  contract_deleted: null,
  reason: null,
  status_changed_at: null
)
```

