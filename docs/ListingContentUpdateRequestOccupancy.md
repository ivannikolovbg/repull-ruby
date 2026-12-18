# Repull::ListingContentUpdateRequestOccupancy

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **max_guests** | **Integer** |  | [optional] |
| **bedrooms** | **Integer** |  | [optional] |
| **beds** | **Integer** |  | [optional] |
| **bathrooms** | **Float** | Decimal, e.g. 1.5 (0 to 20, in halves). Booking.com: the room gets this many bathrooms (a half bathroom counts as one); when it already has that many, Booking.com&#39;s own bathrooms (and where they are) are left alone. Send &#x60;bathroomDetails&#x60; to say what they are. | [optional] |
| **max_adults** | **Integer** | Max adults, at most &#x60;maxGuests&#x60;. Booking.com: the room&#39;s max adults (an RLO rate is priced for up to this many). &#x60;null&#x60;: same as &#x60;maxGuests&#x60;, which is what Booking.com gets when this is not set. | [optional] |
| **max_children** | **Integer** | Max children (ages 3-17), at most &#x60;maxGuests&#x60;. Booking.com: the room&#39;s max children. &#x60;null&#x60;: the Booking.com room keeps its own value. | [optional] |
| **bathroom_details** | [**Array&lt;ListingContentUpdateRequestOccupancyBathroomDetailsInner&gt;**](ListingContentUpdateRequestOccupancyBathroomDetailsInner.md) | The bathrooms, one entry each. Booking.com: the room gets exactly these (it replaces Booking.com&#39;s list). &#x60;[]&#x60; &#x3D; no bathrooms; &#x60;null&#x60; clears it, so only &#x60;bathrooms&#x60; (the count) is sent. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestOccupancy.new(
  max_guests: null,
  bedrooms: null,
  beds: null,
  bathrooms: 2,
  max_adults: 4,
  max_children: 2,
  bathroom_details: [{&quot;type&quot;:&quot;private&quot;,&quot;location&quot;:&quot;ensuite&quot;},{&quot;type&quot;:&quot;shared&quot;,&quot;location&quot;:&quot;down_the_hall&quot;}]
)
```

