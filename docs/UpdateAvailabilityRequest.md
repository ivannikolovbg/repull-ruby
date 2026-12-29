# Repull::UpdateAvailabilityRequest

## Class instance methods

### `openapi_one_of`

Returns the list of classes defined in oneOf.

#### Example

```ruby
require 'repull'

Repull::UpdateAvailabilityRequest.openapi_one_of
# =>
# [
#   :'AirbnbOnlyAvailabilityWrite',
#   :'AvailabilityOperationsWrite',
#   :'AvailabilityWriteRequest',
#   :'ChannelScopedAvailabilityWrite',
#   :'RatePlanAvailabilityWriteRequest',
#   :'VrboOnlyAvailabilityWrite'
# ]
```

### build

Find the appropriate object from the `openapi_one_of` list and casts the data into it.

#### Example

```ruby
require 'repull'

Repull::UpdateAvailabilityRequest.build(data)
# => #<AirbnbOnlyAvailabilityWrite:0x00007fdd4aab02a0>

Repull::UpdateAvailabilityRequest.build(data_that_doesnt_match)
# => nil
```

#### Parameters

| Name | Type | Description |
| ---- | ---- | ----------- |
| **data** | **Mixed** | data to be matched against the list of oneOf items |

#### Return type

- `AirbnbOnlyAvailabilityWrite`
- `AvailabilityOperationsWrite`
- `AvailabilityWriteRequest`
- `ChannelScopedAvailabilityWrite`
- `RatePlanAvailabilityWriteRequest`
- `VrboOnlyAvailabilityWrite`
- `nil` (if no type matches)

