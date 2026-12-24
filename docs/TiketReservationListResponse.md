# Repull::TiketReservationListResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;TiketReservation&gt;**](TiketReservation.md) |  |  |
| **pagination** | [**TiketReservationListResponsePagination**](TiketReservationListResponsePagination.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::TiketReservationListResponse.new(
  data: null,
  pagination: null,
  import_notice: null
)
```

