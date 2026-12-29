# Repull::GuestReputationCategoryRatingsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **category** | **String** | e.g. &#x60;cleanliness&#x60;, &#x60;communication&#x60;, &#x60;respect_house_rules&#x60;. | [optional] |
| **rating** | **Float** |  | [optional] |
| **count** | **Integer** | How many ratings the category has. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GuestReputationCategoryRatingsInner.new(
  category: cleanliness,
  rating: 5,
  count: 7
)
```

