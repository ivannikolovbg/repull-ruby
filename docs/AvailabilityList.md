# Repull::AvailabilityList

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;GetAvailability200Response&gt;**](GetAvailability200Response.md) | One entry per listing that could be read, in the order asked: what &#x60;GET /v1/availability/{propertyId}&#x60; returns for it. |  |
| **errors** | [**Array&lt;AvailabilityListErrorsInner&gt;**](AvailabilityListErrorsInner.md) | One entry per listing that could not be read. The other listings still answer. |  |

## Example

```ruby
require 'repull'

instance = Repull::AvailabilityList.new(
  data: null,
  errors: null
)
```

