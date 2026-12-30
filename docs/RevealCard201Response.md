# Repull::RevealCard201Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **url** | **String** | Single-use page. Valid until &#x60;expiresAt&#x60;. |  |
| **expires_at** | **Time** |  |  |

## Example

```ruby
require 'repull'

instance = Repull::RevealCard201Response.new(
  url: https://vault.repull.dev/r/Xq8LmN2pR4tVb7KzW3wYc6DhJ9sF1gAe,
  expires_at: 2026-12-30T17:15Z
)
```

