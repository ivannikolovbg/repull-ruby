# Repull::GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatch

## Class instance methods

### `openapi_one_of`

Returns the list of classes defined in oneOf.

#### Example

```ruby
require 'repull'

Repull::GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatch.openapi_one_of
# =>
# [
#   :'GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatchOneOf',
#   :'GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatchOneOf1'
# ]
```

### build

Find the appropriate object from the `openapi_one_of` list and casts the data into it.

#### Example

```ruby
require 'repull'

Repull::GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatch.build(data)
# => #<GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatchOneOf:0x00007fdd4aab02a0>

Repull::GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatch.build(data_that_doesnt_match)
# => nil
```

#### Parameters

| Name | Type | Description |
| ---- | ---- | ----------- |
| **data** | **Mixed** | data to be matched against the list of oneOf items |

#### Return type

- `GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatchOneOf`
- `GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatchOneOf1`
- `nil` (if no type matches)

