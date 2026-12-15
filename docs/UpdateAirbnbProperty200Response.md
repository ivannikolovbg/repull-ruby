# Repull::UpdateAirbnbProperty200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_id** | **String** |  | [optional] |
| **applied_to** | [**UpdateAirbnbProperty200ResponseAppliedTo**](UpdateAirbnbProperty200ResponseAppliedTo.md) |  | [optional] |
| **warnings** | [**Array&lt;SyncVrboTransactions200ResponseAccountsInnerError&gt;**](SyncVrboTransactions200ResponseAccountsInnerError.md) |  | [optional] |
| **property** | [**UpdateAirbnbProperty200ResponseProperty**](UpdateAirbnbProperty200ResponseProperty.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UpdateAirbnbProperty200Response.new(
  property_id: null,
  applied_to: null,
  warnings: null,
  property: null
)
```

