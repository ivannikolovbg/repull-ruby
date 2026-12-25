# Repull::UpdateListingSettings422ResponseError

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** |  |  |
| **message** | **String** |  |  |
| **fix** | **String** |  |  |
| **docs_url** | **String** |  |  |
| **request_id** | **String** |  |  |
| **field** | **String** | &#x60;invalid_params&#x60; only: the field that is wrong. | [optional] |
| **channels** | [**Hash&lt;String, UpdateListingSettings200ResponseChannelsAirbnb&gt;**](UpdateListingSettings200ResponseChannelsAirbnb.md) | &#x60;settings_not_applied&#x60; only: per channel, what was rejected and why. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateListingSettings422ResponseError.new(
  code: null,
  message: null,
  fix: null,
  docs_url: null,
  request_id: null,
  field: null,
  channels: null
)
```

