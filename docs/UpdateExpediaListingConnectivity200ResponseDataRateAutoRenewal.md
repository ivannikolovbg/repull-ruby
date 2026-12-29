# Repull::UpdateExpediaListingConnectivity200ResponseDataRateAutoRenewal

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **enabled** | **Boolean** | Rate Auto-Renewal is on: Expedia extends the rates and availability forward by itself. &#x60;null&#x60;: Partner Central did not say. | [optional] |
| **eligible** | **Boolean** | Partner Central offers Rate Auto-Renewal for this property (it cannot be turned on otherwise). | [optional] |
| **changed** | **Boolean** | &#x60;false&#x60;: it was already at that value; nothing was sent. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateExpediaListingConnectivity200ResponseDataRateAutoRenewal.new(
  enabled: null,
  eligible: null,
  changed: null
)
```

