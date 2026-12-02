# Repull::ExpediaJob

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **job_id** | **String** |  |  |
| **op** | **String** | What the job does, e.g. &#x60;create_property&#x60;, &#x60;update_content&#x60;, &#x60;save_room_type&#x60;, &#x60;add_photos&#x60;, &#x60;get_property&#x60;. | [optional] |
| **status** | **String** |  |  |
| **result** | **Hash&lt;String, Object&gt;** | On success. &#x60;create_property&#x60;: &#x60;{ propertyId, roomTypes:[{roomTypeId, roomTypeKey, units}], published }&#x60;. &#x60;save_room_type&#x60;: &#x60;{ roomTypeId, roomTypeKey }&#x60;. | [optional] |
| **error** | **String** | On failure: what Partner Central refused or why the job stopped. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaJob.new(
  job_id: null,
  op: null,
  status: null,
  result: null,
  error: null
)
```

