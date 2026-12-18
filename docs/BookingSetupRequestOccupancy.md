# Repull::BookingSetupRequestOccupancy

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **max_guests** | **Integer** |  | [optional] |
| **max_adults** | **Integer** | At most &#x60;maxGuests&#x60;. Default: &#x60;maxGuests&#x60;. | [optional] |
| **max_children** | **Integer** |  | [optional] |
| **bedrooms** | **Integer** |  | [optional] |
| **beds** | **Integer** |  | [optional] |
| **bathrooms** | **Float** |  | [optional] |
| **bathroom_details** | [**Array&lt;BookingSetupRequestOccupancyBathroomDetailsInner&gt;**](BookingSetupRequestOccupancyBathroomDetailsInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingSetupRequestOccupancy.new(
  max_guests: 6,
  max_adults: 4,
  max_children: 2,
  bedrooms: 2,
  beds: 3,
  bathrooms: 2,
  bathroom_details: [{&quot;type&quot;:&quot;private&quot;,&quot;location&quot;:&quot;ensuite&quot;},{&quot;type&quot;:&quot;private&quot;,&quot;location&quot;:&quot;inside_the_unit&quot;}]
)
```

