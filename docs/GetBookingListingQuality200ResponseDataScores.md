# Repull::GetBookingListingQuality200ResponseDataScores

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **content_score** | [**GetBookingListingQuality200ResponseDataScoresContentScore**](GetBookingListingQuality200ResponseDataScoresContentScore.md) |  | [optional] |
| **quality_rating** | [**GetBookingListingQuality200ResponseDataScoresQualityRating**](GetBookingListingQuality200ResponseDataScoresQualityRating.md) |  | [optional] |
| **review_score** | [**GetBookingListingQuality200ResponseDataScoresReviewScore**](GetBookingListingQuality200ResponseDataScoresReviewScore.md) |  | [optional] |
| **work_friendly_score** | [**GetBookingListingQuality200ResponseDataScoresWorkFriendlyScore**](GetBookingListingQuality200ResponseDataScoresWorkFriendlyScore.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingQuality200ResponseDataScores.new(
  content_score: null,
  quality_rating: null,
  review_score: null,
  work_friendly_score: null
)
```

