# Repull::GetAirbnbProperty200ResponseRoomsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** | The Repull listing id; null for a room not imported into this workspace. | [optional] |
| **airbnb_listing_id** | **String** |  | [optional] |
| **name** | **String** |  | [optional] |
| **created_in_property** | **Boolean** | True for a room created inside the property (it cannot be unlinked). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbProperty200ResponseRoomsInner.new(
  listing_id: null,
  airbnb_listing_id: null,
  name: null,
  created_in_property: null
)
```

