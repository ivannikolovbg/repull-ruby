# Repull::GetAirbnbCheckoutGuide200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **content_review** | [**GetAirbnbCheckoutGuide200ResponseContentReview**](GetAirbnbCheckoutGuide200ResponseContentReview.md) |  | [optional] |
| **data** | [**Array&lt;GetAirbnbCheckoutGuide200ResponseDataInner&gt;**](GetAirbnbCheckoutGuide200ResponseDataInner.md) |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbCheckoutGuide200Response.new(
  content_review: null,
  data: null,
  data_freshness: null
)
```

