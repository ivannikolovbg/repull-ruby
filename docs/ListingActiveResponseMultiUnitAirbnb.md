# Repull::ListingActiveResponseMultiUnitAirbnb

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** | The Airbnb listing id. | [optional] |
| **total_inventory_count** | **Integer** | The total units Airbnb now sells on the listing. | [optional] |
| **property_external_id** | **String** | The Repull hotel id sent to Airbnb (shared by every multi-unit listing of one building); &#x60;null&#x60; when the listing has no hotel. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingActiveResponseMultiUnitAirbnb.new(
  listing_id: null,
  total_inventory_count: null,
  property_external_id: null
)
```

