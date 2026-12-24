# Repull::ListAvailability200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;AvailabilityListDataInner&gt;**](AvailabilityListDataInner.md) | One entry per listing that could be read, in the order asked: what &#x60;GET /v1/availability/{propertyId}&#x60; returns for it. |  |
| **errors** | [**Array&lt;AvailabilityListErrorsInner&gt;**](AvailabilityListErrorsInner.md) | One entry per listing that could not be read. The other listings still answer. |  |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListAvailability200Response.new(
  data: null,
  errors: null,
  import_notice: null
)
```

