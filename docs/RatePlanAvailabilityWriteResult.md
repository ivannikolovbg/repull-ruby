# Repull::RatePlanAvailabilityWriteResult

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  | [optional] |
| **channel** | **String** |  | [optional] |
| **hotel_id** | **String** |  | [optional] |
| **room_id** | **String** |  | [optional] |
| **rate_plan_id** | **String** |  | [optional] |
| **pricing_model** | **String** | Expedia: how the property prices. | [optional] |
| **dates** | **Integer** |  | [optional] |
| **ranges** | [**Array&lt;RatePlanAvailabilityWriteResultRangesInner&gt;**](RatePlanAvailabilityWriteResultRangesInner.md) | Expedia: each date range sent and whether Partner Central took it. | [optional] |
| **mismatches** | [**Array&lt;RatePlanAvailabilityWriteResultMismatchesInner&gt;**](RatePlanAvailabilityWriteResultMismatchesInner.md) | Expedia: nights Partner Central reads back differently (&#x60;field&#x60; is &#x60;price&#x60;, &#x60;occupancyPrices.&lt;guests&gt;&#x60;, &#x60;minNights&#x60;, …; &#x60;got: null&#x60; &#x3D; not in the read-back). | [optional] |
| **warning** | **String** | Expedia: set while the property&#39;s rates &amp; availability sync is on — the listing calendar is unchanged, so the next push of these nights sends its values. | [optional] |
| **applied** | **String** | &#x60;verified&#x60;: read back, Booking.com holds what was sent. &#x60;acknowledged&#x60;: Booking.com took it and nothing was read back (&#x60;verify: false&#x60;, or rooms to sell). &#x60;unverified&#x60;: not read back. &#x60;mismatch&#x60;: read back and some nights differ. &#x60;partial&#x60;: one part landed and another did not. &#x60;rejected&#x60;: Booking.com refused it. | [optional] |
| **rates** | **Hash&lt;String, Object&gt;** | The price write&#39;s report (when a price was sent): the same body &#x60;PUT /v1/channels/booking/availability&#x60; with &#x60;type: \&quot;rates\&quot;&#x60; returns. | [optional] |
| **availability** | **Hash&lt;String, Object&gt;** | The rooms-to-sell and restriction write&#39;s report: the same body &#x60;PUT /v1/channels/booking/availability&#x60; with &#x60;type: \&quot;availability\&quot;&#x60; returns. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanAvailabilityWriteResult.new(
  property_id: null,
  channel: null,
  hotel_id: null,
  room_id: null,
  rate_plan_id: null,
  pricing_model: null,
  dates: null,
  ranges: null,
  mismatches: null,
  warning: null,
  applied: null,
  rates: null,
  availability: null
)
```

