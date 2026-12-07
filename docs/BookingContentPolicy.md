# Repull::BookingContentPolicy

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Booking.com policy id — the &#x60;policyId&#x60; on &#x60;GET /v1/channels/booking/properties/{id}/rooms&#x60; rates. Null for an Extranet policy that no rate plan uses. | [optional] |
| **policy_code** | **Integer** | Booking.com cancellation-policy code (152 &#x3D; free cancellation at any time, 1 &#x3D; non-refundable, …). Null for Extranet-connected properties, where Booking.com shows the policy&#39;s terms instead of its code. | [optional] |
| **description** | **String** | The cancellation terms, in Booking.com&#39;s words. | [optional] |
| **prepayment_required** | **Boolean** | Whether the guest pays in advance. | [optional] |
| **is_default** | **Boolean** | The property&#39;s general (default) policy. | [optional] |
| **name** | **String** | Policy name, e.g. &#x60;Flexible - 7 days&#x60;. Extranet-connected properties only. | [optional] |
| **prepayment_description** | **String** | When and how much the guest prepays, in Booking.com&#39;s words. Extranet-connected properties only. | [optional] |
| **non_refundable** | **Boolean** | Extranet-connected properties only. | [optional] |
| **rate_plans** | [**Array&lt;BookingContentPolicyRatePlansInner&gt;**](BookingContentPolicyRatePlansInner.md) | The rate plans that use this policy. Extranet-connected properties only. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingContentPolicy.new(
  id: null,
  policy_code: null,
  description: null,
  prepayment_required: null,
  is_default: null,
  name: null,
  prepayment_description: null,
  non_refundable: null,
  rate_plans: null
)
```

