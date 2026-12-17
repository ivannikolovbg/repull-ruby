# Repull::SubmitStreamlineCredentials200ResponseAccountInfo

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **advertiser_id** | **String** | The property manager&#39;s advertiser id in Repull&#39;s Streamline partner feed. | [optional] |
| **account_name** | **String** | The property manager&#39;s company name. | [optional] |
| **token_expires_on** | **Date** | The date the token pair expires. Repull renews it before then. Null when Streamline did not say. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SubmitStreamlineCredentials200ResponseAccountInfo.new(
  advertiser_id: 3b3ghi,
  account_name: null,
  token_expires_on: null
)
```

