# Repull::GetBookingListingQuality200ResponseDataNextStepsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Booking.com&#39;s id for the step (&#x60;metricId&#x60;) or the opportunity (&#x60;opportunityId&#x60;). | [optional] |
| **source** | **String** |  | [optional] |
| **title** | **String** |  | [optional] |
| **description** | **String** |  | [optional] |
| **points** | **Float** | Always null: Booking.com does not say how many points a step is worth. | [optional] |
| **attention** | **String** | Always null on Booking.com. | [optional] |
| **link** | **String** | Booking.com&#39;s page for the opportunity, when it has one. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingQuality200ResponseDataNextStepsInner.new(
  id: null,
  source: null,
  title: null,
  description: null,
  points: null,
  attention: null,
  link: null
)
```

