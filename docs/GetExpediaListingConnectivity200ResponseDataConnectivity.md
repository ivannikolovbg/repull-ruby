# Repull::GetExpediaListingConnectivity200ResponseDataConnectivity

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **connected** | **Boolean** | Partner Central&#39;s own \&quot;connected property\&quot; flag; &#x60;null&#x60; &#x3D; can&#39;t tell. | [optional] |
| **providers** | [**GetExpediaListingConnectivity200ResponseDataConnectivityProviders**](GetExpediaListingConnectivity200ResponseDataConnectivityProviders.md) |  | [optional] |
| **can_add_provider** | **Boolean** |  | [optional] |
| **auto_rate_match** | [**GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatch**](GetExpediaListingConnectivity200ResponseDataConnectivityAutoRateMatch.md) |  | [optional] |
| **rate_auto_renewal** | [**GetExpediaListingConnectivity200ResponseDataConnectivityRateAutoRenewal**](GetExpediaListingConnectivity200ResponseDataConnectivityRateAutoRenewal.md) |  | [optional] |
| **errors** | **Array&lt;Hash&lt;String, Object&gt;&gt;** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaListingConnectivity200ResponseDataConnectivity.new(
  connected: null,
  providers: null,
  can_add_provider: null,
  auto_rate_match: null,
  rate_auto_renewal: null,
  errors: null
)
```

