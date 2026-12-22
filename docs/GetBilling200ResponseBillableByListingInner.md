# Repull::GetBilling200ResponseBillableByListingInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  | [optional] |
| **name** | **String** |  | [optional] |
| **rooms** | **Integer** |  | [optional] |
| **connectivity** | **String** | &#x60;ota&#x60; when the listing is connected to a booking channel (even if also to a PMS), &#x60;pms&#x60; when only a PMS connects it. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBilling200ResponseBillableByListingInner.new(
  listing_id: 34488,
  name: null,
  rooms: 4,
  connectivity: null
)
```

