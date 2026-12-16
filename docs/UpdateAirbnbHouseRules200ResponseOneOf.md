# Repull::UpdateAirbnbHouseRules200ResponseOneOf

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **Integer** |  |  |
| **airbnb_listing_id** | **String** |  |  |
| **written** | **Array&lt;String&gt;** |  |  |
| **not_applied** | **Array&lt;String&gt;** | Fields you sent that Airbnb does not show after the write (read back). Normally &#x60;[]&#x60;. |  |
| **read_back** | **String** | Present only when the read-back failed; &#x60;data&#x60; then shows the stored copy. | [optional] |
| **data** | [**UpdateAirbnbHouseRules200ResponseOneOfData**](UpdateAirbnbHouseRules200ResponseOneOfData.md) |  |  |
| **content_review** | [**GetAirbnbCheckoutGuide200ResponseContentReview**](GetAirbnbCheckoutGuide200ResponseContentReview.md) |  | [optional] |
| **content_review_note** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbHouseRules200ResponseOneOf.new(
  listing_id: null,
  airbnb_listing_id: null,
  written: null,
  not_applied: null,
  read_back: null,
  data: null,
  content_review: null,
  content_review_note: null
)
```

