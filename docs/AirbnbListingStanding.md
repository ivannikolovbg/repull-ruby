# Repull::AirbnbListingStanding

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **is_guest_favorite** | **Boolean** | Airbnb&#39;s Guest Favorite badge. |  |
| **quality_percentage** | **Float** | Airbnb&#39;s listing quality score, 0–100. |  |
| **quality_state** | **String** | Airbnb&#39;s quality-standards state, e.g. &#x60;GOOD&#x60;, &#x60;EDUCATE&#x60;, &#x60;AT_RISK&#x60;. |  |
| **is_superhost** | **Boolean** | Whether the listing&#39;s primary host (else its owner) is a Superhost. Each host&#39;s own flag is &#x60;airbnbAccess.accounts[].isSuperhost&#x60;. |  |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbListingStanding.new(
  is_guest_favorite: false,
  quality_percentage: 33,
  quality_state: EDUCATE,
  is_superhost: false
)
```

