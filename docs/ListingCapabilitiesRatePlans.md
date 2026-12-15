# Repull::ListingCapabilitiesRatePlans

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channels** | **Array&lt;String&gt;** |  | [optional] |
| **create** | **Boolean** | Plans can be created for this listing (it is on Booking.com or Expedia). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingCapabilitiesRatePlans.new(
  channels: null,
  create: null
)
```

