# Repull::ReportInvalidCardRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **cancel** | **Boolean** | &#x60;true&#x60;: cancel the booking because the card is invalid, instead of only reporting it. | [optional][default to false] |

## Example

```ruby
require 'repull'

instance = Repull::ReportInvalidCardRequest.new(
  cancel: null
)
```

