# Repull::GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInnerAnnotationsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **start_index** | **Integer** | First flagged character (0-based). |  |
| **end_index** | **Integer** | Last flagged character — **inclusive** (&#x60;text.slice(startIndex, endIndex + 1)&#x60;). |  |
| **substring** | **String** | The flagged text, as Airbnb quoted it. Prefer it over the indices to highlight. |  |
| **located_in_stored_text** | **Boolean** | True when Repull&#39;s stored copy of the field has &#x60;substring&#x60; at these indices. False when the stored copy is older or differs: highlight by searching for &#x60;substring&#x60;. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInnerAnnotationsInner.new(
  start_index: 26,
  end_index: 44,
  substring: $5 fee for cleaning,
  located_in_stored_text: null
)
```

