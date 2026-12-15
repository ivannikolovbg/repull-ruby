# Repull::GetAirbnbContentReviews200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **airbnb_listing_id** | **String** |  |  |
| **read_from** | **String** |  |  |
| **fields** | [**Array&lt;GetAirbnbContentReviews200ResponseDataFieldsInner&gt;**](GetAirbnbContentReviews200ResponseDataFieldsInner.md) | One entry per field Airbnb has reviewed. A field Airbnb has not reviewed yet is not listed. |  |
| **summary** | [**GetAirbnbContentReviews200ResponseDataSummary**](GetAirbnbContentReviews200ResponseDataSummary.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbContentReviews200ResponseData.new(
  listing_id: 6250,
  airbnb_listing_id: 1287102331028457223,
  read_from: null,
  fields: null,
  summary: null
)
```

