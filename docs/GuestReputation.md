# Repull::GuestReputation

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **channel** | **String** |  | [optional] |
| **verified** | **Boolean** | Airbnb&#39;s &#x60;is_guest_verified&#x60;; &#x60;null&#x60; when Airbnb did not say. | [optional] |
| **review_score** | **Float** | Average of the category ratings (1–5). &#x60;null&#x60; when the guest has no ratings. | [optional] |
| **review_count** | **Integer** | Reviews the guest received as the primary booker. &#x60;0&#x60; when Airbnb reports none. | [optional] |
| **category_ratings** | [**Array&lt;GuestReputationCategoryRatingsInner&gt;**](GuestReputationCategoryRatingsInner.md) |  | [optional] |
| **joined_at** | **String** | Year and month the guest joined Airbnb. | [optional] |
| **observed_at** | **Time** | When Repull read it from Airbnb. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GuestReputation.new(
  channel: null,
  verified: null,
  review_score: 4.9,
  review_count: 7,
  category_ratings: null,
  joined_at: 2021-04,
  observed_at: null
)
```

