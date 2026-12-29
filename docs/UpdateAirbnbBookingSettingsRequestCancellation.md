# Repull::UpdateAirbnbBookingSettingsRequestCancellation

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **short_stay_policy** | **String** | A short name or Airbnb&#39;s id: &#x60;limited&#x60; &#x3D; CANCEL_FIRM_14, &#x60;firm&#x60; &#x3D; CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD. Only a policy in the listing&#39;s &#x60;cancellation.eligiblePolicies&#x60; is accepted; any other is &#x60;422 invalid_params&#x60; with &#x60;valid_values&#x60; and nothing is written. Ids are accepted in any case. | [optional] |
| **long_stay_policy** | **String** | Airbnb&#39;s long-stay (28+ nights) policy id: CANCEL_LONG_TERM_FAIR or CANCEL_LONG_TERM_WITH_GRACE_PERIOD. | [optional] |
| **non_refundable** | [**UpdateAirbnbBookingSettingsRequestCancellationNonRefundable**](UpdateAirbnbBookingSettingsRequestCancellationNonRefundable.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbBookingSettingsRequestCancellation.new(
  short_stay_policy: limited,
  long_stay_policy: CANCEL_LONG_TERM_FAIR,
  non_refundable: null
)
```

