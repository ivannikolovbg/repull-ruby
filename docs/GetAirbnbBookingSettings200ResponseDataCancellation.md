# Repull::GetAirbnbBookingSettings200ResponseDataCancellation

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **short_stay_policy** | **String** | Policy for stays under 28 nights, by Repull&#39;s short name: &#x60;flexible&#x60; (CANCEL_FLEXIBLE), &#x60;moderate&#x60; (CANCEL_MODERATE), &#x60;limited&#x60; (CANCEL_FIRM_14, Airbnb&#39;s Limited), &#x60;firm&#x60; (CANCEL_BETTER_STRICT_WITH_GRACE_PERIOD, Airbnb&#39;s Firm), &#x60;strict&#x60; (CANCEL_STRICT_14_WITH_GRACE_PERIOD) and &#x60;super_strict&#x60; (CANCEL_SUPER_STRICT_30/60) — the last two only where already in use. &#x60;null&#x60; for an id Repull has no name for; &#x60;shortStayPolicyId&#x60; still carries it. |  |
| **short_stay_policy_id** | **String** | Airbnb&#39;s id for the short-stay policy. |  |
| **long_stay_policy** | **String** | Airbnb&#39;s long-term-stay policy id, for stays of 28+ nights: &#x60;CANCEL_LONG_TERM_FAIR&#x60; or &#x60;CANCEL_LONG_TERM_WITH_GRACE_PERIOD&#x60;. |  |
| **non_refundable** | [**GetAirbnbBookingSettings200ResponseDataCancellationNonRefundable**](GetAirbnbBookingSettings200ResponseDataCancellationNonRefundable.md) |  |  |
| **eligible_policies** | [**Array&lt;GetAirbnbBookingSettings200ResponseDataCancellationEligiblePoliciesInner&gt;**](GetAirbnbBookingSettings200ResponseDataCancellationEligiblePoliciesInner.md) | The policies Airbnb lets this listing use, as Airbnb reports them. A write of any other is refused with &#x60;422&#x60;. The non-refundable option is not listed: Airbnb offers it on top of the short-stay policy, so it is set and read with &#x60;nonRefundable&#x60;. &#x60;null&#x60; until the listing is next synced after this field shipped (Dec 2026); the write still checks with Airbnb live. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbBookingSettings200ResponseDataCancellation.new(
  short_stay_policy: null,
  short_stay_policy_id: CANCEL_MODERATE,
  long_stay_policy: CANCEL_LONG_TERM_WITH_GRACE_PERIOD,
  non_refundable: null,
  eligible_policies: null
)
```

