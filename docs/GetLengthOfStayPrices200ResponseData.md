# Repull::GetLengthOfStayPrices200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **source** | **String** | Always &#x60;repull_copy&#x60;: what Repull sent, not what the channel holds. | [optional] |
| **note** | **String** |  | [optional] |
| **last_sent_at** | **Time** | When the newest send went out; &#x60;null&#x60; when nothing was sent. | [optional] |
| **sends** | [**Array&lt;GetLengthOfStayPrices200ResponseDataSendsInner&gt;**](GetLengthOfStayPrices200ResponseDataSendsInner.md) | Newest first, up to 20. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetLengthOfStayPrices200ResponseData.new(
  listing_id: null,
  source: null,
  note: null,
  last_sent_at: null,
  sends: null
)
```

