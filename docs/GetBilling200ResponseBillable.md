# Repull::GetBilling200ResponseBillable

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **unit** | **String** | Same as &#x60;billingUnit&#x60;. | [optional] |
| **quantity** | **Integer** | The billed count in &#x60;unit&#x60;: &#x60;rooms&#x60; when billed per room, otherwise &#x60;listings&#x60;. | [optional] |
| **listings** | **Integer** | Billable listings. | [optional] |
| **rooms** | **Integer** | Rooms across the billable listings. Each listing counts its physical rooms (for example a Booking.com room type&#39;s number of rooms, or a multi-unit listing&#39;s units), at least 1. | [optional] |
| **ota** | **Integer** | Of &#x60;quantity&#x60;, the count (in &#x60;unit&#x60;) for listings connected to at least one booking channel (Airbnb, Booking.com, Vrbo, Expedia and other OTAs). A listing on both a channel and a PMS counts here. | [optional] |
| **pms** | **Integer** | Of &#x60;quantity&#x60;, the count (in &#x60;unit&#x60;) for listings connected through a PMS only, with no booking channel. &#x60;ota + pms &#x3D; quantity&#x60;. | [optional] |
| **split** | [**GetBilling200ResponseBillableSplit**](GetBilling200ResponseBillableSplit.md) |  | [optional] |
| **by_listing** | [**Array&lt;GetBilling200ResponseBillableByListingInner&gt;**](GetBilling200ResponseBillableByListingInner.md) | Only with &#x60;?include&#x3D;listings&#x60;: each billable listing and the rooms it counts for. A sub-workspace sees its own listings; the plan owner sees every listing on the plan. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBilling200ResponseBillable.new(
  unit: null,
  quantity: 62,
  listings: 62,
  rooms: 109,
  ota: 48,
  pms: 14,
  split: null,
  by_listing: null
)
```

