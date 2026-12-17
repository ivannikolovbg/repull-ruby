# Repull::SubmitStreamlineCredentialsRequestCredentials

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **token_key** | **String** | Token key from Streamline&#39;s onboarding email. |  |
| **token_secret** | **String** | Token secret from Streamline&#39;s onboarding email. |  |
| **distributor_code** | **String** | The distributor code created for Repull in Streamline → Distribution Manager → Distributors. |  |
| **advertiser_id** | **String** | The property manager&#39;s advertiser id in Repull&#39;s Streamline partner feed. Only when Repull asks for it; otherwise it is resolved automatically. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::SubmitStreamlineCredentialsRequestCredentials.new(
  token_key: null,
  token_secret: null,
  distributor_code: null,
  advertiser_id: 3b3ghi
)
```

