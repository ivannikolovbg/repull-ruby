# Repull::StartConnectionImport202ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **connection** | **String** | The connection handle, e.g. &#x60;airbnb:1234567&#x60; or &#x60;hostaway:27434&#x60;. |  |
| **scope** | **String** |  |  |
| **status** | **String** | &#x60;queued&#x60;: the import was started or resumed (&#x60;202&#x60;). Booking.com Extranet, Vrbo and Expedia only (&#x60;200&#x60;): &#x60;running&#x60; when an import is already running and progressing, &#x60;up_to_date&#x60; when the latest import finished in full. |  |
| **queued_at** | **Time** | When the import was queued (&#x60;running&#x60;: when the running import started). &#x60;null&#x60; for &#x60;up_to_date&#x60;. |  |
| **import_id** | **String** | The import&#39;s id on &#x60;GET /v1/connections/{id}/imports&#x60; and in the &#x60;account.import.*&#x60; webhooks. |  |
| **replaced_import_id** | **String** | Airbnb and PMS &#x60;full&#x60;: an earlier import of this account that no worker had picked up, closed as &#x60;failed&#x60; (&#x60;did_not_start&#x60;) and replaced by this one (PMS &#x60;listings&#x60; too). Booking.com Extranet and Vrbo: the earlier import that stopped (partial, failed or stalled) and that this one takes over from. |  |

## Example

```ruby
require 'repull'

instance = Repull::StartConnectionImport202ResponseData.new(
  connection: null,
  scope: null,
  status: null,
  queued_at: null,
  import_id: null,
  replaced_import_id: null
)
```

