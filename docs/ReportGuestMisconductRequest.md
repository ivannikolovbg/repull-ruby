# Repull::ReportGuestMisconductRequest

## Class instance methods

### `openapi_one_of`

Returns the list of classes defined in oneOf.

#### Example

```ruby
require 'repull'

Repull::ReportGuestMisconductRequest.openapi_one_of
# =>
# [
#   :'BookingGuestMisconductReport',
#   :'ExpediaGuestMisconductReport'
# ]
```

### build

Find the appropriate object from the `openapi_one_of` list and casts the data into it.

#### Example

```ruby
require 'repull'

Repull::ReportGuestMisconductRequest.build(data)
# => #<BookingGuestMisconductReport:0x00007fdd4aab02a0>

Repull::ReportGuestMisconductRequest.build(data_that_doesnt_match)
# => nil
```

#### Parameters

| Name | Type | Description |
| ---- | ---- | ----------- |
| **data** | **Mixed** | data to be matched against the list of oneOf items |

#### Return type

- `BookingGuestMisconductReport`
- `ExpediaGuestMisconductReport`
- `nil` (if no type matches)

