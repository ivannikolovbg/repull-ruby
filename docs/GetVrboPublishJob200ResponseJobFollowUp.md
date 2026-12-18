# Repull::GetVrboPublishJob200ResponseJobFollowUp

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **job_id** | **String** |  | [optional] |
| **sections** | **Array&lt;String&gt;** |  | [optional] |
| **error** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetVrboPublishJob200ResponseJobFollowUp.new(
  job_id: vrbo_push_33_1797553937593,
  sections: [&quot;amenities&quot;,&quot;additional-info&quot;,&quot;rooms&quot;,&quot;story&quot;],
  error: null
)
```

