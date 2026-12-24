# Repull::AirbnbListingListResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;AirbnbListing&gt;**](AirbnbListing.md) |  |  |
| **pagination** | [**Pagination**](Pagination.md) |  |  |
| **data_freshness** | [**AirbnbDataFreshness**](AirbnbDataFreshness.md) |  |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbListingListResponse.new(
  data: null,
  pagination: null,
  data_freshness: null,
  import_notice: null
)
```

