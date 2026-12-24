# Repull::GetBookingListingQuality200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **score** | **Float** | Booking.com&#39;s page score (content score): how complete the property page is. | [optional] |
| **out_of** | **Float** |  | [optional] |
| **area_average_score** | **Float** | The average page score of properties in the area. | [optional] |
| **next_steps** | [**Array&lt;GetBookingListingQuality200ResponseDataNextStepsInner&gt;**](GetBookingListingQuality200ResponseDataNextStepsInner.md) | The page-score steps not done yet, then Booking.com&#39;s opportunities in its priority order. | [optional] |
| **subscores** | [**Array&lt;GetBookingListingQuality200ResponseDataSubscoresInner&gt;**](GetBookingListingQuality200ResponseDataSubscoresInner.md) | Each Booking.com score as a percentage. A score Booking.com has not given the property is left out. | [optional] |
| **scores** | [**GetBookingListingQuality200ResponseDataScores**](GetBookingListingQuality200ResponseDataScores.md) |  | [optional] |
| **opportunities** | [**Array&lt;GetBookingListingQuality200ResponseDataOpportunitiesInner&gt;**](GetBookingListingQuality200ResponseDataOpportunitiesInner.md) | Booking.com&#39;s opportunities in full, in its order. Null when only the scores could be read. | [optional] |
| **unavailable** | [**Array&lt;GetBookingListingQuality200ResponseDataUnavailableInner&gt;**](GetBookingListingQuality200ResponseDataUnavailableInner.md) | Present only when one of the two reads failed while the other answered: the failed part with Booking.com&#39;s reason. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingQuality200ResponseData.new(
  score: 35,
  out_of: 100,
  area_average_score: 96,
  next_steps: null,
  subscores: null,
  scores: null,
  opportunities: null,
  unavailable: null
)
```

