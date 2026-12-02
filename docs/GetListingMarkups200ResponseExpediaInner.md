# Repull::GetListingMarkups200ResponseExpediaInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** | Expedia property id (Partner Central). | [optional] |
| **markup_percent** | **Float** | Percent added on Expedia, for every listing on this property. | [optional] |
| **listing_ids** | **Array&lt;String&gt;** | Listings in this workspace priced through this property — all share this markup. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetListingMarkups200ResponseExpediaInner.new(
  property_id: null,
  markup_percent: 25,
  listing_ids: null
)
```

