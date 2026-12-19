# Repull::GetAvailability200Response

## Class instance methods

### `openapi_one_of`

Returns the list of classes defined in oneOf.

#### Example

```ruby
require 'repull'

Repull::GetAvailability200Response.openapi_one_of
# =>
# [
#   :'ChannelAvailability',
#   :'PropertyAvailability',
#   :'VrboChannelAvailability'
# ]
```

### build

Find the appropriate object from the `openapi_one_of` list and casts the data into it.

#### Example

```ruby
require 'repull'

Repull::GetAvailability200Response.build(data)
# => #<ChannelAvailability:0x00007fdd4aab02a0>

Repull::GetAvailability200Response.build(data_that_doesnt_match)
# => nil
```

#### Parameters

| Name | Type | Description |
| ---- | ---- | ----------- |
| **data** | **Mixed** | data to be matched against the list of oneOf items |

#### Return type

- `ChannelAvailability`
- `PropertyAvailability`
- `VrboChannelAvailability`
- `nil` (if no type matches)

