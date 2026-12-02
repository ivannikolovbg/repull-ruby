# Repull::ConnectStatusCapabilities

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **reservations** | [**ReservationCapabilities**](ReservationCapabilities.md) |  | [optional] |
| **inventory** | [**InventoryCapabilities**](InventoryCapabilities.md) |  | [optional] |
| **pms** | [**PmsCapabilities**](PmsCapabilities.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ConnectStatusCapabilities.new(
  reservations: null,
  inventory: null,
  pms: null
)
```

