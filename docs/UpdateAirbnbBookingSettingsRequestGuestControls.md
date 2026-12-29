# Repull::UpdateAirbnbBookingSettingsRequestGuestControls

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **allows_children** | **Boolean** |  | [optional] |
| **allows_infants** | **Boolean** |  | [optional] |
| **allows_pets** | **Boolean** |  | [optional] |
| **allows_smoking** | **Boolean** |  | [optional] |
| **allows_events** | **Boolean** |  | [optional] |
| **children_not_allowed_details** | **String** | Why the place is not suitable for children. Sent to Airbnb only with a no to children or infants. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbBookingSettingsRequestGuestControls.new(
  allows_children: null,
  allows_infants: null,
  allows_pets: true,
  allows_smoking: null,
  allows_events: null,
  children_not_allowed_details: Pool without a fence
)
```

