# Repull::RevealCardRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **show** | **Array&lt;String&gt;** | What the page shows. &#x60;card&#x60; &#x3D; number, expiry, holder; &#x60;cvc&#x60; &#x3D; the security code (shown once per card). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::RevealCardRequest.new(
  show: [&quot;card&quot;,&quot;cvc&quot;]
)
```

