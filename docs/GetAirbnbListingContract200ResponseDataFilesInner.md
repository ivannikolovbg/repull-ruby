# Repull::GetAirbnbListingContract200ResponseDataFilesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **locale** | **String** |  |  |
| **status** | **String** | Airbnb&#39;s status of the file, lower-cased: &#x60;active&#x60; once it passed Airbnb&#39;s check, otherwise still in review (&#x60;pending&#x60;). A file that failed the check is not listed. Handle unknown values. |  |
| **original_file_name** | **String** |  |  |
| **serving_uri** | **String** | Where guests download the file. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbListingContract200ResponseDataFilesInner.new(
  locale: en,
  status: active,
  original_file_name: rental-agreement.pdf,
  serving_uri: null
)
```

