# Repull::AirbnbContentWriteResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **airbnb_listing_id** | **String** | The Airbnb-side listing id the write went to. | [optional] |
| **locale** | **String** | Descriptions only — the locale written. | [optional] |
| **written** | **Array&lt;String&gt;** | Fields that were applied — on the listing or, for a grouped listing, on its property (see &#x60;appliedTo&#x60;). |  |
| **blocked_fields** | **Array&lt;String&gt;** | Fields you sent that Airbnb refused to change. Not retryable — the content is managed on Airbnb. |  |
| **applied_to** | [**AirbnbContentWriteResponseAppliedTo**](AirbnbContentWriteResponseAppliedTo.md) |  | [optional] |
| **airbnb_property_id** | **String** | The Airbnb property the listing is grouped into, else &#x60;null&#x60;. | [optional] |
| **message** | **String** | Present only when &#x60;blockedFields&#x60; is non-empty: what was not applied. | [optional] |
| **fix** | **String** | Present only when &#x60;blockedFields&#x60; is non-empty: what to do about it. | [optional] |
| **result** | **Hash&lt;String, Object&gt;** | Airbnb&#39;s raw response. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbContentWriteResponse.new(
  listing_id: null,
  airbnb_listing_id: null,
  locale: null,
  written: null,
  blocked_fields: null,
  applied_to: null,
  airbnb_property_id: 900001,
  message: null,
  fix: null,
  result: null
)
```

