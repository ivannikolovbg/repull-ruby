# Repull::VrboLogin200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **Integer** |  | [optional] |
| **status** | **String** |  | [optional] |
| **reason** | **String** |  | [optional] |
| **error** | **String** |  | [optional] |
| **destination** | **String** |  | [optional] |
| **phone_options** | [**Array&lt;VrboLogin200ResponsePhoneOptionsInner&gt;**](VrboLogin200ResponsePhoneOptionsInner.md) | &#x60;phone_choice_required&#x60; — the masked phone numbers Vrbo offers for the code. | [optional] |
| **notification_email** | **String** |  | [optional] |
| **awaiting_mapping** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::VrboLogin200Response.new(
  account_id: null,
  status: null,
  reason: null,
  error: null,
  destination: null,
  phone_options: null,
  notification_email: null,
  awaiting_mapping: null
)
```

