# Repull::GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInnerGuidance

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **message** | **String** |  |  |
| **endpoint** | **String** | The Repull endpoint where this belongs instead, or &#x60;null&#x60; when the fix is to change the text. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbCheckoutGuide200ResponseContentReviewIssuesInnerGuidance.new(
  message: Fees belong in the listing&#39;s fees, not in the text. Remove the fee from the text and add it as a fee.,
  endpoint: PUT /v1/channels/airbnb/listings/6250/fees
)
```

