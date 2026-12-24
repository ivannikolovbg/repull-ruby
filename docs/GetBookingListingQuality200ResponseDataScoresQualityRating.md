# Repull::GetBookingListingQuality200ResponseDataScoresQualityRating

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **score** | **Float** |  | [optional] |
| **max_score** | **Float** |  | [optional] |
| **eligible** | **Boolean** |  | [optional] |
| **improvements** | [**Array&lt;GetBookingListingQuality200ResponseDataScoresContentScoreImprovementsInner&gt;**](GetBookingListingQuality200ResponseDataScoresContentScoreImprovementsInner.md) |  | [optional] |
| **eligibility_criteria** | [**Array&lt;GetBookingListingQuality200ResponseDataScoresContentScoreImprovementsInner&gt;**](GetBookingListingQuality200ResponseDataScoresContentScoreImprovementsInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingQuality200ResponseDataScoresQualityRating.new(
  score: null,
  max_score: null,
  eligible: null,
  improvements: null,
  eligibility_criteria: null
)
```

