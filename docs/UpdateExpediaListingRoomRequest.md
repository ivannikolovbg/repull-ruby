# Repull::UpdateExpediaListingRoomRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **max_occupancy** | **Integer** |  | [optional] |
| **adult_occupancy** | **Integer** |  | [optional] |
| **child_occupancy** | **Integer** |  | [optional] |
| **smoking_policy** | **String** |  | [optional] |
| **spaces** | **Array&lt;Hash&lt;String, Object&gt;&gt;** |  | [optional] |
| **name** | **Array&lt;String&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingRoomRequest.new(
  max_occupancy: null,
  adult_occupancy: null,
  child_occupancy: null,
  smoking_policy: null,
  spaces: null,
  name: null
)
```

