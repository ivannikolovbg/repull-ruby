# Repull::InventoryCapabilities

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **provider** | **String** |  | [optional] |
| **unit_blocks** | **Boolean** | &#x60;POST /v1/unit-blocks&#x60; with &#x60;type&#x60; &#x60;blocked&#x60; or &#x60;out_of_service&#x60;, and &#x60;DELETE /v1/unit-blocks/{id}&#x60;. | [optional] |
| **unit_block_holds** | **Boolean** | &#x60;type: \&quot;hold\&quot;&#x60; — units kept for a named guest for &#x60;holdHours&#x60;. | [optional] |
| **group_holds** | **Boolean** | &#x60;POST /v1/group-holds&#x60;, &#x60;DELETE /v1/group-holds/{id}&#x60;. | [optional] |
| **units_to_sell** | **Boolean** | On &#x60;GET /v1/listings/{id}&#x60;: Repull writes units to sell for this listing — &#x60;PUT /v1/availability/{propertyId}&#x60; &#x60;availableUnits&#x60; above 1. True for a multi-unit listing no PMS owns (a Booking.com room with several rooms, a room type created through Repull, an Airbnb multi-unit listing turned on with &#x60;PATCH /v1/listings/{id}&#x60; &#x60;unitCount&#x60;). False for a hotel PMS room type (&#x60;409 managed_by_pms&#x60;) and for a listing whose units only Airbnb counts. | [optional] |
| **notes** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::InventoryCapabilities.new(
  provider: cloudbeds,
  unit_blocks: null,
  unit_block_holds: null,
  group_holds: null,
  units_to_sell: null,
  notes: null
)
```

