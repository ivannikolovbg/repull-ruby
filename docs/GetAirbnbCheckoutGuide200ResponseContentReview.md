# Repull::GetAirbnbCheckoutGuide200ResponseContentReview

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **field_type** | **String** | &#x60;requests_during_stay&#x60; (the house rules text) or &#x60;requests_before_checkout&#x60; (the checkout additional requests). Airbnb may add fields: handle unknown values. | [optional] |
| **review_status** | **String** | &#x60;clear&#x60; — nothing found. &#x60;issues_found&#x60; — Airbnb found content it does not allow; it goes back to &#x60;clear&#x60; once the text is fixed. &#x60;issues_confirmed&#x60; — Airbnb confirmed the issue; it may lead to enforcement on the listing (the host can appeal in Airbnb). Handle unknown values. | [optional] |
| **issue_count** | **Integer** |  | [optional] |
| **issues** | [**Array&lt;GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInner&gt;**](GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInner.md) |  | [optional] |
| **status_changed_at** | **Time** |  | [optional] |
| **details** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbCheckoutGuide200ResponseContentReview.new(
  field_type: requests_during_stay,
  review_status: issues_confirmed,
  issue_count: null,
  issues: null,
  status_changed_at: null,
  details: GET /v1/channels/airbnb/listings/6250/content-reviews
)
```

