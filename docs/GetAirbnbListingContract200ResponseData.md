# Repull::GetAirbnbListingContract200ResponseData

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** |  |  |
| **airbnb_listing_id** | **String** |  |  |
| **has_contract** | **Boolean** | The listing has a contract on Airbnb (reasons or at least one file). |  |
| **reasons** | [**Array&lt;GetAirbnbListingContract200ResponseDataReasonsInner&gt;**](GetAirbnbListingContract200ResponseDataReasonsInner.md) |  |  |
| **available_reason_types** | **Array&lt;String&gt;** | The reasons Airbnb lets this listing use (it depends on the country and on Luxe). |  |
| **files** | [**Array&lt;GetAirbnbListingContract200ResponseDataFilesInner&gt;**](GetAirbnbListingContract200ResponseDataFilesInner.md) |  |  |
| **pending_uploads** | [**Array&lt;GetAirbnbListingContract200ResponseDataPendingUploadsInner&gt;**](GetAirbnbListingContract200ResponseDataPendingUploadsInner.md) | Files uploaded through Repull that Airbnb is still checking. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingContract200ResponseData.new(
  listing_id: 6250,
  airbnb_listing_id: 1287102331028457223,
  has_contract: null,
  reasons: null,
  available_reason_types: [&quot;required_by_law_or_hoa&quot;,&quot;optional_amenities&quot;,&quot;monthly_stays&quot;],
  files: null,
  pending_uploads: null
)
```

