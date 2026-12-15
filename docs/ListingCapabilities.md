# Repull::ListingCapabilities

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reservations** | [**ReservationCapabilities**](ReservationCapabilities.md) |  | [optional] |
| **inventory** | [**InventoryCapabilities**](InventoryCapabilities.md) |  | [optional] |
| **pms** | [**PmsCapabilities**](PmsCapabilities.md) |  | [optional] |
| **pricing** | [**ListingCapabilitiesPricing**](ListingCapabilitiesPricing.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingCapabilities.new(
  reservations: null,
  inventory: null,
  pms: null,
  pricing: null
)
```

