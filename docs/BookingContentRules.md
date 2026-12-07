# Repull::BookingContentRules

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in** | [**BookingContentRulesCheckIn**](BookingContentRulesCheckIn.md) |  | [optional] |
| **check_out** | [**BookingContentRulesCheckIn**](BookingContentRulesCheckIn.md) |  | [optional] |
| **house_rules** | **Array&lt;String&gt;** | e.g. &#x60;Pets are not allowed.&#x60; | [optional] |
| **children** | [**BookingContentRulesChildren**](BookingContentRulesChildren.md) |  | [optional] |
| **age_restriction** | [**BookingContentRulesAgeRestriction**](BookingContentRulesAgeRestriction.md) |  | [optional] |
| **internet** | **String** |  | [optional] |
| **parking** | **String** |  | [optional] |
| **damage_deposit** | **String** |  | [optional] |
| **additional_charges** | **Array&lt;String&gt;** | e.g. a city or environment fee not included in the price. | [optional] |
| **accepted_cards** | **Array&lt;String&gt;** |  | [optional] |
| **check_in_method** | **Array&lt;String&gt;** | How guests get in, and what to do if that fails. | [optional] |
| **max_length_of_stay** | **Integer** | Longest stay in nights. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingContentRules.new(
  check_in: null,
  check_out: null,
  house_rules: null,
  children: null,
  age_restriction: null,
  internet: null,
  parking: null,
  damage_deposit: null,
  additional_charges: null,
  accepted_cards: null,
  check_in_method: null,
  max_length_of_stay: null
)
```

