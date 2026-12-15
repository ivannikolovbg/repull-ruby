# Repull::ListingContentReviewStatusChangedPayloadIssuesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **issue_type** | **String** | &#x60;onerous_task&#x60;, &#x60;fees&#x60;, &#x60;fines&#x60;, &#x60;local_fines&#x60;, &#x60;personal_information&#x60;, &#x60;third_party_platform&#x60;, &#x60;contracts&#x60;, &#x60;security_deposit&#x60;, &#x60;contradiction&#x60;, or a newer type. |  |
| **annotations** | [**Array&lt;ListingContentReviewStatusChangedPayloadIssuesInnerAnnotationsInner&gt;**](ListingContentReviewStatusChangedPayloadIssuesInnerAnnotationsInner.md) |  |  |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentReviewStatusChangedPayloadIssuesInner.new(
  issue_type: fees,
  annotations: null
)
```

