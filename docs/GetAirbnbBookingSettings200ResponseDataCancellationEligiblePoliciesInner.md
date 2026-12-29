# Repull::GetAirbnbBookingSettings200ResponseDataCancellationEligiblePoliciesInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Airbnb&#39;s policy id. |  |
| **name** | **String** | Repull&#39;s short name, which &#x60;shortStayPolicy&#x60; also accepts. &#x60;null&#x60; for a long-stay or non-refundable id, or one Repull has no name for. |  |
| **stay** | **String** | &#x60;short&#x60; &#x3D; under 28 nights (&#x60;shortStayPolicy&#x60;), &#x60;long&#x60; &#x3D; 28+ nights (&#x60;longStayPolicy&#x60;), &#x60;non_refundable&#x60; &#x3D; the non-refundable option (&#x60;nonRefundable&#x60;). &#x60;null&#x60; for an id Repull does not know. |  |
| **deprecated** | **Boolean** | Airbnb keeps it only on listings that already use it. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbBookingSettings200ResponseDataCancellationEligiblePoliciesInner.new(
  id: CANCEL_FIRM_14,
  name: limited,
  stay: null,
  deprecated: null
)
```

