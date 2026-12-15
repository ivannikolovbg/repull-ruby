# Repull::UploadAirbnbListingContractRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **file_url** | **String** | A public &#x60;https://&#x60; link to the PDF. A signed S3/GCS/Supabase URL valid for a few minutes works. |  |
| **file_name** | **String** | The name guests see. Defaults to the last part of the URL. | [optional] |
| **reasons** | [**Array&lt;SetAirbnbListingContractReasonsRequestReasonsInner&gt;**](SetAirbnbListingContractReasonsRequestReasonsInner.md) | Required on the listing&#39;s first file. Optional later. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UploadAirbnbListingContractRequest.new(
  file_url: https://example.com/agreement.pdf,
  file_name: Rental agreement.pdf,
  reasons: null
)
```

