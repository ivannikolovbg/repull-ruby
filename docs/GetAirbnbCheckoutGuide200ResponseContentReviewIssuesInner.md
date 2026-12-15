# Repull::GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **issue_type** | **String** | &#x60;onerous_task&#x60;, &#x60;fees&#x60;, &#x60;fines&#x60;, &#x60;local_fines&#x60;, &#x60;personal_information&#x60;, &#x60;third_party_platform&#x60;, &#x60;contracts&#x60;, &#x60;security_deposit&#x60;, &#x60;contradiction&#x60;. Airbnb adds types over time: show unknown ones with their flagged text and the generic &#x60;guidance&#x60;. |  |
| **annotations** | [**Array&lt;GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInnerAnnotationsInner&gt;**](GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInnerAnnotationsInner.md) |  |  |
| **guidance** | [**GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInnerGuidance**](GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInnerGuidance.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInner.new(
  issue_type: fees,
  annotations: null,
  guidance: null
)
```

