# Repull::GetBookingListingQuality200ResponseDataOpportunitiesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **opportunity_id** | **String** |  | [optional] |
| **title** | **String** |  | [optional] |
| **description** | **String** |  | [optional] |
| **instructions** | **String** |  | [optional] |
| **cta** | **String** |  | [optional] |
| **implementation** | **String** | &#x60;TOGGLE&#x60;, &#x60;REDIRECT&#x60; or &#x60;PROVIDER&#x60;. | [optional] |
| **url** | **String** |  | [optional] |
| **destination_api** | **String** |  | [optional] |
| **categories** | **Array&lt;String&gt;** |  | [optional] |
| **implementation_data** | [**Array&lt;GetBookingListingQuality200ResponseDataOpportunitiesInnerImplementationDataInner&gt;**](GetBookingListingQuality200ResponseDataOpportunitiesInnerImplementationDataInner.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBookingListingQuality200ResponseDataOpportunitiesInner.new(
  opportunity_id: null,
  title: null,
  description: null,
  instructions: null,
  cta: null,
  implementation: null,
  url: null,
  destination_api: null,
  categories: null,
  implementation_data: null
)
```

