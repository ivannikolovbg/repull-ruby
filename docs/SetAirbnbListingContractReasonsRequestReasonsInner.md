# Repull::SetAirbnbListingContractReasonsRequestReasonsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** | &#x60;required_by_law_or_hoa&#x60; — a law, the HOA or the building requires it. &#x60;optional_amenities&#x60; — for amenities guests may choose (a boat, a hot tub). &#x60;monthly_stays&#x60; — for stays of a month or more. &#x60;luxe&#x60; — Airbnb Luxe listings. &#x60;other&#x60; — only in Australia, Brazil and Germany. &#x60;availableReasonTypes&#x60; on &#x60;GET …/contracts&#x60; lists the ones this listing can use. |  |
| **details** | **String** | Why, in a sentence. Shown to Airbnb, not to guests. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SetAirbnbListingContractReasonsRequestReasonsInner.new(
  type: required_by_law_or_hoa,
  details: The HOA requires a signed rental agreement.
)
```

