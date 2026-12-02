# Repull::UpdateExpediaListingRatePlanRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** |  | [optional] |
| **base_rate** | **Float** |  | [optional] |
| **occupants** | **Integer** |  | [optional] |
| **cancel_policy_id** | **String** |  | [optional] |
| **min_stay** | **Integer** |  | [optional] |
| **max_stay** | **Integer** |  | [optional] |
| **advance_booking** | [**CreateExpediaListingRatePlanRequestAdvanceBooking**](CreateExpediaListingRatePlanRequestAdvanceBooking.md) |  | [optional] |
| **members_only** | **Boolean** |  | [optional] |
| **mobile_only** | **Boolean** |  | [optional] |
| **breakfast** | **Boolean** |  | [optional] |
| **value_adds** | **Array&lt;String&gt;** |  | [optional] |
| **package_discount** | **Float** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingRatePlanRequest.new(
  name: null,
  base_rate: null,
  occupants: null,
  cancel_policy_id: null,
  min_stay: null,
  max_stay: null,
  advance_booking: null,
  members_only: null,
  mobile_only: null,
  breakfast: null,
  value_adds: null,
  package_discount: null
)
```

