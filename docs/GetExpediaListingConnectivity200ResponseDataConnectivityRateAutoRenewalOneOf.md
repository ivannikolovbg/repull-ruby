# Repull::GetExpediaListingConnectivity200ResponseDataConnectivityRateAutoRenewalOneOf

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **enabled** | **Boolean** | Rate Auto-Renewal is on: Expedia extends the rates and availability forward by itself. &#x60;null&#x60;: Partner Central did not say. | [optional] |
| **eligible** | **Boolean** | Partner Central offers Rate Auto-Renewal for this property (it cannot be turned on otherwise). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaListingConnectivity200ResponseDataConnectivityRateAutoRenewalOneOf.new(
  enabled: null,
  eligible: null
)
```

