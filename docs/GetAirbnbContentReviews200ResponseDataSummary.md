# Repull::GetAirbnbContentReviews200ResponseDataSummary

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **fields_reviewed** | **Integer** |  |  |
| **issue_count** | **Integer** |  |  |
| **has_issues** | **Boolean** | Any field not &#x60;clear&#x60;. |  |
| **has_confirmed_issues** | **Boolean** | Any field &#x60;issues_confirmed&#x60;. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbContentReviews200ResponseDataSummary.new(
  fields_reviewed: null,
  issue_count: null,
  has_issues: null,
  has_confirmed_issues: null
)
```

