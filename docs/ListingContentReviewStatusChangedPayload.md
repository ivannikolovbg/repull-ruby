# Repull::ListingContentReviewStatusChangedPayload

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **object** | [**ListingWebhookObject**](ListingWebhookObject.md) |  |  |
| **field_type** | **String** | &#x60;requests_during_stay&#x60; (house rules) or &#x60;requests_before_checkout&#x60; (checkout additional requests). Handle unknown values. |  |
| **review_status** | **String** | &#x60;clear&#x60;, &#x60;issues_found&#x60; or &#x60;issues_confirmed&#x60;. Handle unknown values. |  |
| **previous_review_status** | **String** | The status before this change; &#x60;null&#x60; the first time Repull sees the field. |  |
| **issues** | [**Array&lt;ListingContentReviewStatusChangedPayloadIssuesInner&gt;**](ListingContentReviewStatusChangedPayloadIssuesInner.md) | Empty when &#x60;reviewStatus&#x60; is &#x60;clear&#x60;. |  |
| **detected_by** | **String** | &#x60;airbnb_webhook&#x60;: Airbnb notified a confirmed or resolved issue. &#x60;sync&#x60;: Repull&#39;s listing sync found the change (the only way &#x60;issues_found&#x60; is seen, Airbnb does not notify it). &#x60;live_read&#x60;: found by &#x60;GET …/content-reviews?source&#x3D;live&#x60;. |  |
| **status_changed_at** | **Time** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentReviewStatusChangedPayload.new(
  object: null,
  field_type: requests_during_stay,
  review_status: issues_confirmed,
  previous_review_status: issues_found,
  issues: null,
  detected_by: null,
  status_changed_at: null
)
```

