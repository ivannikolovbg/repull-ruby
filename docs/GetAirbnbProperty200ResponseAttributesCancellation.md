# Repull::GetAirbnbProperty200ResponseAttributesCancellation

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **short_stay_policy** | **String** | &#x60;limited&#x60; is CANCEL_FIRM_14 (Airbnb&#39;s Limited), &#x60;firm&#x60; CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD (Airbnb&#39;s Firm). | [optional] |
| **short_stay_policy_id** | **String** | Airbnb&#39;s own id, e.g. &#x60;CANCEL_FIRM_14&#x60; (Limited). | [optional] |
| **long_stay_policy** | **String** |  | [optional] |
| **non_refundable** | [**GetAirbnbProperty200ResponseAttributesCancellationNonRefundable**](GetAirbnbProperty200ResponseAttributesCancellationNonRefundable.md) |  | [optional] |
| **eligible_short_stay_policies** | **Array&lt;String&gt;** | The short-stay policies this property may use. | [optional] |
| **eligible_long_stay_policies** | **Array&lt;String&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbProperty200ResponseAttributesCancellation.new(
  short_stay_policy: null,
  short_stay_policy_id: null,
  long_stay_policy: CANCEL_LONG_TERM_FAIR,
  non_refundable: null,
  eligible_short_stay_policies: null,
  eligible_long_stay_policies: null
)
```

