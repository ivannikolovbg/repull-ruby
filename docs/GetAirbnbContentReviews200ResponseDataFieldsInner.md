# Repull::GetAirbnbContentReviews200ResponseDataFieldsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **field_type** | **String** | &#x60;requests_during_stay&#x60; (the house rules text) or &#x60;requests_before_checkout&#x60; (the checkout additional requests). Airbnb may add fields: handle unknown values. |  |
| **repull_field** | [**GetAirbnbContentReviews200ResponseDataFieldsInnerRepullField**](GetAirbnbContentReviews200ResponseDataFieldsInnerRepullField.md) |  |  |
| **review_status** | **String** | &#x60;clear&#x60; — nothing found. &#x60;issues_found&#x60; — Airbnb found content it does not allow; it goes back to &#x60;clear&#x60; once the text is fixed. &#x60;issues_confirmed&#x60; — Airbnb confirmed the issue; it may lead to enforcement on the listing (the host can appeal in Airbnb). Handle unknown values. |  |
| **previous_review_status** | **String** | The status before the last change, when known. |  |
| **issues** | [**Array&lt;GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInner&gt;**](GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInner.md) |  |  |
| **status_changed_at** | **Time** | When Repull saw the review change. |  |
| **checked_at** | **Time** | When Repull last read or was told about this review. |  |
| **source** | **String** | What told Repull about the current review. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbContentReviews200ResponseDataFieldsInner.new(
  field_type: requests_during_stay,
  repull_field: null,
  review_status: issues_confirmed,
  previous_review_status: null,
  issues: null,
  status_changed_at: null,
  checked_at: null,
  source: null
)
```

