# Repull::GetExpediaLoginStatus200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account_id** | **Integer** |  | [optional] |
| **status** | **String** |  | [optional] |
| **email** | **String** |  | [optional] |
| **error_message** | **String** |  | [optional] |
| **needs_code** | **Boolean** |  | [optional] |
| **code_kind** | **String** | &#x60;sign_in&#x60;: the code Expedia emails on a new device. &#x60;mfa&#x60;: a step-up verification code. | [optional] |
| **code_sent_to** | **String** | Where the code went, as Expedia shows it (e.g. &#x60;+1 ***-***-5350&#x60;, &#x60;i****a@repull.dev&#x60;). | [optional] |
| **code_channel** | **String** |  | [optional] |
| **code_prompt** | **String** | Expedia&#39;s own words for the step-up, to show the host. | [optional] |
| **completed** | **Boolean** | Signed in, and the session was opened with &#x60;mapping: api&#x60;: Connect is done. | [optional] |
| **awaiting_mapping** | **Boolean** |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetExpediaLoginStatus200Response.new(
  account_id: null,
  status: null,
  email: null,
  error_message: null,
  needs_code: null,
  code_kind: null,
  code_sent_to: null,
  code_channel: null,
  code_prompt: null,
  completed: null,
  awaiting_mapping: null
)
```

