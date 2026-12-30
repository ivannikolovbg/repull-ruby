# Repull::RatePlanListResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;RatePlan&gt;**](RatePlan.md) |  | [optional] |
| **sync_error** | **String** | A channel that could not be read (the others are listed); null when every channel answered. | [optional] |
| **link_errors** | [**Array&lt;RatePlanListResponseLinkErrorsInner&gt;**](RatePlanListResponseLinkErrorsInner.md) | Expedia, only when Partner Central could not say which plans are derived from which (for example a room type with several standalone plans): the plans are listed, but derived plans may show as &#x60;type: standalone&#x60;. | [optional] |
| **warnings** | **Array&lt;String&gt;** | Set with &#x60;linkErrors&#x60;: what the caller should know about the list. | [optional] |
| **capabilities** | [**RatePlanListResponseCapabilities**](RatePlanListResponseCapabilities.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RatePlanListResponse.new(
  data: null,
  sync_error: null,
  link_errors: null,
  warnings: null,
  capabilities: null,
  import_notice: null
)
```

