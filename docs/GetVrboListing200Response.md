# Repull::GetVrboListing200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **data** | [**Array&lt;GetVrboListing200ResponseDataInner&gt;**](GetVrboListing200ResponseDataInner.md) |  |  |
| **data_freshness** | [**GetVrboListing200ResponseDataFreshness**](GetVrboListing200ResponseDataFreshness.md) |  | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetVrboListing200Response.new(
  data: null,
  data_freshness: null,
  import_notice: null
)
```

