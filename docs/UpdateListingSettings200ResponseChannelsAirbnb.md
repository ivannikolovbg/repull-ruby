# Repull::UpdateListingSettings200ResponseChannelsAirbnb

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **status** | **String** |  |  |
| **applied** | **Array&lt;String&gt;** | Settings the channel now holds. |  |
| **rejected** | [**Array&lt;UpdateListingSettings200ResponseChannelsAirbnbRejectedInner&gt;**](UpdateListingSettings200ResponseChannelsAirbnbRejectedInner.md) | Settings the channel did not take, each with the reason and the fix. Never dropped silently. |  |
| **sent** | **Hash&lt;String, Object&gt;** | What this channel was sent: the top-level values with this channel&#39;s overrides on top. |  |
| **detail** | **Hash&lt;String, Object&gt;** | Booking.com: &#x60;targets&#x60; — each Booking.com property and room the window was written to, with &#x60;pushed&#x60; and Booking.com&#39;s &#x60;reason&#x60; when refused — and the values sent (&#x60;minAdvanceRes&#x60;, &#x60;maxAdvanceRes&#x60;, e.g. &#x60;24H&#x60;, &#x60;360D&#x60;). Airbnb: &#x60;groups&#x60; written (&#x60;bookingSettings&#x60;, &#x60;availabilityRules&#x60;, &#x60;propertyAttributes&#x60;). Expedia: &#x60;propertyId&#x60;, &#x60;roomTypeId&#x60;, &#x60;propertyWide: true&#x60; and &#x60;unitListingIds&#x60; (every listing that shares the times), and the Partner Central &#x60;jobId&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingSettings200ResponseChannelsAirbnb.new(
  status: null,
  applied: null,
  rejected: null,
  sent: null,
  detail: null
)
```

