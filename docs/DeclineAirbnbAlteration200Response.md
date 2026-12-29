# Repull::DeclineAirbnbAlteration200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **alteration_id** | **String** | Airbnb alteration id (the &#x60;{id}&#x60; you sent). |  |
| **status** | **String** | The alteration&#39;s status after the answer. |  |
| **reservation_id** | **String** | Repull reservation id the alteration belongs to. |  |

## Example

```ruby
require 'repull'

instance = Repull::DeclineAirbnbAlteration200Response.new(
  alteration_id: 1298311,
  status: declined,
  reservation_id: 500123
)
```

