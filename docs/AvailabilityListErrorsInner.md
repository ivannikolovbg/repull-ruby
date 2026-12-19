# Repull::AvailabilityListErrorsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  | [optional] |
| **status** | **Integer** | The status &#x60;GET /v1/availability/{propertyId}&#x60; would answer. | [optional] |
| **code** | **String** |  | [optional] |
| **message** | **String** |  | [optional] |
| **fix** | **String** |  | [optional] |
| **docs_url** | **String** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AvailabilityListErrorsInner.new(
  property_id: null,
  status: null,
  code: channel_source_not_available,
  message: null,
  fix: null,
  docs_url: null
)
```

