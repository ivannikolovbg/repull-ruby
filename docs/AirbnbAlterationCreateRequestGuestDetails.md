# Repull::AirbnbAlterationCreateRequestGuestDetails

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **number_of_guests** | **Integer** | Total guests. |  |
| **number_of_adults** | **Integer** |  | [optional] |
| **number_of_children** | **Integer** |  | [optional] |
| **child_ages** | **Array&lt;Integer&gt;** | Age of each child, 0-17. One entry per child: its length must equal &#x60;number_of_children&#x60;, else &#x60;422 invalid_params&#x60; on &#x60;guest_details.child_ages&#x60;. | [optional] |
| **number_of_infants** | **Integer** |  | [optional] |
| **number_of_pets** | **Integer** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::AirbnbAlterationCreateRequestGuestDetails.new(
  number_of_guests: 4,
  number_of_adults: 2,
  number_of_children: 2,
  child_ages: [4,11],
  number_of_infants: 0,
  number_of_pets: 0
)
```

