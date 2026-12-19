# Repull::AvailabilityListDataInner

## Class instance methods

### `openapi_one_of`

Returns the list of classes defined in oneOf.

#### Example

```ruby
require 'repull'

Repull::AvailabilityListDataInner.openapi_one_of
# =>
# [
#   :'ChannelAvailability',
#   :'PropertyAvailability'
# ]
```

### build

Find the appropriate object from the `openapi_one_of` list and casts the data into it.

#### Example

```ruby
require 'repull'

Repull::AvailabilityListDataInner.build(data)
# => #<ChannelAvailability:0x00007fdd4aab02a0>

Repull::AvailabilityListDataInner.build(data_that_doesnt_match)
# => nil
```

#### Parameters

| Name | Type | Description |
| ---- | ---- | ----------- |
| **data** | **Mixed** | data to be matched against the list of oneOf items |

#### Return type

- `ChannelAvailability`
- `PropertyAvailability`
- `nil` (if no type matches)

