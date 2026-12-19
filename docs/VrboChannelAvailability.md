# Repull::VrboChannelAvailability

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  |  |
| **currency** | **String** |  | [optional] |
| **source** | **String** |  |  |
| **channel** | **String** |  |  |
| **vrbo_listing_number** | **String** |  |  |
| **days** | [**Array&lt;VrboChannelAvailabilityDaysInner&gt;**](VrboChannelAvailabilityDaysInner.md) |  |  |
| **coverage** | [**PropertyAvailabilityCoverage**](PropertyAvailabilityCoverage.md) |  |  |
| **warning** | **String** |  | [optional] |
| **channel_data** | **Hash&lt;String, Object&gt;** | Only with &#x60;include&#x3D;channel_data&#x60;: Vrbo&#39;s answer (&#x60;vrbo&#x60;). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::VrboChannelAvailability.new(
  property_id: 50652,
  currency: USD,
  source: null,
  channel: null,
  vrbo_listing_number: 5608138,
  days: null,
  coverage: null,
  warning: null,
  channel_data: null
)
```

