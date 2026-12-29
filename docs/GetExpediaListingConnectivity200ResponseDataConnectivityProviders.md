# Repull::GetExpediaListingConnectivity200ResponseDataConnectivityProviders

## Class instance methods

### `openapi_one_of`

Returns the list of classes defined in oneOf.

#### Example

```ruby
require 'repull'

Repull::GetExpediaListingConnectivity200ResponseDataConnectivityProviders.openapi_one_of
# =>
# [
#   :'Array<GetExpediaListingConnectivity200ResponseDataConnectivityProvidersOneOfInner>',
#   :'String'
# ]
```

### build

Find the appropriate object from the `openapi_one_of` list and casts the data into it.

#### Example

```ruby
require 'repull'

Repull::GetExpediaListingConnectivity200ResponseDataConnectivityProviders.build(data)
# => #<Array<GetExpediaListingConnectivity200ResponseDataConnectivityProvidersOneOfInner>:0x00007fdd4aab02a0>

Repull::GetExpediaListingConnectivity200ResponseDataConnectivityProviders.build(data_that_doesnt_match)
# => nil
```

#### Parameters

| Name | Type | Description |
| ---- | ---- | ----------- |
| **data** | **Mixed** | data to be matched against the list of oneOf items |

#### Return type

- `Array<GetExpediaListingConnectivity200ResponseDataConnectivityProvidersOneOfInner>`
- `String`
- `nil` (if no type matches)

